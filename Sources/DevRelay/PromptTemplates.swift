import Foundation

/// 常用口令模板（Raycast / Slack 的 Snippets 思路）：同一句口令每天发好几遍，
/// 写一次存成模板，以后在输入框点一下就填进去，不用反复敲。
/// 模板存在 RelayData 里，随项目数据一起进磁盘；选模板只是填文本，
/// 发送前仍由用户确认。纯函数做校验与插入，方便测试。
struct PromptTemplate: Codable, Identifiable, Equatable, Sendable {
    var id = UUID()
    var title: String
    var body: String
}

enum PromptTemplates {
    /// 标题和正文都不能为空才算一条可用的模板；存之前由 store 再裁一次空白。
    static func isValid(title: String, body: String) -> Bool {
        !title.trimmed.isEmpty && !body.trimmed.isEmpty
    }

    /// 把模板正文插到光标处：前后不是空白时各补一个空格，插完光标停在正文末尾。
    /// 模板正文首尾的空白先去掉，免得插进去的文本两头带多余空格。
    static func insert(_ template: String, into text: String, at cursor: NSRange?) -> (text: String, cursor: NSRange) {
        let location = min(cursor?.location ?? text.utf16.count, text.utf16.count)
        let index = String.Index(utf16Offset: location, in: text)
        var body = template.trimmed
        if location > 0, let before = text[..<index].last, !before.isWhitespace { body = " " + body }
        if let after = text[index...].first, !after.isWhitespace { body += " " }
        var next = text
        next.insert(contentsOf: body, at: index)
        return (next, NSRange(location: location + body.utf16.count, length: 0))
    }
}
