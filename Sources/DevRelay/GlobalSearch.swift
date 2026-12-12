import Foundation

/// 全局搜索（Slack 的全局搜索思路）：⌘F 只在当前对话里找，记得一句话、
//  不记得在哪个分支时就得一个个点开翻；全局搜索在整个项目里找，
//  点一下结果就跳到那个分支的那条消息。匹配逻辑是纯函数，方便测试。
enum GlobalSearch {
    /// 搜索选项（VS Code / Xcode 的搜索选项思路）：搜代码标识符时 “Card”
    /// 和 “card” 是两个东西，“卡” 不该命中 “卡片”；对话内 ⌘F 第三十三轮
    /// 已经有了，全局搜索还是不区分大小写的包含匹配，这里补齐同一口径。
    /// 两个开关都关着时和以前的行为一致。
    struct Options: Equatable, Sendable {
        /// 区分大小写：关着时 “Card” 也能找到 “card”。
        var caseSensitive = false
        /// 全词匹配：开着时只找独立成词的命中，“卡” 不命中 “卡片”。
        var wholeWord = false
    }

    /// 一段正文是否命中查询：按搜索选项走 firstMatchRange（词字符定义和
    /// ConversationSearch 一致：字母、数字、下划线）；空查询不命中。
    static func matches(_ text: String, query: String, options: Options = Options()) -> Bool {
        firstMatchRange(in: text, query: query, options: options) != nil
    }

    /// 命中处在正文里的范围：摘要取上下文、高亮分段都按这个范围算，
    /// 和匹配口径一致（区分大小写时只找同大小写的，全词时只找独立成词的）。
    /// 小写可能改变极少数非常规字符的长度（如土耳其语 İ），和第十八轮
    /// 命中高亮同一个取舍：返回的范围直接用来切原文。
    static func firstMatchRange(in text: String, query: String,
                                options: Options = Options()) -> Range<String.Index>? {
        let needle = query.trimmed
        guard !needle.isEmpty else { return nil }
        let hay = options.caseSensitive ? text : text.lowercased()
        let target = options.caseSensitive ? needle : needle.lowercased()
        var cursor = hay.startIndex
        while let found = hay[cursor...].range(of: target) {
            if options.wholeWord {
                let beforeOK = found.lowerBound == hay.startIndex
                    || !isWordCharacter(hay[hay.index(before: found.lowerBound)])
                let afterOK = found.upperBound == hay.endIndex
                    || !isWordCharacter(hay[found.upperBound])
                guard beforeOK && afterOK else {
                    cursor = hay.index(after: found.lowerBound)
                    continue
                }
            }
            return found
        }
        return nil
    }

    /// 词字符：字母、数字、下划线，和 ConversationSearch 同一条定义。
    private static func isWordCharacter(_ character: Character) -> Bool {
        character.isLetter || character.isNumber || character == "_"
    }

    struct Hit: Identifiable, Sendable {
        let roleID: UUID
        let roleName: String
        let projectID: UUID
        let projectName: String
        let message: RelayMessage

        var id: UUID { message.id }
    }

    /// 按项目里的分支顺序、分支内按消息顺序返回命中。query 为空时返回空数组；
    /// 已归档的分支不搜，归档就是不想再被翻出来。
    static func search(in project: RelayProject, query: String, options: Options = Options()) -> [Hit] {
        let needle = query.trimmed
        guard !needle.isEmpty else { return [] }
        var hits: [Hit] = []
        for role in project.roles where !role.archived {
            for message in role.messages where matches(searchableText(message), query: query, options: options) {
                hits.append(Hit(roleID: role.id, roleName: role.name,
                                projectID: project.id, projectName: project.name, message: message))
            }
        }
        return hits
    }

    /// 跨项目搜：在全部项目里找，记得一句话、连哪个项目都不记得时也不用
    /// 一个个切过去翻；按项目顺序、项目内按分支顺序返回命中。
    static func search(in projects: [RelayProject], query: String, options: Options = Options()) -> [Hit] {
        projects.flatMap { search(in: $0, query: query, options: options) }
    }

