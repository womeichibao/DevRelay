import CryptoKit
import Foundation
import Security

enum CompatibleAdapter {
    private static let keychainService = "DevRelay.CompatibleModel"

    private struct Message: Encodable {
        enum Content: Encodable {
            struct Part: Encodable {
                struct ImageURL: Encodable { let url: String }
                let type: String
                var text: String?
                var image_url: ImageURL?

                static func text(_ value: String) -> Self { Self(type: "text", text: value) }
                static func image(_ url: String) -> Self { Self(type: "image_url", image_url: ImageURL(url: url)) }
            }

            case text(String)
            case parts([Part])

            func encode(to encoder: Encoder) throws {
                var container = encoder.singleValueContainer()
                switch self {
                case .text(let text): try container.encode(text)
                case .parts(let parts): try container.encode(parts)
                }
            }
        }

        var role: String
        var content: Content
    }

    private struct Request: Encodable {
        var model: String
        var messages: [Message]
        var stream = false
    }

    private struct Completion: Decodable {
        struct Choice: Decodable {
            struct Answer: Decodable {
                struct Block: Decodable { var text: String? }
                var text: String?

                init(from decoder: Decoder) throws {
                    let container = try decoder.container(keyedBy: CodingKeys.self)
                    if let content = try? container.decode(String.self, forKey: .content) {
                        text = content
                    } else if let blocks = try? container.decode([Block].self, forKey: .content) {
                        text = blocks.compactMap(\.text).joined(separator: "\n")
                    }
                }

                private enum CodingKeys: String, CodingKey { case content }
            }

            var message: Answer
        }

        var choices: [Choice]
    }

    /// 流式事件块：delta.content 是新出的正文，delta.tool_calls 是工具调用增量
    ///（工具名通常只在该下标的第一块里出现，后续块只有 arguments）。
    private struct StreamChunk: Decodable {
        struct Choice: Decodable {
            struct Delta: Decodable {
                struct ToolCall: Decodable {
                    struct Function: Decodable { var name: String?; var arguments: String? }
                    var index: Int?
                    var id: String?
                    var function: Function?
                }
                var content: String?
                var tool_calls: [ToolCall]?
            }
            var delta: Delta?
            var finish_reason: String?
        }
        var choices: [Choice]
    }

    /// 解析一行 SSE 事件：返回本行新出的正文、工具调用（下标与工具名）和是否结束。
    /// 非 data: 行或无法解析的行返回空结果；整行就是完整 Completion 对象时返回 completion。
    static func parseSSELine(_ line: String) -> (content: String?, toolCall: (index: Int, name: String)?,
                                                 done: Bool, completion: String?) {
        guard line.hasPrefix("data:") else { return (nil, nil, false, nil) }
        let payload = line.dropFirst("data:".count).trimmingCharacters(in: .whitespaces)
        if payload == "[DONE]" { return (nil, nil, true, nil) }
        guard let data = payload.data(using: .utf8) else { return (nil, nil, false, nil) }
        if let chunk = try? JSONDecoder().decode(StreamChunk.self, from: data) {
            let delta = chunk.choices.first?.delta
            let call = delta?.tool_calls?.compactMap { call -> (index: Int, name: String)? in
                guard let name = call.function?.name?.trimmed, !name.isEmpty else { return nil }
                return (call.index ?? 0, name)
            }.first
            // 完整 Completion 对象也能解成 StreamChunk（delta/finish_reason 全空），
            // 此时不要直接返回空结果，继续往下走 Completion 解析。
            if delta?.content != nil || call != nil || chunk.choices.first?.finish_reason != nil {
                return (delta?.content, call, chunk.choices.first?.finish_reason != nil, nil)
            }
        }
        if let completion = try? JSONDecoder().decode(Completion.self, from: data),
           let text = completion.choices.first?.message.text?.trimmed, !text.isEmpty {
            return (nil, nil, true, text)
        }
        // 既不是流式块也不是完整 Completion：记一条诊断日志后忽略，不让一行坏数据断了整轮。
        AdapterDiagnostics.note("无法解析的 SSE 行", source: "自配模型")
        return (nil, nil, false, nil)
    }

    private struct ErrorBody: Decodable {
        struct Detail: Decodable { var message: String }
        var error: Detail
    }

    private struct ModelList: Decodable {
        struct Model: Decodable { var id: String }
        var data: [Model]
    }

    private final class NoRedirect: NSObject, URLSessionTaskDelegate, Sendable {
        func urlSession(_ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse,
                        newRequest request: URLRequest) async -> URLRequest? { nil }
    }

