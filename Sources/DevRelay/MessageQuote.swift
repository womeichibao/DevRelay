import Foundation

/// 引用一条消息进输入框（ChatGPT / Slack 的引用回复）：取前 3 行非空行，
// 每行最多 120 字，行首加 "> "，超长截断加省略号。空文本返回空串，
// 调用方不插入。纯函数，方便测试；插到光标处由界面层做。
enum MessageQuote {
    static func quote(_ text: String, maxLines: Int = 3, maxLineLength: Int = 120) -> String {
        let lines = text.trimmed
            .components(separatedBy: .newlines)
            .map(\.trimmed)
            .filter { !$0.isEmpty }
            .prefix(maxLines)
            .map { line in line.count > maxLineLength ? String(line.prefix(maxLineLength)) + "…" : line }
        guard !lines.isEmpty else { return "" }
        return lines.map { "> " + $0 }.joined(separator: "\n")
    }
}
