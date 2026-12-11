import Darwin
import Foundation

typealias CodexObject = [String: Any]

private struct CodexRejection: LocalizedError {
    let method: String
    let message: String

    var errorDescription: String? { "Codex \(method) 失败。\(message)" }
}

private final class CodexConnection {
    private let transport: any CodexTransport
    private var nextID = 1

    init(_ transport: any CodexTransport) throws {
        self.transport = transport
        _ = try request("initialize", [
            "clientInfo": ["name": "devrelay", "version": "0.1.0"],
            "capabilities": ["experimentalApi": true],
        ], seconds: 5)
        try send(["method": "initialized"], deadline: .now() + .seconds(5))
    }

    func request(
        _ method: String,
        _ params: CodexObject,
        seconds: Int = 30,
        onEvent: (CodexObject) -> Void = { _ in }
    ) throws -> CodexObject {
        let id = nextID
        nextID += 1
        let deadline = DispatchTime.now() + .seconds(seconds)
        try send(["id": id, "method": method, "params": params], deadline: deadline)
        while true {
            let message = try nextMessage(deadline: deadline)
            if message["method"] != nil {
                onEvent(message)
                continue
            }
            guard message["id"] as? Int == id else { continue }
            if let error = message["error"] as? CodexObject {
                throw CodexRejection(method: method, message: error["message"] as? String ?? "服务端拒绝了请求。")
            }
            guard let result = message["result"] as? CodexObject else {
                throw RelayError("Codex 的 \(method) 响应缺少结果。")
            }
            return result
        }
    }

    /// 中止等待：关闭传输，阻塞中的 receive 会抛错，轮次随即结束。
    /// 注意：socket 连接只断开本地等待，服务端轮次可能继续跑，见 README 的说明。
    func close() {
        transport.close()
    }

    func nextMessage(deadline: DispatchTime) throws -> CodexObject {
        let raw = try transport.receive(deadline: deadline)
        guard let message = try JSONSerialization.jsonObject(with: raw) as? CodexObject else {
            throw RelayError("Codex App Server 响应格式有误。")
        }
        if message["method"] != nil, let id = message["id"] {
            try send([
                "id": id, "error": ["code": -32601, "message": "DevRelay does not handle interactive requests."],
            ], deadline: deadline)
        }
        return message
    }

    private func send(_ message: CodexObject, deadline: DispatchTime) throws {
        try transport.send(JSONSerialization.data(withJSONObject: message), deadline: deadline)
    }
}

enum CodexAdapter {
    static func sessions(directory: String?) throws -> [SessionChoice] {
        let connection = try connect(directory: directory)
        var params: CodexObject = [
            "limit": 80, "archived": false, "modelProviders": [],
            "sourceKinds": ["cli", "vscode", "exec", "appServer"],
        ]
        if let directory {
            let resolved = canonical(directory)
            params["cwd"] = directory == resolved ? [resolved] : [directory, resolved]
        }
        let result = try connection.request("thread/list", params)
        guard let rows = result["data"] as? [CodexObject] else {
            throw RelayError("Codex 会话列表缺少数据。")
        }
        return rows.compactMap { session in
            guard let id = session["id"] as? String, let cwd = session["cwd"] as? String else { return nil }
            let name = (session["name"] as? String)?.trimmed
            let preview = (session["preview"] as? String)?.trimmed
            let suppliedTitle = [name, preview].compactMap { $0 }.first { !$0.isEmpty }
            // 最后活动时间：行的 updatedAt / createdAt 有就读出来，没有也不
            // 报错，只是不显示；字段名是按 App Server 的线程对象推测的，
            // 未经真机核对，读不到时 lastActive 为 nil。
            let updated = [session["updatedAt"], session["createdAt"]]
                .compactMap { ($0 as? String)?.trimmed }.first { !$0.isEmpty }
            let lastActive = updated.flatMap { ISO8601DateFormatter().date(from: $0) }
            return SessionChoice(id: id, title: (suppliedTitle ?? "Codex 对话").capped(90),
                                 directory: cwd, lastActive: lastActive)
        }
    }