    /// 交接卡命中：点一下跳到接收分支、打开这张卡的详情页。卡片的
    /// 标题、口令、验收条件和备注都搜，状态和路由一起显示，点开前就知道是哪张卡。
    struct CardHit: Identifiable, Sendable {
        let card: RelayCard
        let targetID: UUID
        let targetName: String
        let sourceName: String
        let projectID: UUID
        let projectName: String

        var id: UUID { card.id }
    }

    /// 按项目里的卡片顺序返回命中：标题、口令、验收条件和备注都搜；空查询返回空数组；
    /// 接收分支已归档的卡不搜，归档就是不想再被翻出来。备注是用户自己写的
    /// “为什么先不确认、要等谁”，只记得备注里写了什么时也要能找到这张卡。
    static func searchCards(in project: RelayProject, query: String, options: Options = Options()) -> [CardHit] {
        let needle = query.trimmed
        guard !needle.isEmpty else { return [] }
        let archived = Set(project.roles.filter(\.archived).map(\.id))
        return project.cards.compactMap { card in
            guard !archived.contains(card.target),
                  matches(card.title + "\n" + card.brief + "\n" + card.acceptance + "\n" + card.note,
                          query: query, options: options)
            else { return nil }
            return CardHit(card: card, targetID: card.target,
                           targetName: project.role(card.target)?.name ?? "已删除",
                           sourceName: project.role(card.source)?.name ?? "已删除",
                           projectID: project.id, projectName: project.name)
        }
    }

    /// 跨项目搜卡：按项目顺序返回命中，点一下切到那个项目、打开卡片详情。
    static func searchCards(in projects: [RelayProject], query: String, options: Options = Options()) -> [CardHit] {
        projects.flatMap { searchCards(in: $0, query: query, options: options) }
    }

    /// 分支命中：只记得分支是干嘛的、不记得叫什么时，按备注或模型找；
    /// 侧边栏搜索只筛当前项目，全局搜索跨项目找。点一下切到那个分支。
    struct RoleHit: Identifiable, Sendable {
        let roleID: UUID
        let roleName: String
        let model: String
        let note: String
        let projectID: UUID
        let projectName: String
        /// 发给该分支、等审核的待确认卡数：搜到分支、准备跳过去之前就知道
        /// 有没有卡等着审，和 ⌘K 快速切换行同一条线。
        let pending: Int
        /// 正在执行一轮：跳过去之前就知道这个分支正在跑，不用切过去才发现；
        /// 和 ⌘K 行、@ 提及建议行同一条线。
        let running: Bool
        /// 未读消息数：跳过去之前就知道这个分支有新消息没看，和 ⌘K 行
        /// 同一条线；待确认用暖橙，未读用灰字，不混在一起。
        let unread: Int
        /// 有没有没发出去的草稿：切走的分支里还留着半句话，搜到时
        /// 先标出来，和侧边栏分支行、⌘K 行的草稿标记同一条线。
        let draft: Bool

        var id: UUID { roleID }

        /// 显式写出初始化：pending 和 running 是带默认值的 let，合成的
        /// memberwise 初始化不带它们（第二十八轮 QuickSwitchItem 的教训），
        /// 旧的构造点不传时按 0 / false 算。unread、draft 同款。
        init(roleID: UUID, roleName: String, model: String, note: String,
             projectID: UUID, projectName: String, pending: Int = 0, running: Bool = false,
             unread: Int = 0, draft: Bool = false) {
            self.roleID = roleID
            self.roleName = roleName
            self.model = model
            self.note = note
            self.projectID = projectID
            self.projectName = projectName
            self.pending = pending
            self.running = running
            self.unread = unread
            self.draft = draft
        }
    }

