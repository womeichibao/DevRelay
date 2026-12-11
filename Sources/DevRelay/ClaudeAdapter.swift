import Foundation

enum ClaudeAdapter {
    private struct TranscriptEntry: Decodable {
        struct Message: Decodable {
            struct Block: Decodable {
                var type: String
                var text: String?
            }

            var content: String?

            init(from decoder: Decoder) throws {
                let container = try decoder.container(keyedBy: CodingKeys.self)
                if let text = try? container.decode(String.self, forKey: .content) {
                    content = text
                } else if let blocks = try? container.decode([Block].self, forKey: .content) {
                    content = blocks.compactMap { $0.type == "text" ? $0.text : nil }.joined(separator: "\n")
                }
            }

            private enum CodingKeys: String, CodingKey { case content }
        }

        var uuid: UUID?
        var cwd: String?
        var type: String
        var message: Message?
        var customTitle: String?
        var isSidechain: Bool?
        var isMeta: Bool?

        var text: String? {
            guard type == "user" || type == "assistant", isSidechain != true, isMeta != true else { return nil }
            guard let text = message?.content?.trimmed, !text.isEmpty else { return nil }
            return text
        }
    }

    private struct PrintResult: Decodable {
        var type: String
        var result: String?
        var errors: [String]?
        var isError: Bool?
        var sessionID: String?

        private enum CodingKeys: String, CodingKey {
            case type, result, errors
            case isError = "is_error"
            case sessionID = "session_id"
        }
    }

    static func sessions(directory: String?) throws -> [SessionChoice] {
        let directory = directory.map(canonicalDirectory)
        let files = try transcriptFiles().sorted { $0.lastModified > $1.lastModified }
        var seen = Set<String>()
        var sessions: [SessionChoice] = []

        for file in files {
            guard !seen.contains(file.id), let choice = try? sessionMetadata(
                for: file.url, id: file.id, lastModified: file.lastModified),
                  directory == nil || directory == canonicalDirectory(choice.directory)
            else { continue }
            seen.insert(file.id)
            sessions.append(choice)
            if sessions.count == 120 { break }
        }
        return sessions
    }

    static func history(sessionID: String, directory: String) throws -> [RelayMessage] {
        let file = try transcript(sessionID: sessionID, directory: directory)
        let entries = try readEntries(file, bytes: 2 * 1024 * 1024, fromEnd: true)
        return entries.compactMap { entry in
            guard let text = entry.text else { return nil }
            return RelayMessage(id: entry.uuid ?? UUID(), isUser: entry.type == "user", text: text,
                                nativeID: entry.uuid?.uuidString)
        }.suffix(100).map { $0 }
    }