    static func history(sessionID: String, directory: String) throws -> [RelayMessage] {
        let connection = try connect(directory: directory)
        let identity = try connection.request("thread/read", ["threadId": sessionID, "includeTurns": false])
        _ = try boundThread(identity, id: sessionID, directory: canonical(directory))

        let response = try connection.request("thread/turns/list", [
            "threadId": sessionID, "limit": 35, "sortDirection": "desc", "itemsView": "full",
        ])
        guard let turns = response["data"] as? [CodexObject] else {
            throw RelayError("Codex 会话历史缺少轮次数据。")
        }
        return Self.historyMessages(from: turns)
    }

    /// 把 thread/turns/list 返回的轮次解析成消息：供 history() 使用，也供测试用样本数据验证。
    /// 未知 item 类型直接跳过，不编造内容；userMessage 的 content 可能是字符串也可能是文本块数组。
    /// 只保留最近 100 条（和 Claude 一致）：长会话的轮次全量解析会把几百上千条消息
    /// 都塞进界面和合并逻辑，旧消息在原生历史里本来也翻不到。
    static func historyMessages(from turns: [CodexObject]) -> [RelayMessage] {
        Array(turns.reversed().flatMap { turn in
            (turn["items"] as? [CodexObject] ?? []).compactMap { item in
                // item 自带的 id 是原生历史里的稳定标识，合并时优先按它匹配。
                let nativeID = item["id"] as? String
                switch item["type"] as? String {
                case "userMessage":
                    let text: String
                    if let string = item["content"] as? String {
                        text = string
                    } else {
                        text = (item["content"] as? [CodexObject] ?? [])
                            .filter { $0["type"] as? String == "text" }
                            .compactMap { $0["text"] as? String }
                            .joined(separator: "\n")
                    }
                    return text.trimmed.isEmpty ? nil : RelayMessage(isUser: true, text: text, nativeID: nativeID)
                case "agentMessage":
                    guard let text = item["text"] as? String, !text.trimmed.isEmpty else { return nil }
                    return RelayMessage(isUser: false, text: text, nativeID: nativeID)
                default:
                    if let type = item["type"] as? String {
                        AdapterDiagnostics.note("Codex 历史 item 类型：\(type)", source: "Codex")
                    }
                    return nil
                }
            }
        }.suffix(100))
    }

    static func run(role: RelayRole, directory: String, prompt: String, attachments: [RelayInputFile],
                    context: TurnContext = .inactive) throws -> AgentReply {
        let directory = canonical(directory)
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: directory, isDirectory: &isDirectory), isDirectory.boolValue else {
            throw RelayError("项目工作目录不存在，请在项目设置更新目录。")
        }
        var input: [CodexObject] = [["type": "text", "text": prompt, "text_elements": []]]
        for file in attachments where file.attachment.isImage {
            let image = try file.modelImage()
            var path = file.url
            if !image.isOriginal {
                path = file.url.deletingLastPathComponent()
                    .appending(path: ".rendered-\(file.attachment.id).\(image.fileExtension)")
                try image.data.write(to: path, options: .atomic)
            }
            input.append(["type": "localImage", "path": path.path])
        }

        let connection = try connect(directory: directory)
        // 中止时关闭传输，让阻塞中的 receive 抛错，轮次随即结束。
        context.cancellation.register { [weak connection] in connection?.close() }
        let readOnly = role.kind == .tester && role.allowTestWorkspaceWrites != true
        var options: CodexObject = ["cwd": directory, "sandbox": readOnly ? "read-only" : "workspace-write", "approvalPolicy": "never"]
        let model = role.model.trimmed
        if !model.isEmpty { options["model"] = model }