    /// 按项目里的分支顺序返回分支命中：名字、模型（含提供方名）、备注
    /// 或项目名含查询词就算命中，不区分大小写；空查询返回空数组；
    /// 已归档的分支不搜，归档就是不想再被翻出来。项目名也算（Linear
    /// 命令面板按工作区找的思路）：只记得是哪个项目、忘了分支叫什么
    /// 时敲项目名，那个项目的分支都列出来挑；侧边栏分支搜索只搜
    /// 当前项目，项目名对它没意义，不跟着改。
    static func searchRoles(in project: RelayProject, query: String,
                            runningIDs: Set<UUID> = [], draftIDs: Set<UUID> = [],
                            options: Options = Options()) -> [RoleHit] {
        let needle = query.trimmed
        guard !needle.isEmpty else { return [] }
        return project.roles.filter { !$0.archived }.compactMap { role in
            let model = role.model.isEmpty ? role.provider.title : role.model
            // 项目备注也参与匹配（和 ⌘K 按项目备注找分支同一条线）：
            // 只记得项目是干嘛的、忘了叫什么时，敲备注里的词把那个
            // 项目的分支都列出来挑。
            guard matches(role.name, query: query, options: options)
                || matches(model, query: query, options: options)
                || matches(role.note, query: query, options: options)
                || matches(project.name, query: query, options: options)
                || matches(project.note, query: query, options: options) else { return nil }
            return RoleHit(roleID: role.id, roleName: role.name, model: model,
                           note: role.note, projectID: project.id, projectName: project.name,
                           pending: project.pendingCardCount(for: role.id),
                           running: runningIDs.contains(role.id),
                           unread: role.unreadCount,
                           draft: draftIDs.contains(role.id))
        }
    }

    /// 跨项目搜分支：按项目顺序返回命中，点一下切到那个项目、打开分支。
    static func searchRoles(in projects: [RelayProject], query: String,
                            runningIDs: Set<UUID> = [], draftIDs: Set<UUID> = [],
                            options: Options = Options()) -> [RoleHit] {
        projects.flatMap {
            searchRoles(in: $0, query: query, runningIDs: runningIDs,
                        draftIDs: draftIDs, options: options)
        }
    }

    /// 附件命中：点一下跳到它所在分支的那条消息。文件名是唯一能搜到的
    /// 东西——附件内容不在本地文本里，搜名字就够用了。
    struct AttachmentHit: Identifiable, Sendable {
        let attachment: RelayAttachment
        let messageID: UUID
        let messageCreated: Date
        let isUser: Bool
        let roleID: UUID
        let roleName: String
        let projectID: UUID
        let projectName: String
        /// 附件所在消息的首行摘要：同名文件好几个时，只看名字分不清是为
        /// 哪句话发的，看摘要才知道。
        let snippet: String

        var id: UUID { attachment.id }

        /// 显式写出 memberwise 初始化：只加 snippet 一个带默认值的字段时，
        /// 合成的 memberwise 初始化在 CI 上可能不认这个参数（第二十八轮的
        /// QuickSwitchItem 就是这么红的），显式写出来最稳。
        init(attachment: RelayAttachment, messageID: UUID, messageCreated: Date, isUser: Bool,
             roleID: UUID, roleName: String, projectID: UUID, projectName: String,
             snippet: String = "") {
            self.attachment = attachment
            self.messageID = messageID
            self.messageCreated = messageCreated
            self.isUser = isUser
            self.roleID = roleID
            self.roleName = roleName
            self.projectID = projectID
            self.projectName = projectName
            self.snippet = snippet
        }
    }

    /// 附件命中行的消息摘要：取那条消息的首行（最多 40 字），和附件一览的
    /// 摘要同一条线；用户消息去掉 “[DevRelay 角色]” 前缀、只留真正请求；
    /// 没有正文的消息写“用户消息”/“AI 回复”，不留空。
    static func snippet(for message: RelayMessage) -> String {
        let firstLine = searchableText(message).components(separatedBy: .newlines)
            .map(\.trimmed).first { !$0.isEmpty } ?? ""
        return firstLine.isEmpty ? (message.isUser ? "用户消息" : "AI 回复") : firstLine.capped(40)
    }

    /// 按项目里的分支顺序、分支内按消息顺序返回附件命中：文件名含查询词
    /// 就算命中，不区分大小写；空查询返回空数组；已归档的分支不搜，
    /// 归档就是不想再被翻出来。
    static func searchAttachments(in project: RelayProject, query: String, options: Options = Options()) -> [AttachmentHit] {
        let needle = query.trimmed
        guard !needle.isEmpty else { return [] }
        var hits: [AttachmentHit] = []
        for role in project.roles where !role.archived {
            for message in role.messages {
                for attachment in message.attachments ?? []
                    where matches(attachment.name, query: query, options: options) {
                    hits.append(AttachmentHit(
                        attachment: attachment, messageID: message.id,
                        messageCreated: message.created, isUser: message.isUser,
                        roleID: role.id, roleName: role.name,
                        projectID: project.id, projectName: project.name,
                        snippet: snippet(for: message)))
                }
            }
        }
        return hits
    }

