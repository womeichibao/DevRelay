import Foundation

/// 对话内搜索（ChatGPT / Linear 的 ⌘F）：在当前对话的消息里按文本找，
/// 返回匹配的消息，上下键在匹配之间跳转。匹配逻辑是纯函数，方便测试；
/// 滚动到某条消息和高亮由 ConversationView 用 ScrollViewReader 做。
enum ConversationSearch {
    /// 搜索选项（VS Code / Xcode 的搜索选项思路）：搜代码里的标识符时，
    /// “Card” 和 “card” 是两个东西，“卡” 不该命中 “卡片”；默认两个
    /// 选项都关着，和以前的行为完全一致，老的搜索不用重新学。
    struct Options: Equatable, Sendable {
        /// 区分大小写：关着时 “Card” 也能找到 “card”。
        var caseSensitive = false
        /// 全词匹配：开着时只找独立成词的命中，“卡” 不命中 “卡片”。
        var wholeWord = false
        /// 只看有附件（Slack 搜索按内容类型筛的思路，和全局搜索、
        /// 收藏一览、交接面板只看有附件同一条线）：记得某句话是
        /// 跟着截图或文件一起发的时，只在带了附件的消息里找；
        /// 附件为空数组不算带了，默认关着，和以前一样。
        var attachmentsOnly = false
        /// 只看已中止（ChatGPT / Linear 按状态回看的思路）：一轮
        /// 跑一半中止后只留了半截回复，复盘时想找当时中止在哪
        /// 一句，只在中止过的消息里找；默认关着，和以前一样。
        var cancelledOnly = false

        /// 是否有搜索选项开着（Linear 清除筛选的思路，和待处理
        /// 总览、全局搜索、⌘K 一键清除筛选同一条线）：四个选项
        /// 叠着开时想回到全看，一个一个点回去太绕；任一开着就给
        /// “清除选项”入口，点一下全关。搜索词有自己的清空按钮，
        /// 不算在这里，清除选项也不动搜索词。纯函数，方便测试。
        var hasActiveOption: Bool {
            caseSensitive || wholeWord || attachmentsOnly || cancelledOnly
        }
    }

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
                        text: (RelayMessage) -> String, options: Options = Options()) -> [RelayMessage] {
        let needle = query.trimmed
        guard !needle.isEmpty else { return [] }
        var pool = options.attachmentsOnly
            ? messages.filter { !($0.attachments?.isEmpty ?? true) }
            : messages
        if options.cancelledOnly {
            pool = pool.filter { $0.cancelled }
        }
        if options.wholeWord {
            return pool.filter { containsWholeWord(text($0), needle: needle,
                                                      caseSensitive: options.caseSensitive) }
        }
        if options.caseSensitive {
            return pool.filter { text($0).contains(needle) }
        }
        let lower = needle.lowercased()
        return pool.filter { text($0).lowercased().contains(lower) }
    }

    /// 全词命中：针的左右两边都不是“词字符”（字母、数字、下划线）才算；
    /// 中文没有空格分词，“卡” 在 “卡片” 里左右挨着汉字，按词字符算，
    /// 所以全词匹配时不命中。大小写不敏感时先统一小写再比——小写可能
    /// 改变极少数非常规字符的长度（如土耳其语 İ），和第十八轮的命中
    /// 高亮是同一个取舍，这里不另外处理。
    static func containsWholeWord(_ text: String, needle: String, caseSensitive: Bool) -> Bool {
        guard !needle.isEmpty else { return false }
        let hay = caseSensitive ? text : text.lowercased()
        let target = caseSensitive ? needle : needle.lowercased()
        var searchFrom = hay.startIndex
        while let range = hay.range(of: target, range: searchFrom..<hay.endIndex) {
            let beforeOK = range.lowerBound == hay.startIndex
                || !isWordCharacter(hay[hay.index(before: range.lowerBound)])
            let afterOK = range.upperBound == hay.endIndex || !isWordCharacter(hay[range.upperBound])
            if beforeOK && afterOK { return true }
            searchFrom = hay.index(after: range.lowerBound)
        }
        return false
    }

    private static func isWordCharacter(_ character: Character) -> Bool {
        character.isLetter || character.isNumber || character == "_"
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