        let threadResult: CodexObject
        if let existingID = role.sessionID {
            let read = try connection.request("thread/read", ["threadId": existingID, "includeTurns": false])
            try validateExisting(read, id: existingID, directory: directory)
            options["threadId"] = existingID
            options["excludeTurns"] = true
            threadResult = try connection.request("thread/resume", options)
            try validateExisting(threadResult, id: existingID, directory: directory)
        } else {
            options["ephemeral"] = false
            threadResult = try connection.request("thread/start", options)
        }
        guard let thread = threadResult["thread"] as? CodexObject,
              let threadID = thread["id"] as? String, !threadID.isEmpty
        else { throw RelayError("Codex App Server 没有返回会话 ID。") }
        if thread["canAcceptDirectInput"] as? Bool == false {
            throw RelayError("此 Codex 会话目前无法接收派单。")
        }

        var sandbox: CodexObject = ["type": readOnly ? "readOnly" : "workspaceWrite", "networkAccess": false]
        if !readOnly { sandbox["writableRoots"] = [directory] }
        var params: CodexObject = [
            "threadId": threadID,
            "cwd": directory,
            "input": input,
            "sandboxPolicy": sandbox,
            "approvalPolicy": "never",
        ]
        if !model.isEmpty { params["model"] = model }

        var earlyEvents: [CodexObject] = []
        let started: CodexObject
        do {
            started = try connection.request("turn/start", params) { event in
                if let details = event["params"] as? CodexObject,
                   details["threadId"] as? String == threadID,
                   let method = event["method"] as? String,
                   method == "turn/completed" || method == "item/completed" || method == "item/started"
                { earlyEvents.append(event) }
            }
        } catch let rejection as CodexRejection {
            throw RelayError(rejection.localizedDescription)
        } catch {
            throw PartiallySent(message: "未收到 Codex 的轮次回执。请在会话历史中核对。\(error.localizedDescription)", sessionID: threadID)
        }

        guard let turn = started["turn"] as? CodexObject, let turnID = turn["id"] as? String else {
            throw PartiallySent(message: "Codex 轮次已接收，回执缺少轮次 ID。请在会话历史中核对。", sessionID: threadID)
        }
        var delivery = CodexDelivery(threadID: threadID, turnID: turnID)
        for event in earlyEvents { delivery.consume(event) }
        if let status = turn["status"] as? String, status != "inProgress" {
            delivery.completed = turn
        }
        context.progress(AgentProgress(text: delivery.partialText(), activity: delivery.activity))

        do {
            let deadline = DispatchTime.now() + .seconds(30 * 60)
            while delivery.completed == nil {
                // 中止令牌和任务取消都检查：令牌由 cancelTurn 触发，任务取消由
                // RelayStore 的结构化任务沿任务树传进来；任一成立都尽快停下。
                if context.cancellation.isCancelled || Task.isCancelled { throw CancellationError() }
                delivery.consume(try connection.nextMessage(deadline: deadline))
                context.progress(AgentProgress(text: delivery.partialText(), activity: delivery.activity))
            }
        } catch {
            if context.cancellation.isCancelled || error is CancellationError { throw CancellationError() }
            throw PartiallySent(message: "Codex 已接收任务，暂未取得执行结果。请在会话历史中核对。\(error.localizedDescription)", sessionID: threadID)
        }

        guard let finished = delivery.completed, finished["status"] as? String == "completed" else {
            let detail = (delivery.completed?["error"] as? CodexObject)?["message"] as? String
            throw PartiallySent(message: detail.map { "Codex 轮次未完成。\($0)" } ?? "Codex 轮次已中止。请在会话历史中核对。", sessionID: threadID)
        }