    static func run(role: RelayRole, directory: String, prompt: String, attachments: [RelayInputFile],
                    context: TurnContext = .inactive) throws -> AgentReply {
        var isDirectory: ObjCBool = false
        guard directory.hasPrefix("/"),
              FileManager.default.fileExists(atPath: directory, isDirectory: &isDirectory),
              isDirectory.boolValue
        else { throw RelayError("Claude Code 项目工作目录不存在，请在项目设置更新目录。") }

        let sessionID: String
        let sessionOption: String
        if let existing = role.sessionID {
            sessionID = try normalizedID(existing)
            _ = try transcript(sessionID: sessionID, directory: directory)
            sessionOption = "--resume"
        } else {
            sessionID = UUID().uuidString.lowercased()
            sessionOption = "--session-id"
        }

        let target = try LaunchSupport.command(.claude)
        let images = attachments.filter(\.attachment.isImage)
        // 始终用 stream-json：既能读到 assistant 事件里的 tool_use，也能在执行中轮询输出做流式展示。
        var arguments = ["--print", "--output-format", "stream-json",
                         "--no-chrome", sessionOption, sessionID]
        if !images.isEmpty { arguments += ["--input-format", "stream-json", "--verbose"] }
        if role.kind == .tester {
            arguments += [
                "--permission-mode", "dontAsk",
                "--tools", "Read,Grep,Glob,Bash",
                "--strict-mcp-config", "--disable-slash-commands",
                "--settings", #"{"disableAllHooks":true}"#,
                "--allowedTools",
                "Bash(npm test)", "Bash(pnpm test)", "Bash(yarn test)", "Bash(swift test)",
                "Bash(pytest)", "Bash(python -m pytest)", "Bash(go test ./...)", "Bash(cargo test)"
            ]
        } else {
            arguments += ["--permission-mode", "acceptEdits"]
        }
        if !role.model.trimmed.isEmpty { arguments += ["--model", role.model.trimmed] }

        let scratch = FileManager.default.temporaryDirectory.appending(path: "devrelay-claude-\(UUID())")
        try FileManager.default.createDirectory(at: scratch, withIntermediateDirectories: false,
                                                attributes: [.posixPermissions: 0o700])
        defer { try? FileManager.default.removeItem(at: scratch) }
        var inputData = Data(prompt.utf8)
        if !images.isEmpty {
            var content: [[String: Any]] = [["type": "text", "text": prompt]]
            for file in images {
                let image = try file.modelImage()
                content.append(["type": "image", "source": [
                    "type": "base64", "media_type": image.mime, "data": image.data.base64EncodedString(),
                ]])
            }
            inputData = try JSONSerialization.data(withJSONObject: [
                "type": "user", "message": ["role": "user", "content": content],
            ])
            inputData.append(0x0A)
        }
        let input = try scratchFile(in: scratch, name: "prompt", contents: inputData)
        let output = try scratchFile(in: scratch, name: "result")
        let diagnostics = try scratchFile(in: scratch, name: "diagnostics")

        let process = Process()
        process.executableURL = target.url
        process.currentDirectoryURL = URL(fileURLWithPath: directory, isDirectory: true)
        process.environment = target.environment
        process.arguments = arguments
        process.standardInput = try FileHandle(forReadingFrom: input)
        process.standardOutput = try FileHandle(forWritingTo: output)
        process.standardError = try FileHandle(forWritingTo: diagnostics)
        let outputReader = try FileHandle(forReadingFrom: output)
        let diagnosticsReader = try FileHandle(forReadingFrom: diagnostics)
        try FileManager.default.removeItem(at: scratch)
        let finished = DispatchSemaphore(value: 0)
        process.terminationHandler = { _ in finished.signal() }
        try process.run()

        // 轮询输出文件：200ms 读一次新内容，流式上报已出的回复文本和工具调用；
        // 收到中止时结束进程并抛 CancellationError；1800 秒仍未结束按超时处理。
        let deadline = DispatchTime.now() + .seconds(1800)
        var offset: UInt64 = 0
        var streamed = Data()
        var lastProgress = AgentProgress(text: "", activity: [])
        while true {
            // 中止令牌和任务取消都检查：令牌触发时结束进程，任务取消沿任务树传进来，
            // 200ms 一轮的轮询保证两者都能在下一轮被感知到。
            if context.cancellation.isCancelled || Task.isCancelled {
                process.terminate()
                throw CancellationError()
            }
            let outcome = finished.wait(timeout: .now() + .milliseconds(200))
            if let length = try? outputReader.seekToEnd(), length > offset {
                try? outputReader.seek(toOffset: offset)
                if let chunk = try? outputReader.read(upToCount: Int(length - offset)), !chunk.isEmpty {
                    offset += UInt64(chunk.count)
                    streamed.append(chunk)
                    let events = Self.streamEvents(from: streamed)
                    let update = AgentProgress(text: events.text,
                                               activity: events.toolNames.map { "调用工具：\($0)" })
                    if update.text != lastProgress.text || update.activity != lastProgress.activity {
                        lastProgress = update
                        context.progress(update)
                    }
                }
            }
            if outcome != .timedOut { break }
            if DispatchTime.now() >= deadline {
                process.terminate()
                throw PartiallySent(message: "Claude Code 运行超时，请到会话历史核对本轮。",
                                    sessionID: knownSessionID(sessionID, directory: directory))
            }
        }

        let result = readResult(outputReader, streaming: true)
        if process.terminationStatus != 0 || result?.isError == true {
            let stderrData = (try? diagnosticsReader.read(upToCount: 4096)) ?? Data()
            let stderr = String(decoding: stderrData, as: UTF8.self)
            let detail = result?.errors?.first ?? result?.result ?? stderr
            if detail.localizedCaseInsensitiveContains("no conversation found") {
                throw RelayError("Claude Code 找不到该会话，请在角色设置重新选择。")
            }
            let reason = detail.trimmed.isEmpty
                ? "退出码 \(process.terminationStatus)" : redacted(detail, environment: target.environment).trimmed.capped(280)
            throw PartiallySent(message: "Claude Code 未交付结果，请核对该会话。\n\(reason)",
                                sessionID: knownSessionID(sessionID, directory: directory))
        }

        guard let result, result.type == "result", let text = result.result?.trimmed, !text.isEmpty else {
            throw PartiallySent(message: "Claude Code 已退出，结果无法读取，请到会话历史核对本轮。",
                                sessionID: knownSessionID(sessionID, directory: directory))
        }
        if let returned = result.sessionID, returned.lowercased() != sessionID {
            throw PartiallySent(message: "Claude Code 回执的会话与绑定不一致，请核对会话。",
                                sessionID: knownSessionID(sessionID, directory: directory))
        }
        // 工具调用来自 stream-json 里的 assistant 事件；解析不到时才回退到执行阶段摘要，不编造工具名。
        var activityData = streamed
        if activityData.isEmpty, let length = try? outputReader.seekToEnd(), length > 0 {
            try? outputReader.seek(toOffset: 0)
            activityData = (try? outputReader.read(upToCount: 8 * 1024 * 1024)) ?? Data()
        }
        let toolNames = Self.streamEvents(from: activityData).toolNames
        // 本轮在 transcript 里最后一条 user/assistant 记录的 uuid：finish() 用它们给本地
        // 消息打上 nativeID，之后合并时按 ID 匹配；读不到就留空，合并回退到文本匹配。
        let nativeIDs = Self.lastTurnNativeIDs(sessionID: sessionID, directory: directory,
                                               userText: prompt, replyText: text)
        return AgentReply(text: text, sessionID: sessionID,
                          activity: toolNames.isEmpty
                            ? ["Claude Code 正在执行", "已返回结果"]
                            : toolNames.map { "调用工具：\($0)" },
                          nativeUserID: nativeIDs.user, nativeReplyID: nativeIDs.reply)
    }