    /// 跨项目搜附件：按项目顺序返回命中，点一下切到那个项目、跳到那条消息。
    static func searchAttachments(in projects: [RelayProject], query: String, options: Options = Options()) -> [AttachmentHit] {
        projects.flatMap { searchAttachments(in: $0, query: query, options: options) }
    }

    /// 结果类型（Slack / Linear 的搜索类型筛选思路）：同句话在分支、卡片、
    /// 消息、附件里都出现过时，只想看其中一类；默认全部，和以前一样。
    enum Kind: String, CaseIterable, Identifiable {
        case all, roles, cards, messages, attachments

        var id: Self { self }

        var title: String {
            switch self {
            case .all: "全部类型"
            case .roles: "分支"
            case .cards: "卡片"
            case .messages: "消息"
            case .attachments: "附件"
            }
        }
    }

    /// 附件类型（Slack 搜索按文件类型筛的思路，和附件一览按
    /// 类型筛选同一条线）：同名附件里截图和日志文件混在一起
    /// 时，只想看图片或只想看文件；默认全部附件，和以前一样。
    /// 只筛附件区，分支、卡片、消息结果不受影响。
    enum AttachmentKind: String, CaseIterable, Identifiable {
        case all, images, files

        var id: Self { self }

        var title: String {
            switch self {
            case .all: "全部附件"
            case .images: "只看图片"
            case .files: "只看文件"
            }
        }
    }

    /// 按附件类型筛附件命中：图片按存下来的 isImage 算，不
    /// 重新读文件猜；全部时原样返回，顺序不变。纯函数，
    /// 方便测试。
    static func filtered(_ hits: [AttachmentHit], attachmentKind: AttachmentKind) -> [AttachmentHit] {
        switch attachmentKind {
        case .all: hits
        case .images: hits.filter { $0.attachment.isImage }
        case .files: hits.filter { !$0.attachment.isImage }
        }
    }

    /// 是否有筛选动过默认（Linear 清除筛选的思路，和待处理总览、
    /// 收藏一览一键清除同一条线）：全局搜索的筛选叠了十几处，
    /// 还有几处记进偏好下次打开接着上次口径，搜完一轮想回到
    /// 全看时一个一个点回去太绕；任一处不是默认就给“清除筛选”
    /// 入口，点一下全回默认、偏好跟着存盘。查询词有自己的清空
    /// 按钮，不算在这里，清除筛选也不动查询词。纯函数，方便测试。
    static func hasActiveFilter(sort: Sort = .branchOrder, kind: Kind = .all,
                                timeRange: TimeRange = .all,
                                options: Options = Options(),
                                currentProjectOnly: Bool = false,
                                speaker: MessageSpeaker = .all,
                                starredOnly: Bool = false,
                                attachmentsOnly: Bool = false,
                                model: String? = nil,
                                cardNotedOnly: Bool = false,
                                cardAttachmentsOnly: Bool = false,
                                cardUncheckedAcceptanceOnly: Bool = false,
                                cancelledOnly: Bool = false,
                                attachmentKind: AttachmentKind = .all) -> Bool {
        sort != .branchOrder || kind != .all || timeRange != .all
            || options != Options() || currentProjectOnly || speaker != .all
            || starredOnly || attachmentsOnly || model != nil
            || cardNotedOnly || cardAttachmentsOnly
            || cardUncheckedAcceptanceOnly || cancelledOnly
            || attachmentKind != .all
    }

    /// 按类型筛结果分区：选了某一类时其余分区为空，计数行与键盘导航
    /// 自动跟着走（面板里四区都走同一份计算属性）；全部时原样返回。
    static func sections(roles: [RoleHit], cards: [CardHit], messages: [Hit],
                         attachments: [AttachmentHit], kind: Kind)
        -> (roles: [RoleHit], cards: [CardHit], messages: [Hit], attachments: [AttachmentHit]) {
        switch kind {
        case .all: return (roles, cards, messages, attachments)
        case .roles: return (roles, [], [], [])
        case .cards: return ([], cards, [], [])
        case .messages: return ([], [], messages, [])
        case .attachments: return ([], [], [], attachments)
        }
    }

