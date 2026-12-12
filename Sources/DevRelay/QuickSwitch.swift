import Foundation

/// ⌘K 快速切换（ChatGPT / Linear / Raycast 的命令面板思路）：输入几个字，
/// 在全部项目的对话分支里找，不用在侧边栏一个一个翻。纯函数做过滤，
/// 跳转本身由界面层调 store.selectProject / selectRole。
struct QuickSwitchItem: Identifiable, Sendable {
    let id: UUID
    let name: String
    let project: String
    let projectID: UUID
    let model: String
    let pending: Int
    let archived: Bool
    /// 正在执行一轮：跳过去之前就知道这个分支正在跑，不用切过去才发现。
    let running: Bool
    /// 分支备注：一句话说明这个分支负责什么，名字相似的分支靠备注分清。
    let note: String
    /// 项目备注：一句话说明这个项目是干嘛的，只记得项目是干嘛的、
    /// 忘了叫什么时，敲备注里的词也能跳过去；行里不显示，只参与匹配。
    let projectNote: String
    /// 未读消息数：跳过去之前就知道这个分支有新消息没看，不用切过去才发现。
    let unread: Int
    /// 未发送的草稿：切走的分支里还留着半句话，跳过去之前就知道，
    /// 和侧边栏分支行的草稿标记同一条线。
    let draft: Bool
    /// 最后一条消息的时间：同名分支好几个时，靠最近动过没有分清
    /// 哪个是活的，和侧边栏分支行空闲时显示的最后消息时间同一条线；
    /// 没消息的分支为 nil，不显示，不编造。
    let lastMessageAt: Date?
    /// 置顶的分支：侧边栏里排在前面带小图钉，天天用的几支；
    /// 只看置顶时靠它筛，行里不另外标，侧边栏已经标过了。
    let pinned: Bool

    /// 显式写出 memberwise 初始化：只加 `running: Bool = false` 一个带
    /// 默认值的字段，CI 上合成的 memberwise 初始化却不认 `running:` 这个
    /// 参数（报 extra argument 'running' in call），改成显式初始化后
    /// 旧的构造点不用改（running 默认 false）。note 同款，默认空串。
    init(id: UUID, name: String, project: String, projectID: UUID, model: String,
         pending: Int, archived: Bool, running: Bool = false, note: String = "",
         projectNote: String = "",
         unread: Int = 0, draft: Bool = false, lastMessageAt: Date? = nil,
         pinned: Bool = false) {
        self.id = id
        self.name = name
        self.project = project
        self.projectID = projectID
        self.model = model
        self.pending = pending
        self.archived = archived
        self.running = running
        self.note = note
        self.projectNote = projectNote
        self.unread = unread
        self.draft = draft
        self.lastMessageAt = lastMessageAt
        self.pinned = pinned
    }
}

enum QuickSwitch {
    /// 是否有只看开关开着（Linear 清除筛选的思路，和待处理总览、
    /// 全局搜索一键清除同一条线）：六个只看开关可以叠加，清完
    /// 一轮想回到全部时一个一个点回去太绕；任一开着就给“清除
    /// 筛选”入口，点一下全关。查询词有自己的清空按钮，不算在
    /// 这里，清除筛选也不动查询词。纯函数，方便测试。
    static func hasActiveOnlyFilter(unreadOnly: Bool = false,
                                    pendingOnly: Bool = false,
                                    runningOnly: Bool = false,
                                    draftOnly: Bool = false,
                                    pinnedOnly: Bool = false,
                                    archivedOnly: Bool = false) -> Bool {
        unreadOnly || pendingOnly || runningOnly
            || draftOnly || pinnedOnly || archivedOnly
    }

