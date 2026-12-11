import Foundation

/// 把一段对话导出成 Markdown（ChatGPT 桌面端的导出思路）：项目名、分支名、
/// 模型一行打头，用户消息和 AI 回复按顺序排，附件只列名字，思路与工具调用
/// 附在回复后面。每条消息标题上带时间：同一天只写时分，换了天写完整日期，
/// 导出的文件隔天再看也知道每句话是什么时候说的。纯函数，方便测试；写文件
/// 由界面层用 NSSavePanel 做。
enum ConversationExport {
    /// 某条消息在导出里的时刻文案：第一条或换了天的消息写完整日期加时分，
    /// 同一天的只写时分。日期用绝对写法不用“今天/昨天”，文件存下来以后看也不糊涂。
    static func timestamp(for message: RelayMessage, after previous: RelayMessage?) -> String {
        let clock = RelayTime.clockString(from: message.created)
        guard let previous else { return "\(dateString(from: message.created)) \(clock)" }
        guard Calendar.current.isDate(message.created, inSameDayAs: previous.created) else {
            return "\(dateString(from: message.created)) \(clock)"
        }
        return clock
    }

    private static func dateString(from date: Date) -> String {
        let calendar = Calendar.current
        let year = calendar.component(.year, from: date)
        let month = calendar.component(.month, from: date)
        let day = calendar.component(.day, from: date)
        return "\(year)年\(month)月\(day)日"
    }