    static func validateEndpoint(_ endpoint: String) throws {
        _ = try apiURL(endpoint, resource: "chat/completions")
    }

    static func saveKey(_ key: String, for connection: ModelConnection) throws {
        let url = try apiURL(connection.endpoint, resource: "chat/completions")
        let attributes = keyAttributes(for: connection.id, url: url)
        let secret = Data(key.trimmed.utf8)
        let status = SecItemAdd(attributes.merging([kSecValueData as String: secret]) { _, new in new } as CFDictionary, nil)
        if status == errSecDuplicateItem {
            let update = SecItemUpdate(attributes as CFDictionary, [kSecValueData as String: secret] as CFDictionary)
            guard update == errSecSuccess else { throw keychainError(update) }
        } else if status != errSecSuccess {
            throw keychainError(status)
        }
    }

    static func models(for connection: ModelConnection, keyOverride: String = "") async throws -> [String] {
        let completionURL = try apiURL(connection.endpoint, resource: "chat/completions")
        let listURL = try apiURL(connection.endpoint, resource: "models")
        let key = keyOverride.trimmed.isEmpty ? try loadKey(for: connection.id, url: completionURL) : keyOverride.trimmed
        var request = authorizedRequest(url: listURL, key: key)
        request.cachePolicy = .reloadIgnoringLocalCacheData
        let session = makeSession(timeout: 25, resourceTimeout: 40)
        defer { session.finishTasksAndInvalidate() }
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw RelayError("模型列表服务的回执无法读取。") }
        guard (200..<300).contains(http.statusCode) else {
            throw RelayError(serviceError(status: http.statusCode, data: data, key: key))
        }
        guard let result = try? JSONDecoder().decode(ModelList.self, from: data) else {
            throw RelayError("服务返回的模型列表格式有误，请检查是否支持 GET /models。")
        }
        return modelIDs(result.data.map(\.id))
    }

    /// 连接测试：发一条只有 "ping" 的非流式请求，max_tokens=1，回来就说明
    /// 聊天接口、密钥和模型都通；顺带记下用时。只测连通性，不记入对话。
    static func testConnection(for connection: ModelConnection, keyOverride: String = "",
                               model: String) async throws -> ConnectionTest.Result {
        let url = try apiURL(connection.endpoint, resource: "chat/completions")
        let key = keyOverride.trimmed.isEmpty ? try loadKey(for: connection.id, url: url) : keyOverride.trimmed
        var request = authorizedRequest(url: url, key: key)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try ConnectionTest.requestBody(model: model)
        let session = makeSession(timeout: 25, resourceTimeout: 40)
        defer { session.finishTasksAndInvalidate() }
        let started = Date()
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch let error as URLError where [.cannotFindHost, .cannotConnectToHost, .notConnectedToInternet].contains(error.code) {
            throw RelayError("无法连接兼容模型服务，请检查地址和网络。\n\(error.localizedDescription)")
        }
        let latency = Date().timeIntervalSince(started)
        guard let http = response as? HTTPURLResponse else { throw RelayError("兼容模型服务的回执无法读取。") }
        guard (200..<300).contains(http.statusCode) else {
            throw RelayError(serviceError(status: http.statusCode, data: data, key: key))
        }
        guard let parsed = ConnectionTest.parse(data: data) else {
            throw RelayError("服务返回的格式有误，请检查是否兼容 Chat Completions。")
        }
        return ConnectionTest.Result(model: parsed.model, reply: parsed.reply, latency: latency)
    }

    static func run(role: RelayRole, prompt: String, attachments: [RelayInputFile],
                    context: TurnContext = .inactive) async throws -> AgentReply {
        let model = role.model.trimmed
        guard !model.isEmpty else { throw RelayError("请在分支设置选择已启用的模型。") }
        let url = try apiURL(role.endpoint, resource: "chat/completions")
        let key = try loadKey(for: role.modelConnectionID ?? role.id, url: url)

        var contextMessages = [Message]()
        var remaining = 100_000
        for message in role.messages.lazy.filter({ $0.handoffCardIDs == nil }).suffix(32).reversed() {
            guard remaining > 0 else { break }
            let names = (message.attachments ?? []).map(\.name).joined(separator: "、")
            let text = names.isEmpty ? message.text : message.text + "\n附件：\(names)"
            contextMessages.append(Message(role: message.isUser ? "user" : "assistant", content: .text(text.capped(remaining))))
            remaining -= text.count
        }

        var text = prompt
        var images: [Message.Content.Part] = []
        for file in attachments {
            if file.attachment.isImage {
                let image = try file.modelImage()
                images.append(.image("data:\(image.mime);base64,\(image.data.base64EncodedString())"))
            } else {
                let contents = try file.text()
                text += "\n\n[附件：\(file.attachment.name)]\n\(contents)\n[附件结束]"
            }
        }
        let content: Message.Content = images.isEmpty ? .text(text) : .parts([.text(text)] + images)
        let messages = contextMessages.reversed() + [Message(role: "user", content: content)]
        var request = authorizedRequest(url: url, key: key)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("text/event-stream", forHTTPHeaderField: "Accept")
        request.httpBody = try JSONEncoder().encode(Request(model: model, messages: messages, stream: true))

        let session = makeSession(timeout: 180, resourceTimeout: 600)
        defer { session.finishTasksAndInvalidate() }

        let bytes: URLSession.AsyncBytes
        let response: URLResponse
        do {
            (bytes, response) = try await session.bytes(for: request)
        } catch let error as URLError where [.cannotFindHost, .cannotConnectToHost, .notConnectedToInternet].contains(error.code) {
            throw RelayError("无法连接兼容模型服务，请检查地址和网络。\n\(error.localizedDescription)")
        } catch {
            if error is CancellationError { throw error }
            throw PartiallySent(message: "兼容模型连接中断，请核对服务端请求记录。\n\(error.localizedDescription)")
        }

        guard let http = response as? HTTPURLResponse else {
            throw PartiallySent(message: "兼容模型服务的回执无法读取，请核对服务端请求记录。")
        }

        if !(200..<300).contains(http.statusCode) {
            var errorData = Data()
            do { for try await byte in bytes { errorData.append(byte) } } catch { }
            // 流式不被接受时自动切回非流式：有些服务不支持 stream=true，会返回 400/422，
            // 此时用 stream=false 再请求一次完整 Completion，能拿到结果就不算失败。
            if http.statusCode == 400 || http.statusCode == 422,
               let fallback = await Self.nonStreamingReply(url: url, key: key, model: model,
                                                           messages: messages, session: session) {
                return fallback
            }
            let message = serviceError(status: http.statusCode, data: errorData, key: key)
            if http.statusCode >= 500 { throw PartiallySent(message: message) }
            throw RelayError(message)
        }

        // 在子任务里消费事件流：中止时令牌取消该任务，流随即中断；正文和工具调用边收边上报。
        let streamTask = Task {
            var replyText = ""
            var toolNames: [Int: String] = [:]
            var toolOrder: [Int] = []
            var lastProgress = AgentProgress(text: "", activity: [])
            func report() {
                let activity = toolOrder.compactMap { toolNames[$0] }.map { "调用工具：\($0)" }
                let update = AgentProgress(text: replyText, activity: activity)
                if update.text != lastProgress.text || update.activity != lastProgress.activity {
                    lastProgress = update
                    context.progress(update)
                }
            }
            for try await line in bytes.lines {
                // 中止令牌和任务取消都检查：令牌取消该子任务，任务取消沿任务树传进来。
                if context.cancellation.isCancelled || Task.isCancelled { throw CancellationError() }
                let parsed = Self.parseSSELine(line)
                if let content = parsed.content, !content.isEmpty {
                    replyText += content
                    report()
                }
                if let call = parsed.toolCall {
                    if toolNames[call.index] == nil { toolOrder.append(call.index) }
                    toolNames[call.index] = call.name
                    report()
                }
                if let completion = parsed.completion {
                    replyText = completion
                    break
                }
                if parsed.done { break }
            }
            return (replyText, toolOrder.compactMap { toolNames[$0] })
        }
        context.cancellation.register { streamTask.cancel() }
        let (replyText, toolNames) = try await streamTask.value

        guard !replyText.trimmed.isEmpty else {
            throw PartiallySent(message: "兼容模型服务已应答，回执里找不到消息正文。请检查响应是否兼容 Chat Completions。")
        }
        // 工具调用来自响应里的 tool_calls；没有工具调用时才回退到执行阶段摘要，不编造工具名。
        return AgentReply(text: replyText.trimmed, sessionID: nil,
                          activity: toolNames.isEmpty
                            ? ["正在调用兼容模型", "已返回结果"]
                            : toolNames.map { "调用工具：\($0)" })
    }

    /// 不支持流式的服务回退用：用 stream=false 再请求一次，拿完整 Completion 当回复。
    /// 拿不到可用正文时返回 nil，由调用方按原来的服务错误处理。
    private static func nonStreamingReply(url: URL, key: String?, model: String, messages: [Message],
                                          session: URLSession) async -> AgentReply? {
        var request = authorizedRequest(url: url, key: key)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        guard let body = try? JSONEncoder().encode(Request(model: model, messages: messages, stream: false))
        else { return nil }
        request.httpBody = body
        guard let (data, response) = try? await session.data(for: request),
              let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode),
              let completion = try? JSONDecoder().decode(Completion.self, from: data),
              let text = completion.choices.first?.message.text?.trimmed, !text.isEmpty
        else { return nil }
        return AgentReply(text: text, sessionID: nil, activity: ["正在调用兼容模型", "已返回结果"])
    }

    private static func authorizedRequest(url: URL, key: String?) -> URLRequest {
        var request = URLRequest(url: url)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if let key, !key.isEmpty {
            request.setValue("Bearer " + key, forHTTPHeaderField: "Authorization")
        }
        return request
    }

    private static func makeSession(timeout: TimeInterval, resourceTimeout: TimeInterval) -> URLSession {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.httpShouldSetCookies = false
        configuration.urlCredentialStorage = nil
        configuration.timeoutIntervalForRequest = timeout
        configuration.timeoutIntervalForResource = resourceTimeout
        return URLSession(configuration: configuration, delegate: NoRedirect(), delegateQueue: nil)
    }

    private static func serviceError(status: Int, data: Data, key: String?) -> String {
        let body = try? JSONDecoder().decode(ErrorBody.self, from: data)
        let detail = body?.error.message.trimmed ?? ""
        let safeDetail = key.flatMap { $0.isEmpty ? nil : $0 }
            .map { detail.replacingOccurrences(of: $0, with: "••••") } ?? detail
        let report = safeDetail.isEmpty ? "" : "\n" + safeDetail.capped(280)
        return "兼容模型服务返回 HTTP \(status)。" + report
    }

    private static func apiURL(_ value: String, resource: String) throws -> URL {
        guard var components = URLComponents(string: value.trimmed),
              let scheme = components.scheme?.lowercased(),
              let host = components.host?.lowercased(), !host.isEmpty,
              components.user == nil, components.password == nil, components.fragment == nil
        else { throw RelayError("请填写兼容模型服务的 HTTPS 地址，或本机 HTTP 地址。") }
        let loopback = ["localhost", "127.0.0.1", "::1", "[::1]"].contains(host)
        guard scheme == "https" || (scheme == "http" && loopback) else {
            throw RelayError("远程兼容模型需要 HTTPS。本机模型可使用 localhost、127.0.0.1 或 ::1。")
        }
        components.scheme = scheme
        var path = components.percentEncodedPath
        while path.last == "/" { path.removeLast() }
        if path.hasSuffix("/chat/completions") {
            path.removeLast("/chat/completions".count)
        } else if path.hasSuffix("/models") {
            path.removeLast("/models".count)
        } else if path.isEmpty {
            path = "/v1"
        }
        components.percentEncodedPath = path + "/" + resource
        guard let url = components.url else { throw RelayError("兼容模型服务地址有误。") }
        return url
    }

    /// 删除接入时顺带清掉钥匙串里的密钥：密钥按接入 id 和接口地址存，
    /// 地址读不懂就跳过，不让删接入被钥匙串拦住；没存过密钥也算删干净了。
    static func deleteKey(for connection: ModelConnection) {
        guard let url = try? apiURL(connection.endpoint, resource: "chat/completions") else { return }
        let status = SecItemDelete(keyAttributes(for: connection.id, url: url) as CFDictionary)
        _ = status
    }

    private static func keyAttributes(for accountID: UUID, url: URL) -> [String: Any] {
        let endpoint = SHA256.hash(data: Data(url.absoluteString.utf8)).description
        return [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: accountID.uuidString + "@" + endpoint,
        ]
    }

    private static func loadKey(for accountID: UUID, url: URL) throws -> String? {
        var attributes = keyAttributes(for: accountID, url: url)
        attributes[kSecReturnData as String] = true
        attributes[kSecMatchLimit as String] = kSecMatchLimitOne
        var value: CFTypeRef?
        let status = SecItemCopyMatching(attributes as CFDictionary, &value)
        if status == errSecItemNotFound { return nil }
        guard status == errSecSuccess else { throw keychainError(status) }
        guard let data = value as? Data, let key = String(data: data, encoding: .utf8)
        else { throw RelayError("钥匙串中的模型密钥无法读取。") }
        return key
    }

    private static func keychainError(_ status: OSStatus) -> RelayError {
        let message = SecCopyErrorMessageString(status, nil) as String? ?? "系统错误 \(status)"
        return RelayError("模型密钥的钥匙串操作失败。\n\(message)")
    }
}