        var text = delivery.result(items: finished["items"] as? [CodexObject] ?? [])
        var finalItems = finished["items"] as? [CodexObject] ?? []
        if text.isEmpty, let page = try? connection.request("thread/turns/list", [
            "threadId": threadID, "limit": 10, "sortDirection": "desc", "itemsView": "full",
        ]), let turns = page["data"] as? [CodexObject],
           let persisted = turns.first(where: { $0["id"] as? String == turnID })
        {
            finalItems = persisted["items"] as? [CodexObject] ?? []
            text = delivery.result(items: finalItems)
        }
        guard !text.isEmpty else {
            throw PartiallySent(message: "Codex 轮次已完成，未返回可交接的文本结果。请在会话历史中核对。", sessionID: threadID)
        }
        var activity = delivery.activity
        for item in finalItems {
            if let summary = CodexDelivery.summarize(item: item),
               !activity.contains(summary), activity.count < 20 { activity.append(summary) }
        }
        // 本轮在原生历史里的 item id：用户消息取本轮第一条 userMessage，回复取最后一条
        // 最终答案（没有时取最后一条 agentMessage）。finish() 用它们给本地消息打上 nativeID，
        // 之后合并原生历史时按 ID 匹配，即使两次提问文本完全相同也不会错位。
        let nativeUserID = finalItems.first { $0["type"] as? String == "userMessage" }?["id"] as? String
        let agentMessages = finalItems.filter { $0["type"] as? String == "agentMessage" }
        let finalAgent = agentMessages.first { ["final_answer", "finalAnswer"].contains($0["phase"] as? String ?? "") }
            ?? agentMessages.last
        let nativeReplyID = finalAgent?["id"] as? String
        return AgentReply(text: text, sessionID: threadID, activity: activity,
                          nativeUserID: nativeUserID, nativeReplyID: nativeReplyID)
    }

    private static func connect(directory: String?) throws -> CodexConnection {
        let environment = ProcessInfo.processInfo.environment
        if let configured = environment["DEVRELAY_CODEX_SOCKET"], !configured.isEmpty {
            return try connectSocket(path: configured)
        }
        let codexHome = environment["CODEX_HOME"]
            ?? FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".codex").path
        let daemon = URL(fileURLWithPath: codexHome)
            .appendingPathComponent("app-server-control/app-server-control.sock").path
        if FileManager.default.fileExists(atPath: daemon),
           let connection = try? connectSocket(path: daemon)
        {
            return connection
        }
        let command = try LaunchSupport.command(.codex)
        let workingDirectory = directory.flatMap { path -> String? in
            var isDirectory: ObjCBool = false
            return FileManager.default.fileExists(atPath: path, isDirectory: &isDirectory) && isDirectory.boolValue
                ? path : nil
        }
        return try CodexConnection(CodexPipeTransport(command: command, directory: workingDirectory))
    }

    private static func connectSocket(path: String) throws -> CodexConnection {
        try CodexConnection(CodexSocketTransport(path: path, deadline: .now() + .seconds(3)))
    }

    private static func canonical(_ path: String) -> String {
        guard let resolved = realpath(path, nil) else {
            return URL(fileURLWithPath: path, isDirectory: true).standardizedFileURL.path
        }
        defer { free(resolved) }
        return String(cString: resolved)
    }

    private static func boundThread(_ response: CodexObject, id: String, directory: String) throws -> CodexObject {
        guard let thread = response["thread"] as? CodexObject, thread["id"] as? String == id else {
            throw RelayError("Codex 返回的会话 ID 与绑定不一致。")
        }
        guard let cwd = thread["cwd"] as? String, canonical(cwd) == directory else {
            let cwd = thread["cwd"] as? String ?? "未知"
            throw RelayError("Codex 会话属于其他目录。请在分支设置重新绑定当前项目下的会话。原会话目录：\(cwd)")
        }
        return thread
    }

    private static func validateExisting(_ response: CodexObject, id: String, directory: String) throws {
        let thread = try boundThread(response, id: id, directory: directory)
        if (thread["status"] as? CodexObject)?["type"] as? String == "active" {
            throw RelayError("Codex 会话正在执行其他轮次。请等当前轮次完成后再发送。")
        }
    }
}