    /// ISO 8601 时间串，供 JSON 导出里的 created 字段用。
    static func isoString(from date: Date) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.string(from: date)
    }

    /// 导出文件名（VS Code / Notion 的时间戳命名思路）：同一天导两次，
    /// 文件名不带日期会撞名字、保存面板每次都要手动改；现在名字后面
    /// 跟上导出当天的 YYYYMMDD，隔天再导也不会覆盖旧文件。
    /// / \\ : 进不了文件名，换成 -；名字全是非法字符或空白时给个“导出”。
    /// 纯函数，方便测试；日期用绝对写法，文件存下来以后看也不糊涂。
    static func filename(base: String, fileExtension ext: String, date: Date = Date()) -> String {
        let safe = String(base.trimmed.map { "/\\:".contains($0) ? "-" : $0 }).trimmed
        let name = safe.isEmpty ? "导出" : safe
        let calendar = Calendar.current
        let stamp = String(format: "%04d%02d%02d",
                           calendar.component(.year, from: date),
                           calendar.component(.month, from: date),
                           calendar.component(.day, from: date))
        return "\(name)-\(stamp).\(ext)"
    }

    /// 显示用的正文（对话视图和项目导出共用这一份，别两处各写一份）：
    /// 用户消息去掉 “[DevRelay 角色]” 前缀、只留 “[本轮请求]” 后面的
    /// 真正请求；AI 回复去掉 <relay_tasks> 交接块，只留正文。
    static func displayText(for message: RelayMessage, from role: RelayRole,
                            in project: RelayProject) -> String {
        if message.isUser, message.text.hasPrefix("[DevRelay 角色]"),
           let request = message.text.range(of: "\n[本轮请求]\n") {
            return String(message.text[request.upperBound...])
        }
        if !message.isUser { return RelayProtocol.decode(message.text, from: role, in: project).0 }
        return message.text
    }

    /// AI 回复旁的回答模型（ChatGPT / Claude 桌面端每条回复旁都写模型名，
    /// 第二十四轮只在界面上标了，导出里还是只有分支当前用的模型）：分支
    /// 中途换过模型时，导出里也要写清这句是谁答的；用户消息和没记模型的
    /// 旧回复不写，免得编造。
    static func modelLabel(for message: RelayMessage) -> String? {
        guard !message.isUser, let model = message.model?.trimmed, !model.isEmpty else { return nil }
        return model
    }

    /// 中止后留下的半截回复在导出里的标记：对话导出来归档、发给别人复盘
    /// 时，半截回复不标一下，读的人会以为 AI 自己说完了；只标 AI 回复，
    /// 用户消息本来就是完整的，不标。
    static func cancelledLabel(for message: RelayMessage) -> String {
        message.isUser || !message.cancelled ? "" : " · 已中止"
    }

    /// 引用原文：应用里消息上方有“引用原文”芯片，点一下能跳回去；导出
    /// 成文件后芯片没了，读的人不知道这句是在回哪句。按 quoteID 在同一
    /// 份消息里找原文，取首行摘要（和输入框上方引用条同一口径）；原文
    /// 不在导出里（被筛选掉或删掉了）就不写，不编造。
    static func quotedText(for message: RelayMessage, in messages: [RelayMessage],
                           displayText: (RelayMessage) -> String) -> String? {
        guard let quoteID = message.quoteID,
              let quoted = messages.first(where: { $0.id == quoteID }) else { return nil }
        let label = MessageQuote.stripLabel(displayText(quoted))
        guard !label.isEmpty else { return nil }
        return label
    }

    static func quoteLine(for message: RelayMessage, in messages: [RelayMessage],
                          displayText: (RelayMessage) -> String) -> String? {
        quotedText(for: message, in: messages, displayText: displayText).map { "引用：\($0)" }
    }

    /// 导出文件头的分支备注行：分支备注是“一句话说明这个分支负责什么”，
    /// 导出发给别人复盘时，备注跟着文件走，不用另写说明；没写备注时不写这行。
    static func noteLine(for role: RelayRole) -> String? {
        let note = role.note.trimmed
        guard !note.isEmpty else { return nil }
        return "分支备注：\(note)"
    }

    /// 导出整个项目为 Markdown（Notion 的导出整个工作区思路）：数据备份
    /// 是 JSON、只给恢复用，归档留底或发给别人看时要一份能直接读的；
    /// 全部支的对话按分支分节写进一个文件，交接卡跟在各自的分支后面。
    /// 纯函数，方便测试；写文件由界面层用 NSSavePanel 做。
    static func projectMarkdown(project: RelayProject) -> String {
        var lines: [String] = [
            "# \(project.name)",
            "",
            "工作目录：\(project.directory)",
        ]
        // 项目备注（Notion 导出带文档说明的思路）：第二十九轮给导出加了
        // 分支备注，项目备注还没跟上；发给别人复盘时项目是干嘛的不用
        // 另写说明，没写备注时不写这行。
        if !project.note.trimmed.isEmpty {
            lines.append("项目备注：\(project.note.trimmed)")
        }
        lines.append("")
        let roleName = { (id: UUID) in project.role(id)?.name ?? "" }
        for role in project.roles {
            lines.append("## \(role.name)\(role.archived ? "（已归档）" : "")")
            lines.append("")
            lines.append("模型：\(role.model.isEmpty ? role.provider.title : role.model)")
            if let note = noteLine(for: role) { lines.append(note) }
            lines.append("")
            var previous: RelayMessage?
            for message in role.messages {
                let text = displayText(for: message, from: role, in: project)
                guard !text.trimmed.isEmpty || !(message.attachments ?? []).isEmpty else { continue }
                let model = modelLabel(for: message).map { " · 模型：\($0)" } ?? ""
                lines.append("### \(message.isUser ? "用户" : role.name) · \(timestamp(for: message, after: previous))\(model)\(cancelledLabel(for: message))")
                previous = message
                lines.append("")
                if let quote = quoteLine(for: message, in: role.messages,
                                         displayText: { displayText(for: $0, from: role, in: project) }) {
                    lines.append(quote)
                }
                if !text.trimmed.isEmpty { lines.append(text) }
                if message.starred { lines.append("- 已收藏") }
                for attachment in message.attachments ?? [] {
                    lines.append("- 附件：\(attachment.name)")
                }
                if let activity = message.activity, !activity.isEmpty {
                    lines.append("")
                    lines.append("思路与工具调用：")
                    for step in activity { lines.append("- \(step)") }
                }
                lines.append("")
            }
            lines.append(contentsOf: cardSection(for: role, cards: project.cards,
                                                 roleName: roleName, heading: "### 交接卡"))
        }
        while lines.last?.isEmpty == true { lines.removeLast() }
        return lines.joined(separator: "\n") + "\n"
    }

    /// 与本分支有关的交接卡（来源或接收是这个分支）：导出对话时顺带列出来，
    /// 汇报或复盘时不用再另开交接列表对；没有时不写这一节。
    static func relatedCards(for role: RelayRole, in cards: [RelayCard]) -> [RelayCard] {
        cards.filter { $0.source == role.id || $0.target == role.id }
    }

    /// 只导出收藏的消息：星标是对话里的要点，复盘或汇报时只想要这几条，
    /// 不用整段对话导出来再一条条删；没有收藏时调用方不给入口，不导空文件。
    /// 纯函数，方便测试；写文件由界面层用 NSSavePanel 做。
    static func starredMessages(in messages: [RelayMessage]) -> [RelayMessage] {
        messages.filter(\.starred)
    }

    static func markdown(projectName: String, role: RelayRole, messages: [RelayMessage],
                         displayText: (RelayMessage) -> String,
                         cards: [RelayCard] = [], roleName: @escaping (UUID) -> String = { _ in "" }) -> String {
        var lines: [String] = [
            "# \(projectName) — \(role.name)",
            "",
            "模型：\(role.model.isEmpty ? role.provider.title : role.model)",
        ]
        if let note = noteLine(for: role) { lines.append(note) }
        lines.append("")
        var previous: RelayMessage?
        for message in messages {
            let text = displayText(message)
            guard !text.trimmed.isEmpty || !(message.attachments ?? []).isEmpty else { continue }
            let model = modelLabel(for: message).map { " · 模型：\($0)" } ?? ""
            lines.append("## \(message.isUser ? "用户" : role.name) · \(timestamp(for: message, after: previous))\(model)\(cancelledLabel(for: message))")
            previous = message
            lines.append("")
            if let quote = quoteLine(for: message, in: messages, displayText: displayText) {
                lines.append(quote)
            }
            if !text.trimmed.isEmpty { lines.append(text) }
            if message.starred { lines.append("- 已收藏") }
            for attachment in message.attachments ?? [] {
                lines.append("- 附件：\(attachment.name)")
            }
            if let activity = message.activity, !activity.isEmpty {
                lines.append("")
                lines.append("思路与工具调用：")
                for step in activity { lines.append("- \(step)") }
            }
            lines.append("")
        }
        lines.append(contentsOf: cardSection(for: role, cards: cards, roleName: roleName,
                                             heading: "## 交接卡"))
        lines.append(contentsOf: attachmentSection(messages: messages, role: role,
                                                   heading: "## 附件清单"))
        // 去掉末尾多余的空行，文件末尾只留一个换行。
        while lines.last?.isEmpty == true { lines.removeLast() }
        return lines.joined(separator: "\n") + "\n"
    }

    /// 附件清单一节：对话里所有附件汇总成一张表，名字、谁发的、几点发的，
    /// 汇报或复盘时找文件不用再一条一条消息翻；没有附件时不写这一节。
    private static func attachmentSection(messages: [RelayMessage], role: RelayRole,
                                          heading: String) -> [String] {
        let entries = messages.flatMap { message in
            (message.attachments ?? []).map { attachment in
                "- \(attachment.name)（\(message.isUser ? "用户" : role.name) · \(dateString(from: message.created)) \(RelayTime.clockString(from: message.created))）"
            }
        }
        guard !entries.isEmpty else { return [] }
        return [heading, ""] + entries + [""]
    }

    /// 交接卡一节的文本行：Markdown 用 `## 交接卡` 标题，纯文本用 `交接卡：`；
    /// 每张卡一行状态加标题加路由，口令写在下一行缩进处。
    private static func cardSection(for role: RelayRole, cards: [RelayCard],
                                    roleName: @escaping (UUID) -> String, heading: String) -> [String] {
        let related = relatedCards(for: role, in: cards)
        guard !related.isEmpty else { return [] }
        let label = { (id: UUID, fallback: String) -> String in
            let name = roleName(id)
            return name.isEmpty ? fallback : name
        }
        var lines = [heading, ""]
        for card in related {
            lines.append("- [\(card.status.title)] \(card.title)（\(label(card.source, "来源分支")) → \(label(card.target, "接收分支"))）")
            if !card.brief.trimmed.isEmpty { lines.append("  口令：\(card.brief)") }
            // 验收条件和备注是卡的核心：导出只写标题和口令，复盘的人看不出
            // 这张卡做到什么程度算完、又为什么先不确认；勾选状态一起带上。
            for item in AcceptanceChecklist.items(from: card.acceptance,
                                                 checked: Set(card.checkedAcceptance)) {
                lines.append("  \(item.checked ? "[x]" : "[ ]") \(item.text)")
            }
            if !card.note.trimmed.isEmpty { lines.append("  备注：\(card.note)") }
        }
        lines.append("")
        return lines
    }

    /// HTML 导出（Notion / ChatGPT 分享页的思路）：Markdown 适合再编辑，
    /// 发给别人看时 HTML 双击就能在浏览器里打开，不用装应用也不用转格式。
    /// 纯函数：同一份对话，内联样式按 Grokbot 的浅色画布配色写；正文是
    /// Markdown 原文，按 pre-wrap 原样排，不另外转 HTML 渲染，免得把
    /// 代码块和表格转坏；所有插进来的文本都先转义，不拼进原始尖括号。
    static func html(projectName: String, role: RelayRole, messages: [RelayMessage],
                     displayText: (RelayMessage) -> String,
                     cards: [RelayCard] = [], roleName: @escaping (UUID) -> String = { _ in "" }) -> String {
        var parts: [String] = [
            "<!DOCTYPE html>",
            "<html lang=\"zh-CN\">",
            "<head><meta charset=\"utf-8\">",
            "<title>\(escaping("\(projectName) — \(role.name)"))</title>",
            "<style>",
            "body{font-family:-apple-system,'PingFang SC','Microsoft YaHei',sans-serif;background:#FCFCFC;color:#050505;max-width:760px;margin:0 auto;padding:32px 20px;line-height:1.7}",
            "h1{font-size:22px;letter-spacing:-.3px;margin:0 0 4px}",
            ".meta{color:#636363;font-size:13px;margin:0 0 24px}",
            ".message{border:1px solid #E6E5E3;border-radius:14px;padding:14px 16px;margin:0 0 14px;background:#fff}",
            ".message.user{background:#FFF6F1;border-color:#F5D9CC}",
            ".head{font-size:12px;color:#636363;margin-bottom:6px}",
            ".star{color:#E85A24}",
            ".quote{font-size:12px;color:#636363;margin:0 0 6px;border-left:2px solid #E85A24;padding-left:8px}",
            ".body{white-space:pre-wrap;word-break:break-word;font-size:14px}",
            ".activity{margin-top:10px;padding-top:8px;border-top:1px dashed #E6E5E3;color:#636363;font-size:12px}",
            "h2{font-size:16px;margin:28px 0 10px}",
            "ul{padding-left:20px}",
            "li{margin-bottom:4px}",
            "</style></head><body>",
            "<h1>\(escaping("\(projectName) — \(role.name)"))</h1>",
            "<p class=\"meta\">模型：\(escaping(role.model.isEmpty ? role.provider.title : role.model))</p>",
        ]
        if let note = noteLine(for: role) {
            parts.append("<p class=\"meta\">\(escaping(note))</p>")
        }
        var previous: RelayMessage?
        for message in messages {
            let text = displayText(message)
            guard !text.trimmed.isEmpty || !(message.attachments ?? []).isEmpty else { continue }
            let who = message.isUser ? "用户" : role.name
            let model = modelLabel(for: message).map { " · 模型：\(escaping($0))" } ?? ""
            let cancelled = cancelledLabel(for: message)
            parts.append("<div class=\"message\(message.isUser ? " user" : "")\">")
            parts.append("<div class=\"head\">\(escaping(who)) · \(escaping(timestamp(for: message, after: previous)))\(model)\(cancelled)"
                + (message.starred ? " <span class=\"star\">★ 已收藏</span>" : "") + "</div>")
            previous = message
            if let quote = quoteLine(for: message, in: messages, displayText: displayText) {
                parts.append("<div class=\"quote\">\(escaping(quote))</div>")
            }
            if !text.trimmed.isEmpty { parts.append("<div class=\"body\">\(escaping(text))</div>") }
            for attachment in message.attachments ?? [] {
                parts.append("<div class=\"head\">附件：\(escaping(attachment.name))</div>")
            }
            if let activity = message.activity, !activity.isEmpty {
                parts.append("<div class=\"activity\">思路与工具调用：<ul>"
                    + activity.map { "<li>\(escaping($0))</li>" }.joined() + "</ul></div>")
            }
            parts.append("</div>")
        }
        let related = relatedCards(for: role, in: cards)
        if !related.isEmpty {
            let label = { (id: UUID, fallback: String) -> String in
                let name = roleName(id)
                return name.isEmpty ? fallback : name
            }
            parts.append("<h2>交接卡</h2><ul>")
            for card in related {
                parts.append("<li>[\(escaping(card.status.title))] \(escaping(card.title))"
                    + "（\(escaping(label(card.source, "来源分支")))"
                    + " → \(escaping(label(card.target, "接收分支")))"
                    + "）</li>")
                if !card.brief.trimmed.isEmpty {
                    parts.append("<li>口令：\(escaping(card.brief))</li>")
                }
                for item in AcceptanceChecklist.items(from: card.acceptance,
                                                     checked: Set(card.checkedAcceptance)) {
                    parts.append("<li>\(item.checked ? "[x]" : "[ ]") \(escaping(item.text))</li>")
                }
                if !card.note.trimmed.isEmpty {
                    parts.append("<li>备注：\(escaping(card.note))</li>")
                }
            }
            parts.append("</ul>")
        }
        let entries = messages.flatMap { message in
            (message.attachments ?? []).map { attachment in
                "<li>\(escaping(attachment.name))（\(message.isUser ? "用户" : role.name) · "
                    + "\(escaping(dateString(from: message.created))) "
                    + "\(escaping(RelayTime.clockString(from: message.created)))）</li>"
            }
        }
        if !entries.isEmpty {
            parts.append("<h2>附件清单</h2><ul>" + entries.joined() + "</ul>")
        }
        parts.append("</body></html>")
        return parts.joined(separator: "\n") + "\n"
    }

    /// HTML 转义：& < > " 四个字符，插进页面之前先转掉，不拼原始尖括号。
    static func escaping(_ text: String) -> String {
        text.replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
            .replacingOccurrences(of: "\"", with: "&quot;")
    }

    /// 纯文本导出：同一份对话，不带 Markdown 标记，粘贴到别处不用再清格式。
    static func plainText(projectName: String, role: RelayRole, messages: [RelayMessage],
                          displayText: (RelayMessage) -> String,
                          cards: [RelayCard] = [], roleName: @escaping (UUID) -> String = { _ in "" }) -> String {
        var lines: [String] = [
            "\(projectName) — \(role.name)",
            "",
            "模型：\(role.model.isEmpty ? role.provider.title : role.model)",
        ]
        if let note = noteLine(for: role) { lines.append(note) }
        lines.append("")
        var previous: RelayMessage?
        for message in messages {
            let text = displayText(message)
            guard !text.trimmed.isEmpty || !(message.attachments ?? []).isEmpty else { continue }
            let model = modelLabel(for: message).map { " · 模型：\($0)" } ?? ""
            lines.append("\(message.isUser ? "用户" : role.name) · \(timestamp(for: message, after: previous))\(model)\(cancelledLabel(for: message))：")
            previous = message
            if let quote = quoteLine(for: message, in: messages, displayText: displayText) {
                lines.append(quote)
            }
            if !text.trimmed.isEmpty { lines.append(text) }
            if message.starred { lines.append("已收藏") }
            for attachment in message.attachments ?? [] {
                lines.append("附件：\(attachment.name)")
            }
            if let activity = message.activity, !activity.isEmpty {
                lines.append("思路与工具调用：")
                for step in activity { lines.append("- \(step)") }
            }
            lines.append("")
        }
        lines.append(contentsOf: cardSection(for: role, cards: cards, roleName: roleName,
                                             heading: "交接卡："))
        lines.append(contentsOf: attachmentSection(messages: messages, role: role,
                                                   heading: "附件清单："))
        while lines.last?.isEmpty == true { lines.removeLast() }
        return lines.joined(separator: "\n") + "\n"
    }

    /// JSON 导出：同一份对话，结构化数据，方便别的工具读取或归档。
    /// 编码失败时返回空消息列表的 JSON，不抛错、不拦导出。
    static func json(projectName: String, role: RelayRole, messages: [RelayMessage],
                     displayText: (RelayMessage) -> String,
                     cards: [RelayCard] = [], roleName: @escaping (UUID) -> String = { _ in "" }) -> String {
        struct ExportedMessage: Codable {
            var speaker: String
            var text: String
            var created: String
            var starred: Bool
            var attachments: [String]
            var activity: [String]
            var model: String?
            var cancelled: Bool
            var quoteID: UUID?
            var quote: String?
        }
        struct ExportedCard: Codable {
            var title: String
            var status: String
            var source: String
            var target: String
            var created: String
            var brief: String
            var acceptance: [String]
            var checkedAcceptance: [Int]
            var note: String
        }
        struct ExportedAttachment: Codable {
            var name: String
            var speaker: String
            var created: String
        }
        struct ExportedConversation: Codable {
            var project: String
            var role: String
            var model: String
            var note: String
            var messages: [ExportedMessage]
            var cards: [ExportedCard]
            var attachments: [ExportedAttachment]
        }
        let label = { (id: UUID, fallback: String) -> String in
            let name = roleName(id)
            return name.isEmpty ? fallback : name
        }
        let exported = ExportedConversation(
            project: projectName, role: role.name,
            model: role.model.isEmpty ? role.provider.title : role.model,
            note: role.note.trimmed,
            messages: messages.compactMap { message in
                let text = displayText(message)
                guard !text.trimmed.isEmpty || !(message.attachments ?? []).isEmpty else { return nil }
                return ExportedMessage(
                    speaker: message.isUser ? "用户" : role.name,
                    text: text, created: isoString(from: message.created), starred: message.starred,
                    attachments: (message.attachments ?? []).map(\.name),
                    activity: message.activity ?? [], model: modelLabel(for: message),
                    cancelled: message.cancelled, quoteID: message.quoteID,
                    quote: quotedText(for: message, in: messages, displayText: displayText))
            },
            cards: relatedCards(for: role, in: cards).map { card in
                ExportedCard(title: card.title, status: card.status.title,
                             source: label(card.source, "来源分支"),
                             target: label(card.target, "接收分支"),
                             created: isoString(from: card.created),
                             brief: card.brief,
                             acceptance: AcceptanceChecklist.items(
                                from: card.acceptance,
                                checked: Set(card.checkedAcceptance)).map(\.text),
                             checkedAcceptance: card.checkedAcceptance,
                             note: card.note)
            },
            attachments: messages.flatMap { message in
                (message.attachments ?? []).map { attachment in
                    ExportedAttachment(name: attachment.name,
                                       speaker: message.isUser ? "用户" : role.name,
                                       created: isoString(from: message.created))
                }
            })
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(exported),
              let text = String(data: data, encoding: .utf8) else { return "{\"messages\":[]}\n" }
        return text + "\n"
    }
}