    /// 按名字、项目名、模型名、分支备注或项目备注过滤（忽略大小写）；
    /// 空查询返回全部。只看未读开着时（Slack 未读汇总的思路）再
    /// 筛掉没未读的分支：好几个分支都有新消息时，⌘K 里只列有
    /// 未读的，一个一个清过去，不用在全部支里找角标；和查询
    /// 叠加，关着时和以前一样。只看待确认同理（Linear 收件箱
    /// 只看待办的思路）：好几个分支都有卡等着审时只列有待确认
    /// 的，逐支清过去；两个开关可以叠加（既有未读又有待确认），
    /// 都关着时和以前一样。只看执行中同理（Linear / Slack 只看
    /// 进行中的思路）：好几个项目同时在跑时只列正在执行的，
    /// 跳过去看进度或停掉，不用在全部支里找“执行中”标记；三个
    /// 开关可以叠加，都关着时和以前一样。只看草稿同理（Slack 草稿
    /// 汇总的思路）：好几个分支都留着没发完的半句话时只列有草稿
    /// 的，逐支回去写完发掉，不用在全部支里找“草稿”标记；四个
    /// 开关可以叠加，都关着时和以前一样。只看置顶同理（Slack
    /// 星标频道 / Linear 收藏的思路）：项目和分支攒多了，只想在
    /// 天天用的几支之间跳时只列置顶的，不用敲字也不用在全部
    /// 支里翻；五个开关可以叠加，都关着时和以前一样。只看
    /// 已归档同理（Slack 已归档频道 / Linear 已归档议题的
    /// 思路）：归档的分支平时沉底，想找回旧需求那支翻记录
    /// 时只列已归档的，不用在全部支里找“已归档”标记；六个
    /// 开关可以叠加，都关着时和以前一样。
    /// 顺序按项目分组：多个项目时先按项目排，段内未归档的在前、归档的
    /// 沉底，同组内按名字排；面板按这个顺序分段显示，键盘上下键走的
    /// 也是这个顺序，和屏幕上看到的一致。项目顺序取输入里第一次出现
    /// 的顺序，面板按 store.data.projects 的顺序拼，输入就是这个顺序。
    static func filter(_ items: [QuickSwitchItem], query: String,
                       unreadOnly: Bool = false,
                       pendingOnly: Bool = false,
                       runningOnly: Bool = false,
                       draftOnly: Bool = false,
                       pinnedOnly: Bool = false,
                       archivedOnly: Bool = false) -> [QuickSwitchItem] {
        let needle = query.trimmed.lowercased()
        var scoped = unreadOnly ? items.filter { $0.unread > 0 } : items
        if pendingOnly { scoped = scoped.filter { $0.pending > 0 } }
        if runningOnly { scoped = scoped.filter { $0.running } }
        if draftOnly { scoped = scoped.filter { $0.draft } }
        if pinnedOnly { scoped = scoped.filter { $0.pinned } }
        if archivedOnly { scoped = scoped.filter { $0.archived } }
        let filtered: [QuickSwitchItem]
        if needle.isEmpty {
            filtered = scoped
        } else {
            filtered = scoped.filter {
                // 备注也参与匹配（和侧边栏分支搜索、全局搜索搜分支同一条
                // 口径）：备注写着这个分支负责什么，只记得负责什么、忘了
                // 分支叫什么时，敲备注里的词也能跳过去。项目备注同理：
                // 只记得项目是干嘛的、忘了叫什么时，敲项目备注里的词
                // 把那个项目的分支都列出来挑。
                "\($0.name) \($0.project) \($0.model) \($0.note) \($0.projectNote)"
                    .lowercased().contains(needle)
            }
        }
        var projectOrder: [UUID: Int] = [:]
        for (offset, item) in items.enumerated() where projectOrder[item.projectID] == nil {
            projectOrder[item.projectID] = offset
        }
        return filtered.sorted {
            let leftProject = projectOrder[$0.projectID] ?? Int.max
            let rightProject = projectOrder[$1.projectID] ?? Int.max
            if leftProject != rightProject { return leftProject < rightProject }
            if $0.archived != $1.archived { return !$0.archived }
            return $0.name.localizedStandardCompare($1.name) == .orderedAscending
        }
    }

    /// 按项目分段：面板里每个项目一段，段名写项目名；段按项目在输入里
    /// 第一次出现的顺序排，段内保持 filter 的顺序。同名项目靠 projectID
    /// 分段，不会并成一段。
    static func grouped(_ items: [QuickSwitchItem]) -> [(projectID: UUID, project: String, items: [QuickSwitchItem])] {
        var order: [UUID] = []
        var byProject: [UUID: [QuickSwitchItem]] = [:]
        for item in items {
            if byProject[item.projectID] == nil { order.append(item.projectID) }
            byProject[item.projectID, default: []].append(item)
        }
        return order.compactMap { id in
            guard let group = byProject[id], let first = group.first else { return nil }
            return (projectID: id, project: first.project, items: group)
        }
    }
}