    /// 键盘导航（Raycast / Linear 命令面板的思路）：全局搜索面板以前只能
    /// 点鼠标，上下键要在全部结果之间移动、回车打开当前行。四类结果
    /// （分支、卡片、消息、附件）拼成一个扁平顺序，和面板里的分区顺序
    /// 一致；移动用 ConversationSearch 的 nextIndex / previousIndex，
    /// 越过头尾循环。纯函数，方便测试。
    enum NavigationItem: Identifiable, Sendable {
        case role(RoleHit)
        case card(CardHit)
        case message(Hit)
        case attachment(AttachmentHit)

        var id: String {
            switch self {
            case .role(let hit): return "role-\(hit.id.uuidString)"
            case .card(let hit): return "card-\(hit.id.uuidString)"
            case .message(let hit): return "message-\(hit.id.uuidString)"
            case .attachment(let hit): return "attachment-\(hit.id.uuidString)"
            }
        }
    }

    /// 四区结果按面板顺序拼成一列：分支、卡片、消息、附件。
    static func flattened(roles: [RoleHit], cards: [CardHit], messages: [Hit],
                          attachments: [AttachmentHit]) -> [NavigationItem] {
        roles.map(NavigationItem.role) + cards.map(NavigationItem.card)
            + messages.map(NavigationItem.message) + attachments.map(NavigationItem.attachment)
    }

    /// 结果排序（GitHub / Linear 的搜索排序思路）：默认按分支顺序，和对话里
    /// 的顺序一致；切到最新优先时，同句话在好几个分支出现过，先看到最近那条。
    enum Sort: String, CaseIterable, Identifiable {
        case branchOrder, newestFirst

        var id: Self { self }

        var title: String {
            switch self {
            case .branchOrder: "按分支顺序"
            case .newestFirst: "最新优先"
            }
        }
    }

    /// 最新优先：按时间倒序，同一时间的命中保持原来的分支顺序
    /// （Swift 的 sorted 是稳定排序）；按分支顺序时原样返回。
    static func sorted(_ hits: [Hit], by sort: Sort) -> [Hit] {
        sort == .newestFirst ? hits.sorted { $0.message.created > $1.message.created } : hits
    }

    static func sorted(_ hits: [CardHit], by sort: Sort) -> [CardHit] {
        sort == .newestFirst ? hits.sorted { $0.card.created > $1.card.created } : hits
    }

    static func sorted(_ hits: [AttachmentHit], by sort: Sort) -> [AttachmentHit] {
        sort == .newestFirst ? hits.sorted { $0.messageCreated > $1.messageCreated } : hits
    }

    /// 时间范围（Slack / GitHub 的搜索时间筛选思路）：对话攒了几个月后，
    /// 同句话在好几个月前都出现过，只想看最近的；筛掉范围外的命中，
    /// 不改匹配口径。分支结果没有时间，不参与筛选。纯函数，方便测试。
    enum TimeRange: String, CaseIterable, Identifiable {
        case all, today, last7Days, last30Days

        var id: Self { self }

        var title: String {
            switch self {
            case .all: "全部时间"
            case .today: "今天"
            case .last7Days: "最近 7 天"
            case .last30Days: "最近 30 天"
            }
        }

        /// 日期是否落在范围内：今天按自然日算（从今天 0 点起），
        /// 7 天 / 30 天按 24 小时回推；将来的时间也算在内，别让时钟
        /// 快几分钟的消息被筛掉。
        func contains(_ date: Date, now: Date = Date()) -> Bool {
            switch self {
            case .all: true
            case .today:
                Calendar.current.isDate(date, inSameDayAs: now)
            case .last7Days:
                date >= now.addingTimeInterval(-7 * 24 * 3600)
            case .last30Days:
                date >= now.addingTimeInterval(-30 * 24 * 3600)
            }
        }
    }

    /// 按时间范围筛消息命中：范围外的去掉，顺序不变。
    static func filtered(_ hits: [Hit], range: TimeRange, now: Date = Date()) -> [Hit] {
        hits.filter { range.contains($0.message.created, now: now) }
    }