    /// 本轮在 transcript 尾部最后一条 user 记录和最后一条 assistant 记录的 uuid。
    /// 读 transcript 失败时返回空，不影响本轮结果。
    private static func lastTurnNativeIDs(sessionID: String, directory: String,
                                          userText: String, replyText: String) -> (user: String?, reply: String?) {
        guard let file = try? transcript(sessionID: sessionID, directory: directory),
              let entries = try? readEntries(file, bytes: 512 * 1024, fromEnd: true)
        else { return (nil, nil) }
        return pickTurnNativeIDs(
            candidates: entries.map { ($0.uuid, $0.type, $0.text) },
            userText: userText, replyText: replyText)
    }

    /// 从 transcript 尾部取本轮的原生 ID：优先取内容与本轮口令/回复对得上的记录，
    /// 而不是无条件取最后一条——本轮结束后 transcript 里可能还有摘要类记录，
    /// 或者上一轮的记录还留在尾部，取最后一条会把 ID 打到错的消息上。
    /// 内容对不上的时候再回退到取最后一条。
    static func pickTurnNativeIDs(candidates: [(uuid: UUID?, type: String, text: String?)],
                                  userText: String, replyText: String) -> (user: String?, reply: String?) {
        func pick(type: String, expected: String) -> String? {
            let expected = expected.trimmed
            let entries = candidates.filter { $0.type == type && $0.text?.trimmed.isEmpty == false }
            guard !entries.isEmpty else { return nil }
            if !expected.isEmpty,
               let match = entries.last(where: { entry in
                   guard let text = entry.text?.trimmed else { return false }
                   return text.contains(expected) || expected.contains(text)
               }) {
                return match.uuid?.uuidString
            }
            return entries.last?.uuid?.uuidString
        }
        return (pick(type: "user", expected: userText), pick(type: "assistant", expected: replyText))
    }

