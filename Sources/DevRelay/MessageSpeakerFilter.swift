import Foundation

/// 对话按发言人筛选（Slack / ChatGPT 的消息筛选思路）：只看我发的、
/// 只看 AI 回的、只看交接消息，长对话里找一类消息不用一眼一眼翻。
/// 纯函数，方便测试。
enum MessageSpeaker: String, CaseIterable, Sendable {
    case all
    case user
    case assistant
    case handoff

    var title: String {
        switch self {
        case .all: "全部消息"
        case .user: "我的消息"
        case .assistant: "AI 回复"
        case .handoff: "交接消息"
        }
    }
}

enum MessageSpeakerFilter {
    /// 按发言人留消息：交接消息以 handoffCardIDs 为准（它本身也是 AI 发的，
    /// 但用户要找的是“交接”这一类）；其余按 isUser 分。
    static func apply(messages: [RelayMessage], speaker: MessageSpeaker) -> [RelayMessage] {
        switch speaker {
        case .all: messages
        case .user: messages.filter { $0.isUser && $0.handoffCardIDs == nil }
        case .assistant: messages.filter { !$0.isUser && $0.handoffCardIDs == nil }
        case .handoff: messages.filter { $0.handoffCardIDs != nil }
        }
    }
}
