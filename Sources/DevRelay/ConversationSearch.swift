import Foundation

/// 对话内搜索（ChatGPT / Linear 的 ⌘F）：在当前对话的消息里按文本找，
/// 返回匹配的消息，上下键在匹配之间跳转。匹配逻辑是纯函数，方便测试；
/// 滚动到某条消息和高亮由 ConversationView 用 ScrollViewReader 做。
enum ConversationSearch {
    /// 搜附件名用的正文：正文后面拼上附件名——只记得文件名、不记得正文
    /// 写了什么时也能找到；复制和引用仍用原正文，不把文件名拼进去。
    /// 全局搜索搜附件是第二十二轮做的，对话内 ⌘F 当时只搜正文，这里补齐。
    static func searchableText(for message: RelayMessage, displayText: (RelayMessage) -> String) -> String {
        let names = (message.attachments ?? []).map(\.name).joined(separator: " ")
        let base = displayText(message)
        return names.isEmpty ? base : base + "\n" + names
    }

    /// 返回按对话顺序排列的匹配消息。query 为空时返回空数组。
    static func matches(in messages: [RelayMessage], query: String,
                        text: (RelayMessage) -> String) -> [RelayMessage] {
        let needle = query.trimmed.lowercased()
        guard !needle.isEmpty else { return [] }
        return messages.filter { text($0).lowercased().contains(needle) }
    }

    /// 下一个匹配下标，越过末尾回到开头。
    static func nextIndex(current: Int, count: Int) -> Int {
        guard count > 0 else { return 0 }
        return (current + 1) % count
    }

    /// 上一个匹配下标，越过开头回到末尾。
    static func previousIndex(current: Int, count: Int) -> Int {
        guard count > 0 else { return 0 }
        return (current + count - 1) % count
    }
}