    /// 解析 stream-json 输出：按消息 ID 累积各条 assistant 回复的文本，并按顺序收集 tool_use 的工具名。
    /// 同一条消息多次出现时取最新一次的完整文本（CLI 重发的是累计内容）；最终文本以 result 事件为准。
    /// 未知事件、未知内容块、缺字段的 tool_use 一律跳过不报错，不编造工具名。
    static func streamEvents(from data: Data) -> (text: String, toolNames: [String]) {
        var texts: [String: String] = [:]
        var order: [String] = []
        var toolNames: [String] = []
        var unknownBlocks: Set<String> = []
        for line in data.split(separator: 0x0A) {
            guard let event = try? JSONSerialization.jsonObject(with: Data(line)) as? [String: Any],
                  event["type"] as? String == "assistant",
                  let message = event["message"] as? [String: Any] else { continue }
            let id = (message["id"] as? String) ?? ""
            // content 可能是内容块数组，也可能是纯字符串（不同 CLI 版本）。
            if let string = message["content"] as? String, !string.trimmed.isEmpty {
                if texts[id] == nil { order.append(id) }
                texts[id] = string.trimmed
                continue
            }
            guard let blocks = message["content"] as? [[String: Any]] else { continue }
            var text = ""
            for block in blocks {
                switch block["type"] as? String {
                case "text":
                    if let piece = (block["text"] as? String)?.trimmed, !piece.isEmpty {
                        text += text.isEmpty ? piece : "\n" + piece
                    }
                case "tool_use":
                    if let name = (block["name"] as? String)?.trimmed, !name.isEmpty,
                       toolNames.last != name, toolNames.count < 20 { toolNames.append(name) }
                case let unknown?:
                    unknownBlocks.insert(unknown)
                default:
                    break
                }
            }
            if !text.isEmpty {
                if texts[id] == nil { order.append(id) }
                texts[id] = text
            }
        }
        for unknown in unknownBlocks { AdapterDiagnostics.note("Claude 内容块类型：\(unknown)", source: "Claude") }
        let combined = order.compactMap { texts[$0] }.filter { !$0.isEmpty }.joined(separator: "\n\n")
        return (combined, toolNames)
    }

    /// stream-json 里的真实工具调用摘要；没有工具调用时返回空数组，由调用方回退到执行阶段摘要。
    static func toolActivity(from data: Data) -> [String] {
        streamEvents(from: data).toolNames.map { "调用工具：\($0)" }
    }

    private static func readResult(_ reader: FileHandle, streaming: Bool) -> PrintResult? {
        let limit = 8 * 1024 * 1024
        if streaming {
            guard let length = try? reader.seekToEnd(),
                  (try? reader.seek(toOffset: length - min(length, UInt64(limit)))) != nil else { return nil }
        }
        guard let data = try? reader.read(upToCount: limit) else { return nil }
        let decoder = JSONDecoder()
        if !streaming { return try? decoder.decode(PrintResult.self, from: data) }
        for line in data.split(separator: 0x0A).reversed() {
            if let result = try? decoder.decode(PrintResult.self, from: Data(line)), result.type == "result" {
                return result
            }
        }
        return nil
    }

    private struct TranscriptFile {
        var id: String
        var url: URL
        var lastModified: Date
    }

