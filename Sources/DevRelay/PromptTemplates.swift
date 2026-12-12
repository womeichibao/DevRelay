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

    /// 已发口令存为模板时要存的正文（Raycast Snippets 从现成文本存的
    /// 思路）：消息开头的引用块（引用回复插进去的 "> ..." 行）是回
    /// 上一句用的，存进模板下次填出来还带着旧引用，先剥掉；剥完是
    /// 空的说明这条只有引用块，不给存。
    static func bodyForSaving(from text: String) -> String {
        var lines = text.components(separatedBy: .newlines)
        while let first = lines.first, first.trimmed.hasPrefix(">") {
            lines.removeFirst()
        }
        return lines.joined(separator: "\n").trimmed
    }

    /// 存为模板时先给的标题：正文第一行非空行，太长截到 20 字加省略号；
    /// 正文是空的给个兜底标题，存进去之后在模板管理里还能改。
    static func suggestedTitle(from body: String, maxLength: Int = 20) -> String {
        let first = body.components(separatedBy: .newlines)
            .map(\.trimmed).first { !$0.isEmpty } ?? ""
        guard !first.isEmpty else { return "常用口令" }
        return first.count > maxLength ? String(first.prefix(maxLength)) + "…" : first
    }

    /// 这句口令是不是已经存成模板了：正文裁掉首尾空白后一样就算存过，
    /// 已经存过的右键里不再给“存为常用口令”，免得点两次攒出两条一样的。
    static func alreadySaved(body: String, in templates: [PromptTemplate]) -> Bool {
        templates.contains { $0.body.trimmed == body.trimmed }
    }

    /// 复制一条模板（Raycast Snippets 复制的思路）：新模板和旧的只差
    /// 几个字时，不用从头敲一遍；副本是全新 id，标题按复制分支同一条
    /// 线加“副本”、重名再加数字，正文原样带过去，插在原模板后面。
    static func duplicated(_ template: PromptTemplate,
                           in templates: [PromptTemplate]) -> [PromptTemplate] {
        let copy = PromptTemplate(
            title: RoleNaming.copyName(for: template.title,
                                       existing: templates.map(\.title)),
            body: template.body)
        guard let index = templates.firstIndex(where: { $0.id == template.id }) else {
            return templates + [copy]
        }
        var next = templates
        next.insert(copy, at: index + 1)
        return next
    }

    /// 模板上移/下移一位（Raycast Snippets 排序的思路，和项目排序
    /// 同一条线）：模板顺序就是斜杠建议和模板菜单里的列法，斜杠
    /// 建议封顶 8 条，天天用的模板排在后面敲 `/` 露不出来；挪出
    /// 范围、模板不在列表里或 offset 为 0 时原样返回。
    static func moved(_ templates: [PromptTemplate], id: UUID,
                      offset: Int) -> [PromptTemplate] {
        guard offset != 0,
              let from = templates.firstIndex(where: { $0.id == id }) else { return templates }
        let to = from + offset
        guard templates.indices.contains(to) else { return templates }
        var next = templates
        next.swapAt(from, to)
        return next
    }

    /// 导出文件里的一条模板：只写标题和正文，不带 id——换台机器
    /// 导入时 id 本来就要重新生成，带过去只会和已有模板撞。
    struct ExportedTemplate: Codable, Equatable, Sendable {
        var title: String
        var body: String
    }

    /// 全部模板写成 Markdown 清单（Raycast Snippets
    /// 复制清单的思路）：模板攒了一堆，想整份贴进文
    /// 档或发给同事看时一条一条抄太慢；只写标题正文
    /// 都有效的，首尾空白裁掉，和导出 JSON 同一口
    /// 径；一条都没有时为空。纯函数，方便测试。
    static func markdown(_ templates: [PromptTemplate]) -> String {
        let valid = templates.filter { isValid(title: $0.title, body: $0.body) }
        guard !valid.isEmpty else { return "" }
        var lines = ["# 常用口令模板", "", "共 \(valid.count) 条。"]
        for template in valid {
            lines.append("")
            lines.append("## \(template.title.trimmed)")
            lines.append("")
            lines.append(template.body.trimmed)
        }
        return lines.joined(separator: "\n")
    }

    /// 把模板导出成 JSON（Raycast Snippets 导出的思路）：模板攒了
    /// 一堆，换电脑、重装或发给同事时以前只能一条一条抄。只导
    /// 标题正文都有效的，首尾空白裁掉，和存盘口径一致；一条都
    /// 没有时导出来是空数组。纯函数，方便测试。
    static func exportedData(_ templates: [PromptTemplate]) throws -> Data {
        let exported = templates
            .filter { isValid(title: $0.title, body: $0.body) }
            .map { ExportedTemplate(title: $0.title.trimmed, body: $0.body.trimmed) }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(exported)
    }

    /// 从导出的 JSON 导入模板并合并（Raycast Snippets 导入的思路）：
    /// 新模板追加在现有后面、顺序按文件里的来，每条生成新 id；
    /// 正文和已有（或同批先导入的）重复的跳过，免得导两次攒出
    /// 两份一样的；标题或正文为空的行跳过。文件读不懂（不是
    /// 模板数组）时返回 nil，调用方写明导入失败，不动现有模板。
    static func imported(from data: Data,
                         into existing: [PromptTemplate]) -> [PromptTemplate]? {
        guard let decoded = try? JSONDecoder().decode([ExportedTemplate].self, from: data)
        else { return nil }
        var next = existing
        for item in decoded where isValid(title: item.title, body: item.body) {
            guard !alreadySaved(body: item.body, in: next) else { continue }
            next.append(PromptTemplate(title: item.title.trimmed,
                                       body: item.body.trimmed))
        }
        return next
    }
}
