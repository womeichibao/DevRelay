import Foundation

/// 自配模型连接测试（VS Code / JetBrains 的 Test Connection 思路）：
/// “获取模型列表”只验证 GET /models，真正发一条消息才能确认聊天接口、
/// 密钥和模型都通。发一条只有 "ping" 的非流式请求，max_tokens=1，
/// 回来就说明通了，顺带记下用时和服务端回的模型名。
/// 纯函数，方便测试；真正发请求由 CompatibleAdapter.testConnection 做。
enum ConnectionTest {
    struct Result: Equatable {
        var model: String
        var reply: String
        var latency: TimeInterval
    }

    static func requestBody(model: String) throws -> Data {
        struct PingRequest: Encodable {
            struct Message: Encodable {
                var role = "user"
                var content = "ping"
            }

            var model: String
            var messages = [Message()]
            var stream = false
            var max_tokens = 1
        }
        return try JSONEncoder().encode(PingRequest(model: model))
    }

    /// 解析测试请求的回执：模型名和首条回复正文都要有，缺一个都算没测通。
    static func parse(data: Data) -> (model: String, reply: String)? {
        struct Reply: Decodable {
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

            var model: String?
            var choices: [Choice]
        }
        guard let reply = try? JSONDecoder().decode(Reply.self, from: data),
              let model = reply.model?.trimmed, !model.isEmpty,
              let text = reply.choices.first?.message.text?.trimmed, !text.isEmpty else { return nil }
        return (model, text)
    }

    static func latencyString(_ latency: TimeInterval) -> String {
        String(format: "%.1f 秒", max(0, latency))
    }

    static func summary(_ result: Result) -> String {
        "连接正常 · 模型 \(result.model) · 用时 \(latencyString(result.latency))"
    }
}