    private static func transcriptFiles(sessionID: String? = nil) throws -> [TranscriptFile] {
        let manager = FileManager.default
        let environment = ProcessInfo.processInfo.environment
        let directory = environment["CLAUDE_CONFIG_DIR"].map { NSString(string: $0).expandingTildeInPath }
        let configuration = directory.flatMap { $0.isEmpty ? nil : URL(fileURLWithPath: $0, isDirectory: true) }
            ?? manager.homeDirectoryForCurrentUser.appending(path: ".claude", directoryHint: .isDirectory)
        let root = configuration.appending(path: "projects", directoryHint: .isDirectory)

        guard manager.fileExists(atPath: root.path) else { return [] }
        let projects = try manager.contentsOfDirectory(at: root, includingPropertiesForKeys: [.isDirectoryKey],
                                                       options: [.skipsHiddenFiles])
        let keys: Set<URLResourceKey> = [.isRegularFileKey, .contentModificationDateKey]
        return projects.flatMap { project -> [TranscriptFile] in
            guard (try? project.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true else { return [] }
            let files = (try? manager.contentsOfDirectory(at: project, includingPropertiesForKeys: Array(keys),
                                                           options: [.skipsHiddenFiles])) ?? []
            return files.compactMap { file in
                let filename = file.deletingPathExtension().lastPathComponent
                guard file.pathExtension == "jsonl", sessionID == nil || filename.lowercased() == sessionID,
                      let id = UUID(uuidString: filename), let values = try? file.resourceValues(forKeys: keys),
                      values.isRegularFile == true
                else { return nil }
                return TranscriptFile(id: id.uuidString.lowercased(), url: file,
                                      lastModified: values.contentModificationDate ?? .distantPast)
            }
        }
    }

    private static func normalizedID(_ value: String) throws -> String {
        guard let id = UUID(uuidString: value.trimmed) else { throw RelayError("Claude Code 会话 ID 需要是 UUID。") }
        return id.uuidString.lowercased()
    }

    private static func transcript(sessionID: String, directory: String) throws -> URL {
        let id = try normalizedID(sessionID)
        let candidates = try transcriptFiles(sessionID: id)
        guard !candidates.isEmpty else { throw RelayError("本机找不到这个 Claude Code 会话。") }
        let expected = canonicalDirectory(directory)
        for candidate in candidates {
            if let metadata = try? sessionMetadata(for: candidate.url, id: id),
               canonicalDirectory(metadata.directory) == expected {
                return candidate.url
            }
        }
        if candidates.count == 1, try sessionMetadata(for: candidates[0].url, id: id) == nil {
            return candidates[0].url
        }
        throw RelayError("Claude Code 会话属于其他目录。请在分支设置重新绑定当前项目下的会话。")
    }

    private static func knownSessionID(_ id: String, directory: String) -> String? {
        (try? transcript(sessionID: id, directory: directory)) != nil ? id : nil
    }

    private static func sessionMetadata(for file: URL, id: String,
                                        lastModified: Date? = nil) throws -> SessionChoice? {
        let head = try readEntries(file, bytes: 128 * 1024, fromEnd: false)
        let tail = try readEntries(file, bytes: 64 * 1024, fromEnd: true)
        guard let directory = (head + tail).first(where: { $0.cwd != nil && $0.isSidechain != true })?.cwd
        else { return nil }
        let title = tail.last(where: { $0.type == "custom-title" })?.customTitle
            ?? head.last(where: { $0.type == "custom-title" })?.customTitle
            ?? head.first(where: { $0.type == "user" && $0.text != nil })?.text
            ?? tail.first(where: { $0.type == "user" && $0.text != nil })?.text
            ?? id
        let oneLine = title.split(whereSeparator: \.isNewline).joined(separator: " ")
        return SessionChoice(id: id, title: oneLine.capped(100), directory: directory,
                             lastActive: lastModified)
    }

    private static func readEntries(_ file: URL, bytes: Int, fromEnd: Bool) throws -> [TranscriptEntry] {
        let handle = try FileHandle(forReadingFrom: file)
        defer { try? handle.close() }
        let size = try handle.seekToEnd()
        let offset: UInt64 = fromEnd && size > UInt64(bytes) ? size - UInt64(bytes) : 0
        try handle.seek(toOffset: offset)
        let data = try handle.read(upToCount: bytes) ?? Data()
        let lines = data.split(separator: 0x0A, omittingEmptySubsequences: false)
        let decoder = JSONDecoder()
        return lines.dropFirst(offset == 0 ? 0 : 1).compactMap { try? decoder.decode(TranscriptEntry.self, from: Data($0)) }
    }

    private static func redacted(_ text: String, environment: [String: String]) -> String {
        ["ANTHROPIC_AUTH_TOKEN", "ANTHROPIC_API_KEY", "CLAUDE_CODE_OAUTH_TOKEN"]
            .compactMap { environment[$0] }.filter { !$0.isEmpty }
            .reduce(text) { $0.replacingOccurrences(of: $1, with: "••••") }
    }

    private static func canonicalDirectory(_ directory: String) -> String {
        URL(fileURLWithPath: directory, isDirectory: true).resolvingSymlinksInPath().standardizedFileURL.path
    }

    private static func scratchFile(in directory: URL, name: String, contents: Data = Data()) throws -> URL {
        let file = directory.appending(path: name)
        guard FileManager.default.createFile(atPath: file.path, contents: contents, attributes: [.posixPermissions: 0o600])
        else { throw RelayError("无法写入 Claude Code 临时目录。") }
        return file
    }
}