    /// 按时间范围筛卡片命中：按卡片创建时间算，顺序不变。
    static func filtered(_ hits: [CardHit], range: TimeRange, now: Date = Date()) -> [CardHit] {
        hits.filter { range.contains($0.card.created, now: now) }
    }

    /// 按时间范围筛附件命中：按附件所在消息的时间算，顺序不变。
    static func filtered(_ hits: [AttachmentHit], range: TimeRange, now: Date = Date()) -> [AttachmentHit] {
        hits.filter { range.contains($0.messageCreated, now: now) }
    }

    /// 按发送者筛消息命中（Slack 搜索按发送者筛的思路，和收藏一览、
    /// 附件一览按发送者筛同一条线）：同句话自己发过、AI 也回过时，
    /// 只想看其中一边的；口径和对话按发言人筛选一致——交接消息
    /// 单算一类，不混进 AI 回复。只筛消息区，分支、卡片、附件
    /// 结果不受影响。纯函数，方便测试。
    static func filtered(_ hits: [Hit], speaker: MessageSpeaker) -> [Hit] {
        switch speaker {
        case .all: hits
        case .user: hits.filter { $0.message.isUser && $0.message.handoffCardIDs == nil }
        case .assistant: hits.filter { !$0.message.isUser && $0.message.handoffCardIDs == nil }
        case .handoff: hits.filter { $0.message.handoffCardIDs != nil }
        }
    }

    /// 只看收藏的消息命中（Slack 搜索只看已保存的思路，和对话头
    /// “只看收藏”、收藏一览同一条线）：收藏攒的是要点，搜一个词
    /// 时同句话在没收藏的消息里也出现过，只想看当时标过的那几条；
    /// 关着时原样返回。只筛消息区，分支、卡片、附件结果不受
    /// 影响，和按发送者筛同一口径。纯函数，方便测试。
    static func filtered(_ hits: [Hit], starredOnly: Bool) -> [Hit] {
        starredOnly ? hits.filter { $0.message.starred } : hits
    }

    /// 只看有附件的消息命中（Slack 搜索按内容类型筛的思路，和
    /// 只看收藏同一条线）：记得某句话是跟着截图或文件一起发的，
    /// 搜词时同句话在没带附件的消息里也出现过，只想看带了
    /// 附件的那几条，点过去就能看原图原文件；关着时原样返回。
    /// 只筛消息区，分支、卡片、附件结果不受影响，和按发送者
    /// 筛同一口径。纯函数，方便测试。
    static func filtered(_ hits: [Hit], attachmentsOnly: Bool) -> [Hit] {
        attachmentsOnly ? hits.filter { !($0.message.attachments?.isEmpty ?? true) } : hits
    }

    /// 只看已中止的消息命中（ChatGPT / Linear 按状态回看的
    /// 思路，和对话内搜索只看已中止同一条线）：一轮跑到一半
    /// 被停掉、回复只流出一半，搜词时同句话在跑完的回复里
    /// 也出现过，只想看当时中止的那几条接着问；关着时原样
    /// 返回。只筛消息区，分支、卡片、附件结果不受影响，和
    /// 只看有附件同一口径。纯函数，方便测试。
    static func filtered(_ hits: [Hit], cancelledOnly: Bool) -> [Hit] {
        cancelledOnly ? hits.filter { $0.message.cancelled } : hits
    }

    /// 按回答模型筛消息命中（ChatGPT / Claude 按模型回看的思路，
    /// 和收藏一览按模型筛同一条线）：分支中途换过模型，同句话
    /// 好几个模型都答过时，只想看某个模型给的方案；用户消息和
    /// 没记模型的老回复不算任何模型，筛了模型就不出现。nil
    /// 不过滤，和以前一样。只筛消息区，分支、卡片、附件结果
    /// 不受影响，和按发送者筛同一口径。纯函数，方便测试。
    static func filtered(_ hits: [Hit], model: String?) -> [Hit] {
        guard let model = model?.trimmed, !model.isEmpty else { return hits }
        return hits.filter { $0.message.model?.trimmed == model }
    }

