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

    /// 与本分支有关的交接卡（来源或接收是这个分支）：导出对话时顺带列出来，
    /// 汇报或复盘时不用再另开交接列表对；没有时不写这一节。
    static func relatedCards(for role: RelayRole, in cards: [RelayCard]) -> [RelayCard] {
        cards.filter { $0.source == role.id || $0.target == role.id }
    }

    static func markdown(projectName: String, role: RelayRole, messages: [RelayMessage],
                         displayText: (RelayMessage) -> String,
                         cards: [RelayCard] = [], roleName: @escaping (UUID) -> String = { _ in "" }) -> String {
        var lines: [String] = [
            "# \(projectName) — \(role.name)",
            "",
            "模型：\(role.model.isEmpty ? role.provider.title : role.model)",
            "",
        ]
        var previous: RelayMessage?
        for message in messages {
            let text = displayText(message)
            guard !text.trimmed.isEmpty || !(message.attachments ?? []).isEmpty else { continue }
            lines.append("## \(message.isUser ? "用户" : role.name) · \(timestamp(for: message, after: previous))")
            previous = message
            lines.append("")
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
        }
        lines.append("")
        return lines
    }

    /// 纯文本导出：同一份对话，不带 Markdown 标记，粘贴到别处不用再清格式。
    static func plainText(projectName: String, role: RelayRole, messages: [RelayMessage],
                          displayText: (RelayMessage) -> String,
                          cards: [RelayCard] = [], roleName: @escaping (UUID) -> String = { _ in "" }) -> String {
        var lines: [String] = [
            "\(projectName) — \(role.name)",
            "",
            "模型：\(role.model.isEmpty ? role.provider.title : role.model)",
            "",
        ]
        var previous: RelayMessage?
        for message in messages {
            let text = displayText(message)
            guard !text.trimmed.isEmpty || !(message.attachments ?? []).isEmpty else { continue }
            lines.append("\(message.isUser ? "用户" : role.name) · \(timestamp(for: message, after: previous))：")
            previous = message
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
        }
        struct ExportedCard: Codable {
            var title: String
            var status: String
            var source: String
            var target: String
            var created: String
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
            messages: messages.compactMap { message in
                let text = displayText(message)
                guard !text.trimmed.isEmpty || !(message.attachments ?? []).isEmpty else { return nil }
                return ExportedMessage(
                    speaker: message.isUser ? "用户" : role.name,
                    text: text, created: isoString(from: message.created), starred: message.starred,
                    attachments: (message.attachments ?? []).map(\.name),
                    activity: message.activity ?? [])
            },
            cards: relatedCards(for: role, in: cards).map { card in
                ExportedCard(title: card.title, status: card.status.title,
                             source: label(card.source, "来源分支"),
                             target: label(card.target, "接收分支"),
                             created: isoString(from: card.created))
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