private struct CodexDelivery {
    let threadID: String
    let turnID: String
    var completed: CodexObject?
    private var items: [CodexObject] = []
    // 本轮收集到的思路与工具调用摘要（去重、上限 20 条）。
    var activity: [String] = []

    init(threadID: String, turnID: String) {
        self.threadID = threadID
        self.turnID = turnID
    }

    mutating func consume(_ event: CodexObject) {
        guard let params = event["params"] as? CodexObject, params["threadId"] as? String == threadID else { return }
        if let item = params["item"] as? CodexObject { record(Self.summarize(item: item)) }
        switch event["method"] as? String {
        case "item/completed" where params["turnId"] as? String == turnID:
            if let item = params["item"] as? CodexObject, item["type"] as? String == "agentMessage" { items.append(item) }
        case "turn/completed":
            if let turn = params["turn"] as? CodexObject, turn["id"] as? String == turnID { completed = turn }
        default:
            break
        }
    }

    private mutating func record(_ summary: String?) {
        guard let summary = summary?.trimmed, !summary.isEmpty,
              activity.last != summary, activity.count < 20 else { return }
        activity.append(summary)
    }

    // 把 Codex 轮次里非最终回复的 item 翻译成一条可读摘要；agentMessage 不是活动。
    static func summarize(item: CodexObject) -> String? {
        guard let type = item["type"] as? String else { return nil }
        switch type {
        case "agentMessage":
            return nil
        case "reasoning":
            guard let text = (item["text"] as? String)?.trimmed, !text.isEmpty else { return "思考" }
            let first = text.split(whereSeparator: \.isNewline).first.map(String.init) ?? ""
            return first.isEmpty ? "思考" : "思考：" + first.capped(80)
        case "commandExecution":
            let command = (item["command"] as? String)?.trimmed
                ?? (item["aggregatedCommand"] as? String)?.trimmed ?? ""
            return command.isEmpty ? "执行命令" : "执行命令：" + command.capped(120)
        case "fileChange":
            if let changes = item["changes"] as? [CodexObject], let first = changes.first {
                let path = (first["path"] as? String) ?? (first["file"] as? String) ?? ""
                return path.isEmpty ? "修改文件" : "修改文件：" + path.capped(120)
            }
            return "修改文件"
        case "webSearch":
            let query = (item["query"] as? String)?.trimmed ?? ""
            return query.isEmpty ? "联网搜索" : "联网搜索：" + query.capped(80)
        case "mcpToolCall", "toolCall":
            let name = (item["tool"] as? String) ?? (item["name"] as? String) ?? ""
            return name.isEmpty ? "调用工具" : "调用工具：" + name.capped(80)
        case "todoList":
            return "更新待办"
        case "error":
            return nil
        default:
            // 未知的 item 类型不编造摘要，记一条诊断日志后忽略；以后 Codex 加了新类型
            // 再按实际字段补摘要。
            AdapterDiagnostics.note("Codex 轮次 item 类型：\(type)", source: "Codex")
            return nil
        }
    }

    func result(items finalItems: [CodexObject]) -> String {
        var messages: [CodexObject] = []
        var seen: Set<String> = []
        for item in finalItems + items where item["type"] as? String == "agentMessage" {
            if let id = item["id"] as? String, !seen.insert(id).inserted { continue }
            messages.append(item)
        }
        let finalMessages = messages.filter {
            let phase = $0["phase"] as? String
            return phase == "final_answer" || phase == "finalAnswer"
        }
        let selected = finalMessages.isEmpty ? messages.filter { $0["phase"] as? String != "commentary" } : finalMessages
        return selected.compactMap { ($0["text"] as? String)?.trimmed }.filter { !$0.isEmpty }.joined(separator: "\n\n")
    }

    /// 流式展示用：本轮目前为止收到的 AI 回复文本（含过程性消息，不只最终答案）。
    func partialText() -> String {
        items.compactMap { ($0["text"] as? String)?.trimmed }.filter { !$0.isEmpty }.joined(separator: "\n\n")
    }
}