    /// 只看有备注的卡片命中（Linear 只看带评论议题的思路，和
    /// 交接面板只看有备注同一条线）：备注里写着为什么先不确认、
    /// 要等谁，搜一个词时同句话在没备注的卡上也出现过，只想
    /// 看当时留过话的那几张；备注只有空白的不算，关着时原样
    /// 返回。只筛卡片区，分支、消息、附件结果不受影响，和按
    /// 发送者筛同一口径。纯函数，方便测试。
    static func filtered(_ hits: [CardHit], notedOnly: Bool) -> [CardHit] {
        notedOnly ? hits.filter { !$0.card.note.trimmed.isEmpty } : hits
    }

    /// 只看有附件的卡片命中（Slack 搜索按内容类型筛的思路，和
    /// 交接面板只看有附件的卡、消息只看有附件同一条线）：卡是跟着截图
    /// 或文件一起派的时，搜词时同句话在没带附件的卡上也出现
    /// 过，只想看带了附件的那几张，点开就能看原图原文件；
    /// 附件为空数组不算带了，关着时原样返回。只筛卡片区，
    /// 分支、消息、附件结果不受影响，和只看有备注同一口径。
    /// 纯函数，方便测试。
    static func filtered(_ hits: [CardHit], attachmentsOnly: Bool) -> [CardHit] {
        attachmentsOnly ? hits.filter { !($0.card.attachments?.isEmpty ?? true) } : hits
    }

    /// 只看验收未完成的卡片命中（Linear / GitHub 任务清单只看
    /// 未完成项的思路，和交接面板、待处理总览只看验收未完成
    /// 同一条线）：搜一个词时同句话在验收全勾完的卡上也出现
    /// 过，只想看验收还没勾完的那几张对着验收审；没写验收的
    /// 不算、全勾完的不算，关着时原样返回。只筛卡片区，分支、
    /// 消息、附件结果不受影响，和只看有备注同一口径。纯函数，
    /// 方便测试。
    static func filtered(_ hits: [CardHit],
                         uncheckedAcceptanceOnly: Bool) -> [CardHit] {
        uncheckedAcceptanceOnly
            ? hits.filter {
                AcceptanceChecklist.hasUnchecked(
                    acceptance: $0.card.acceptance,
                    checked: Set($0.card.checkedAcceptance))
            }
            : hits
    }

    /// 命中词分段（GitHub / Linear 的搜索结果思路）：摘要里光写命中处前后
    /// 的上下文还不够，命中词本身加粗才一眼看到为什么这条被搜出来；
    /// Markdown 渲染里做命中高亮成本高、容易把渲染弄乱，摘要是纯文本，
    /// 在这里分段加粗是安全的。返回 (文本, 是否命中) 的段，空查询或
    /// 没有命中时整段都是未命中。分段按搜索选项算：区分大小写时只加粗
    /// 同大小写的，全词时只加粗独立成词的，和匹配口径一致。
    static func highlightedSegments(_ text: String, query: String,
                                    options: Options = Options()) -> [(text: String, matched: Bool)] {
        let needle = query.trimmed
        guard !needle.isEmpty, !text.isEmpty else { return [(text, false)] }
        let hay = options.caseSensitive ? text : text.lowercased()
        let target = options.caseSensitive ? needle : needle.lowercased()
        var segments: [(text: String, matched: Bool)] = []
        var cursor = text.startIndex
        var searchFrom = hay.startIndex
        while let found = hay[searchFrom...].range(of: target) {
            if options.wholeWord {
                let beforeOK = found.lowerBound == hay.startIndex
                    || !isWordCharacter(hay[hay.index(before: found.lowerBound)])
                let afterOK = found.upperBound == hay.endIndex
                    || !isWordCharacter(hay[found.upperBound])
                guard beforeOK && afterOK else {
                    searchFrom = hay.index(after: found.lowerBound)
                    continue
                }
            }
            if found.lowerBound > cursor {
                segments.append((String(text[cursor..<found.lowerBound]), false))
            }
            segments.append((String(text[found]), true))
            cursor = found.upperBound
            searchFrom = found.upperBound
        }
        if cursor < text.endIndex {
            segments.append((String(text[cursor...]), false))
        }
        return segments.isEmpty ? [(text, false)] : segments
    }

