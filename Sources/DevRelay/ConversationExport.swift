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
}
