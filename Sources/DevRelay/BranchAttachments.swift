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
    /// 附件所在消息的发送时间：同名文件发过好几次时，日期比摘要更能分清
    /// 是哪一次发的；旧数据没有时间时为 nil，不显示、不编造。
    let messageCreated: Date?

    /// 显式写出初始化：messageCreated 是带默认值的 let，合成的
    /// memberwise 初始化不带它（第二十八轮 QuickSwitchItem 的教训），
    /// 旧的构造点不传时按 nil 算。
    init(attachment: RelayAttachment, messageIndex: Int, snippet: String,
         isUserMessage: Bool, messageCreated: Date? = nil) {
        self.attachment = attachment
        self.messageIndex = messageIndex
        self.snippet = snippet
        self.isUserMessage = isUserMessage
        self.messageCreated = messageCreated
    }
}

enum BranchAttachments {
    /// 附件一览里的类型筛选（Slack 文件浏览的筛选思路）：图片和文件分开看，
    /// 找截图不用在文档里翻，找文档不用在截图里翻。
    enum Kind: String, CaseIterable, Sendable {
        case all, images, files

        var title: String {
            switch self {
            case .all: "全部"
            case .images: "图片"
            case .files: "文件"
            }
        }
    }

    /// 是否有筛选动过默认（Linear 清除筛选的思路，和待处理总览、
    /// 全局搜索一键清除同一条线）：类型、发送者、排序、时间范围
    /// 都记进偏好下次打开接着上次口径，找完文件想回到全看时
    /// 一个一个点回去太绕；任一处不是默认就给“清除筛选”入口，
    /// 点一下全回默认、偏好跟着存盘。文件名搜索有自己的清空
    /// 按钮，不算在这里，清除筛选也不动它。纯函数，方便测试。
    static func hasActiveFilter(kind: Kind = .all, sender: Sender = .all,
                                sort: Sort = .messageOrder,
                                range: GlobalSearch.TimeRange = .all) -> Bool {
        kind != .all || sender != .all || sort != .messageOrder || range != .all
    }

    /// 按类型筛附件：图片是 isImage 的，其余是文件；全部不限制。
    static func filter(entries: [BranchAttachmentEntry], kind: Kind) -> [BranchAttachmentEntry] {
        switch kind {
        case .all: entries
        case .images: entries.filter { $0.attachment.isImage }
        case .files: entries.filter { !$0.attachment.isImage }
        }
    }

    /// 附件一览里的发送者筛选（Slack 文件浏览按发送者筛的思路）：
    /// 自己发的需求截图和 AI 产出的文件混在一起，找 AI 给的那份
    /// 报告不用在自己的附件里翻。
    enum Sender: String, CaseIterable, Sendable {
        case all, mine, ai

        var title: String {
            switch self {
            case .all: "全部"
            case .mine: "我发的"
            case .ai: "AI 发的"
            }
        }
    }

    /// 按发送者筛附件：我发的是用户消息带的，其余是 AI 回复带的；
    /// 全部不限制。和类型、文件名筛选叠加用。
    static func filter(entries: [BranchAttachmentEntry], sender: Sender) -> [BranchAttachmentEntry] {
        switch sender {
        case .all: entries
        case .mine: entries.filter(\.isUserMessage)
        case .ai: entries.filter { !$0.isUserMessage }
        }
    }

    /// 按时间范围筛附件（Slack / GitHub 搜索时间筛选的思路，和
    /// 全局搜索、收藏一览同一条线）：附件攒了几个月，只想看这周
    /// 发的截图或文件时不用翻过一堆旧的；口径和全局搜索的时间
    /// 范围一致（今天按自然日、7 天 / 30 天按 24 小时回推）。
    /// 旧数据没有消息时间时，限了范围就筛掉——证明不了它在范围
    /// 内，硬留着会把几个月前的也混进来；全部时间时原样留。
    static func filter(entries: [BranchAttachmentEntry], range: GlobalSearch.TimeRange,
                       now: Date = Date()) -> [BranchAttachmentEntry] {
        guard range != .all else { return entries }
        return entries.filter { entry in
            guard let created = entry.messageCreated else { return false }
            return range.contains(created, now: now)
        }
    }

    /// 按文件名搜附件：空查询返回全部，不区分大小写；和类型筛选叠加用，
    /// 附件多了先按类型收窄、再按名字找，比一条一条翻快。
    static func search(entries: [BranchAttachmentEntry], query: String) -> [BranchAttachmentEntry] {
        let query = query.trimmed
        guard !query.isEmpty else { return entries }
        return entries.filter { $0.attachment.name.localizedCaseInsensitiveContains(query) }
    }

    /// 附件一览的排序（Finder 的排序思路）：默认按消息顺序，大文件多的
    /// 时候按大小找最大的、按名字找某个文件，比一条一条翻快；
    /// 大小相同时保持消息顺序，Swift 的 sorted 本来就是稳定的。
    enum Sort: String, CaseIterable, Sendable {
        case messageOrder, size, name

        var title: String {
            switch self {
            case .messageOrder: "按消息顺序"
            case .size: "按大小"
            case .name: "按名字"
            }
        }
    }

    /// 按指定方式排附件：大小是大的在前、没有大小的旧数据按 0 算沉底；
    /// 名字不区分大小写；消息顺序原样返回。
    static func sorted(entries: [BranchAttachmentEntry], by sort: Sort) -> [BranchAttachmentEntry] {
        switch sort {
        case .messageOrder:
            return entries
        case .size:
            return entries.sorted { ($0.attachment.size ?? 0) > ($1.attachment.size ?? 0) }
        case .name:
            return entries.sorted {
                $0.attachment.name.localizedCaseInsensitiveCompare($1.attachment.name) == .orderedAscending
            }
        }
    }

    /// 附件一览的总计：共几张、合计多大；旧数据都没有大小时只写张数，不编造。
    static func summary(entries: [BranchAttachmentEntry]) -> String {
        let known = entries.compactMap(\.attachment.size)
        if known.isEmpty { return "共 \(entries.count) 个附件" }
        return "共 \(entries.count) 个附件 · 合计 \(AttachmentSize.string(bytes: known.reduce(0, +)))"
    }

    /// 把现在列出来的附件写成 Markdown 清单（Slack 文件浏览复制
    /// 清单 / GitHub 清单贴汇报的思路）：汇报里列这支发过哪些
    /// 文件时，以前只能导出原文件或一条一条抄名字；复制的就是
    /// 筛出来的这几条，名字、大小、谁发的、多久前和所在消息
    /// 首行一起带上。旧数据没有大小或时间时那一段不写，不编造。
    static func markdown(entries: [BranchAttachmentEntry], roleName: String,
                         now: Date = Date()) -> String {
        var lines = ["# \(roleName) — 附件清单", "", summary(entries: entries), ""]
        for entry in entries {
            var details: [String] = []
            if let size = entry.attachment.size {
                details.append(AttachmentSize.string(bytes: size))
            }
            details.append(entry.isUserMessage ? "我发的" : "AI 发的")
            if let created = entry.messageCreated {
                details.append(RelayTime.agoString(from: created, now: now))
            }
            lines.append("- \(entry.attachment.name)（\(details.joined(separator: " · "))）— \(entry.snippet)")
        }
        return lines.joined(separator: "\n") + "\n"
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
                                                     snippet: snippet, isUserMessage: message.isUser,
                                                     messageCreated: message.created))
            }
        }
        return entries
    }
}