    /// 可搜的正文：用户消息存的是带 “[DevRelay 角色]” 前缀的完整口令，
//  搜的时候只搜 “[本轮请求]” 后面的真正请求，别让前缀里的角色名误命中。
    static func searchableText(_ message: RelayMessage) -> String {
        if message.isUser, message.text.hasPrefix("[DevRelay 角色]"),
           let request = message.text.range(of: "\n[本轮请求]\n") {
            return String(message.text[request.upperBound...])
        }
        return message.text
    }

    /// 摘要：命中处前后各留一点上下文，太长截断，首尾补省略号；
//  换行压成空格，一行放得下。摘要窗口按搜索选项找命中处：区分大小写
//  时只围着同大小写的命中截，全词时只围着独立成词的命中截。
    static func snippet(for message: RelayMessage, query: String, radius: Int = 40,
                        options: Options = Options()) -> String {
        let body = searchableText(message)
        guard let range = firstMatchRange(in: body, query: query, options: options) else { return body.capped(120) }
        let start = body.index(range.lowerBound, offsetBy: -radius, limitedBy: body.startIndex) ?? body.startIndex
        let end = body.index(range.upperBound, offsetBy: radius, limitedBy: body.endIndex) ?? body.endIndex
        var snippet = String(body[start..<end])
        if start > body.startIndex { snippet = "…" + snippet }
        if end < body.endIndex { snippet += "…" }
        return snippet.replacingOccurrences(of: "\n", with: " ")
    }

    /// 把搜索结果导出成 Markdown（和待处理总览、收藏一览导出同一条
    /// 线）：搜到一堆相关消息、卡片，想整份贴进复盘或发给别人时，
    /// 以前只能一条一条点开抄。导的就是面板现在列出来的这几条
    /// （类型、发送者、时间等筛选都算数），按面板的分区顺序写：
    /// 分支、交接卡、消息、附件，空的分区不写；消息写命中处摘要，
    /// 不把整段长回复塞进文件。纯函数，方便测试。
    static func markdown(query: String, roles: [RoleHit], cards: [CardHit],
                         messages: [Hit], attachments: [AttachmentHit]) -> String {
        var lines = ["# 全局搜索「\(query.trimmed)」", "",
                     "共 \(messages.count) 条消息 · \(cards.count) 张卡 · "
                        + "\(attachments.count) 个附件 · \(roles.count) 个分支。"]
        if !roles.isEmpty {
            lines.append("")
            lines.append("## 分支 · \(roles.count) 个")
            for hit in roles {
                lines.append("")
                lines.append("- **\(hit.roleName)**（\(hit.projectName)）· \(hit.model)")
                if !hit.note.trimmed.isEmpty {
                    lines.append("  \(hit.note.trimmed)")
                }
            }
        }
        if !cards.isEmpty {
            lines.append("")
            lines.append("## 交接卡 · \(cards.count) 张")
            for hit in cards {
                lines.append("")
                lines.append("- **\(hit.card.title)**（\(hit.projectName)）· "
                             + "\(hit.sourceName) → \(hit.targetName) · \(hit.card.status.title)")
                if !hit.card.brief.trimmed.isEmpty {
                    lines.append("  \(hit.card.brief.trimmed)")
                }
            }
        }
        if !messages.isEmpty {
            lines.append("")
            lines.append("## 消息 · \(messages.count) 条")
            for hit in messages {
                var heading = hit.message.isUser ? "我的消息" : "AI 回复"
                if let model = ConversationExport.modelLabel(for: hit.message) {
                    heading += " · 模型：\(model)"
                }
                lines.append("")
                lines.append("- **\(heading)**（\(hit.projectName) · \(hit.roleName)）· "
                             + RelayTime.agoString(from: hit.message.created))
                lines.append("  \(snippet(for: hit.message, query: query))")
            }
        }
        if !attachments.isEmpty {
            lines.append("")
            lines.append("## 附件 · \(attachments.count) 个")
            for hit in attachments {
                var line = "- **\(hit.attachment.name)**（\(hit.projectName) · \(hit.roleName)）"
                if let size = hit.attachment.size {
                    line += "· \(AttachmentSize.string(bytes: size))"
                }
                lines.append("")
                lines.append(line)
                if !hit.snippet.isEmpty {
                    lines.append("  \(hit.snippet)")
                }
            }
        }
        return lines.joined(separator: "\n") + "\n"
    }
}
