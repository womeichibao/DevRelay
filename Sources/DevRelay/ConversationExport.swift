import Foundation

/// 把一段对话导出成 Markdown（ChatGPT 桌面端的导出思路）：项目名、分支名、
/// 模型一行打头，用户消息和 AI 回复按顺序排，附件只列名字，思路与工具调用
/// 附在回复后面。纯函数，方便测试；写文件由界面层用 NSSavePanel 做。
enum ConversationExport {
    static func markdown(projectName: String, role: RelayRole, messages: [RelayMessage],
                         displayText: (RelayMessage) -> String) -> String {
        var lines: [String] = [
            "# \(projectName) — \(role.name)",
            "",
            "模型：\(role.model.isEmpty ? role.provider.title : role.model)",
            "",
        ]
        for message in messages {
            let text = displayText(message)
            guard !text.trimmed.isEmpty || !(message.attachments ?? []).isEmpty else { continue }
            lines.append("## \(message.isUser ? "用户" : role.name)")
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
        // 去掉末尾多余的空行，文件末尾只留一个换行。
        while lines.last?.isEmpty == true { lines.removeLast() }
        return lines.joined(separator: "\n") + "\n"
    }

    /// 纯文本导出：同一份对话，不带 Markdown 标记，粘贴到别处不用再清格式。
    static func plainText(projectName: String, role: RelayRole, messages: [RelayMessage],
                          displayText: (RelayMessage) -> String) -> String {
        var lines: [String] = [
            "\(projectName) — \(role.name)",
            "",
            "模型：\(role.model.isEmpty ? role.provider.title : role.model)",
            "",
        ]
        for message in messages {
            let text = displayText(message)
            guard !text.trimmed.isEmpty || !(message.attachments ?? []).isEmpty else { continue }
            lines.append("\(message.isUser ? "用户" : role.name)：")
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
        while lines.last?.isEmpty == true { lines.removeLast() }
        return lines.joined(separator: "\n") + "\n"
    }

    /// JSON 导出：同一份对话，结构化数据，方便别的工具读取或归档。
    /// 编码失败时返回空消息列表的 JSON，不抛错、不拦导出。
    static func json(projectName: String, role: RelayRole, messages: [RelayMessage],
                     displayText: (RelayMessage) -> String) -> String {
        struct ExportedMessage: Codable {
            var speaker: String
            var text: String
            var starred: Bool
            var attachments: [String]
            var activity: [String]
        }
        struct ExportedConversation: Codable {
            var project: String
            var role: String
            var model: String
            var messages: [ExportedMessage]
        }
        let exported = ExportedConversation(
            project: projectName, role: role.name,
            model: role.model.isEmpty ? role.provider.title : role.model,
            messages: messages.compactMap { message in
                let text = displayText(message)
                guard !text.trimmed.isEmpty || !(message.attachments ?? []).isEmpty else { return nil }
                return ExportedMessage(
                    speaker: message.isUser ? "用户" : role.name,
                    text: text, starred: message.starred,
                    attachments: (message.attachments ?? []).map(\.name),
                    activity: message.activity ?? [])
            })
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(exported),
              let text = String(data: data, encoding: .utf8) else { return "{\"messages\":[]}\n" }
        return text + "\n"
    }
}
