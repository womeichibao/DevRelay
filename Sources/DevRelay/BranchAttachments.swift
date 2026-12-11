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
    /// 附件一览里的类型筛选（Slack 文件浏览的筛选思路）：图片和文件分开看，
    /// 找截图不用在文档里翻，找文档不用在截图里翻。
    enum Kind: String, CaseIterable {
        case all, images, files

        var title: String {
            switch self {
            case .all: "全部"
            case .images: "图片"
            case .files: "文件"
            }
        }
    }

    /// 按类型筛附件：图片是 isImage 的，其余是文件；全部不限制。
    static func filter(entries: [BranchAttachmentEntry], kind: Kind) -> [BranchAttachmentEntry] {
        switch kind {
        case .all: entries
        case .images: entries.filter { $0.attachment.isImage }
        case .files: entries.filter { !$0.attachment.isImage }
        }
    }

    /// 按文件名搜附件：空查询返回全部，不区分大小写；和类型筛选叠加用，
    /// 附件多了先按类型收窄、再按名字找，比一条一条翻快。
    static func search(entries: [BranchAttachmentEntry], query: String) -> [BranchAttachmentEntry] {
        let query = query.trimmed
        guard !query.isEmpty else { return entries }
        return entries.filter { $0.attachment.name.localizedCaseInsensitiveContains(query) }
    }

    /// 附件所在消息的 id：条目只记了第几条消息，按下标取 id，越界返回 nil；
    /// 附件一览的“定位到消息”靠它跳回对话。
    static func messageID(of entry: BranchAttachmentEntry, in messages: [RelayMessage]) -> UUID? {
        guard entry.messageIndex >= 0, entry.messageIndex < messages.count else { return nil }
        return messages[entry.messageIndex].id
    }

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
