import Foundation

/// 分支附件一览（Slack / Linear 的文件浏览思路）：附件散在各条消息里，
/// 发过什么文件、是哪条消息带的，不用一条一条翻对话。
/// 纯函数做收集，打开文件由界面层调 store.attachmentURL + NSWorkspace。
struct BranchAttachmentEntry: Equatable, Sendable {
    let attachment: RelayAttachment
    /// 附件所在消息是第几条（从 0 数），点开条目后可按这个定位回对话。
    let messageIndex: Int
    /// 附件所在消息的首行（最多 40 字），一眼看出这个文件是干嘛的。
    let snippet: String
    let isUserMessage: Bool
}

enum BranchAttachments {
    /// 按消息顺序收集全部附件：同一条消息多个附件按原顺序排，
    /// 没有正文的消息用“用户消息”/“AI 回复”当摘要。
    static func collect(from messages: [RelayMessage]) -> [BranchAttachmentEntry] {
        var entries: [BranchAttachmentEntry] = []
        for (index, message) in messages.enumerated() {
            let firstLine = message.text.components(separatedBy: .newlines)
                .map(\.trimmed).first { !$0.isEmpty } ?? ""
            let snippet = firstLine.isEmpty
                ? (message.isUser ? "用户消息" : "AI 回复")
                : firstLine.capped(40)
            for attachment in message.attachments ?? [] {
                entries.append(BranchAttachmentEntry(attachment: attachment, messageIndex: index,
                                                     snippet: snippet, isUserMessage: message.isUser))
            }
        }
        return entries
    }
}
