import Foundation

/// 复制纯文本（ChatGPT 桌面端“复制为纯文本”的思路）：回复是 Markdown，
/// 直接复制会把 **加粗**、链接这些标记也粘过去；去格式后只留文字，
/// 粘到别处不用再清格式。纯函数，方便测试。
enum MessageCopy {
    /// AI 回复另存为 Markdown 文件时的默认文件名（ChatGPT / Notion
    /// 把回复带走的思路）：取回复第一行纯文本当名字，太长截断，
    /// 没有正文时叫“AI 回复”；日期和非法字符处理与对话导出同一条线。
    static func replyFilename(reply: String, date: Date = Date()) -> String {
        filename(for: reply, fallback: "AI 回复", date: date)
    }

    /// 自己发的口令另存为 Markdown 文件时的默认文件名（和保存回复
    /// 同一条线）：长口令想留一份到项目文档里时，右键直接存，不用
    /// 先复制再新建文件粘贴；取口令第一行纯文本当名字，没有正文
    /// 时叫“我的口令”。
    static func promptFilename(prompt: String, date: Date = Date()) -> String {
        filename(for: prompt, fallback: "我的口令", date: date)
    }

    private static func filename(for text: String, fallback: String, date: Date) -> String {
        let firstLine = plainText(from: text)
            .components(separatedBy: .newlines)
            .map(\.trimmed)
            .first { !$0.isEmpty } ?? ""
        let base = firstLine.isEmpty ? fallback : String(firstLine.prefix(20))
        return ConversationExport.filename(base: base, fileExtension: "md", date: date)
    }

    /// 把 Markdown 转成纯文本：标题、引用、列表、代码围栏、表格分隔线只留内容，
    /// 行内标记（加粗、斜体、代码、删除线、链接）只留文字。
    static func plainText(from markdown: String) -> String {
        var lines: [String] = []
        var inCode = false
        for raw in markdown.components(separatedBy: .newlines) {
            let line = raw
            if line.trimmed.hasPrefix("```") {
                inCode.toggle()
                continue
            }
            if inCode {
                lines.append(line)
                continue
            }
            if let stripped = stripLine(line) { lines.append(stripped) }
        }
        // 连续空行压成一行，首尾空白去掉。
        var result: [String] = []
        for line in lines {
            if line.trimmed.isEmpty, result.last?.trimmed.isEmpty == true { continue }
            result.append(line)
        }
        while result.first?.trimmed.isEmpty == true { result.removeFirst() }
        while result.last?.trimmed.isEmpty == true { result.removeLast() }
        return result.joined(separator: "\n")
    }

    /// 处理一行（代码围栏内不走这里）：返回 nil 表示这行直接丢掉。
    private static func stripLine(_ line: String) -> String? {
        var text = line.trimmed
        // 分隔线（--- / *** / ___）和表格分隔行（| --- | --- |）只留内容时没有意义。
        let markers = CharacterSet(charactersIn: "-*_ |:")
        if !text.isEmpty, text.unicodeScalars.allSatisfy({ markers.contains($0) }), text.contains("-") {
            return nil
        }
        // 标题的 #、引用的 >、列表的 - / * / 1. 都去掉，只留内容。
        while text.hasPrefix("#") { text = String(text.dropFirst()).trimmed }
        if text.hasPrefix(">") { text = String(text.dropFirst()).trimmed }
        for marker in ["- ", "* ", "+ "] where text.hasPrefix(marker) {
            text = String(text.dropFirst(marker.count)).trimmed
        }
        if let dot = text.firstIndex(of: "."),
           text[..<dot].allSatisfy(\.isNumber), text[text.index(after: dot)...].hasPrefix(" ") {
            text = String(text[text.index(after: dot)...]).trimmed
        }
        // 表格行：两端的 | 去掉，中间的 | 换成空格。
        if text.contains("|") {
            text = text.trimmingCharacters(in: CharacterSet(charactersIn: "|")).replacingOccurrences(of: "|", with: " ")
            text = text.trimmed
        }
        return stripInline(text)
    }

    /// 行内标记只留文字：成对出现的 **、__、~~、*、_、` 去掉，链接只留文字。
    private static func stripInline(_ text: String) -> String {
        var result = text
        for delimiter in ["**", "__", "~~", "`", "*", "_"] {
            result = replaceDelimited(result, delimiter: delimiter)
        }
        return replaceLinks(result)
    }

    /// 删掉成对出现的标记；不成对的原样保留，不吞字。
    private static func replaceDelimited(_ text: String, delimiter: String) -> String {
        var result = ""
        var rest = text[...]
        while let open = rest.range(of: delimiter) {
            result += rest[..<open.lowerBound]
            rest = rest[open.upperBound...]
            guard let close = rest.range(of: delimiter) else {
                result += delimiter
                result += rest
                return result
            }
            result += rest[..<close.lowerBound]
            rest = rest[close.upperBound...]
        }
        result += rest
        return result
    }

    /// [文字](链接) 只留文字；![说明](链接) 只留说明；不成对的原样保留。
    private static func replaceLinks(_ text: String) -> String {
        var result = ""
        var rest = text[...]
        while let open = rest.firstIndex(of: "[") {
            result += rest[..<open]
            rest = rest[open...]
            guard let closeBracket = rest.firstIndex(of: "]"),
                  rest[rest.index(after: closeBracket)...].first == "(" else {
                result += rest
                return result
            }
            let openParen = rest.index(after: closeBracket)
            guard let closeParen = rest[rest.index(after: openParen)...].firstIndex(of: ")") else {
                result += rest
                return result
            }
            if result.hasSuffix("!") { result.removeLast() }
            result += rest[rest.index(after: open)..<closeBracket]
            rest = rest[rest.index(after: closeParen)...]
        }
        result += rest
        return result
    }
}
