import Foundation

/// 跨项目待处理总览（Linear 收件箱 / Slack 未读汇总的思路）：待确认卡分散在
/// 各个项目里，不切项目就看不到哪张卡在等审核；总览把所有项目的待确认卡
/// 按项目分段列出来，点一下直接跳到那张卡。纯函数，方便测试。
enum PendingOverview {
    struct Group: Identifiable {
        let project: RelayProject
        let cards: [RelayCard]
        var id: UUID { project.id }
    }

    /// 总览排序（Linear 收件箱排序的思路）：默认最老优先，先审等
    /// 最久的；刚派完一轮想先看新回传时切最新优先，不用翻到
    /// 列表最下面。段内顺序跟着走，键盘导航和导出同一口径。
    enum Sort: String, CaseIterable, Sendable {
        case oldestFirst, newestFirst

        var title: String {
            switch self {
            case .oldestFirst: "最老优先"
            case .newestFirst: "最新优先"
            }
        }
    }

    /// 各项目的待确认卡：只算待确认的，执行中、待核对、失败的卡还在原项目
    /// 的交接列表里跟进；项目按列表顺序，卡按最老优先；没有待确认的项目不成组。
    /// 只看超期时（Linear 收件箱只看逾期任务的思路）再筛掉放不到一天的卡，
    /// 和交接面板的“只看超期”药丸同一条线；默认不过滤，和以前一样。
    /// 关键字（Linear 收件箱搜索的思路）按标题、口令、验收、备注和
    /// 来源/接收分支名筛，项目名对上时整个项目的待确认卡都留；
    /// 空关键字不过滤，和以前一样。类型（Linear 按议题类型过滤的
    /// 思路）和交接面板的类型菜单同一条线：总览里派单、回传、
    /// 子需求合并混在一起，只想先审回传时不用一张一张认；nil 不过滤。
    /// 项目（Linear 收件箱按项目过滤的思路）：项目一多，总览里
    /// 好几个项目的卡混在一起，只想先清一个项目的时按项目收窄；
    /// nil 看全部项目，和以前一样。排序默认最老优先，切最新优先
    /// 时段内卡倒过来，项目和接收分支段的顺序不变。
    /// 接收分支（Linear 收件箱按负责人过滤的思路）：总览按接收
    /// 分支分了段，但段多时还是要滚着找，只想先审发给某一支的
    /// 卡时按接收分支收窄；nil 看全部接收方，和项目、类型、
    /// 只看超期、关键字叠加。来源分支同理（Linear 按创建人过滤
    /// 的思路）：回传卡是开发、测试发回来的，只想先审某一支
    /// 发回来的卡时按来源收窄；nil 看全部来源，和接收分支
    /// 可以叠加（某一支发给另一支的）。时间范围（Slack / GitHub
    /// 搜索时间筛选的思路，和全局搜索、收藏一览、附件一览、
    /// 交接面板、会话选择器同一条线）：待确认卡攒了几个月，
    /// 只想先审这周新派的时按今天 / 最近 7 天 / 最近 30 天
    /// 收窄，按卡片创建时间算，口径和全局搜索一致；默认全部
    /// 时间，和以前一样。只看超期和今天叠加时结果为空（超期
    /// 是放超过一天），是叠加口径的预期结果，空态文案写明。
    /// 只看有备注（Linear 只看带评论议题的思路，和交接面板、
    /// 全局搜索卡片只看有备注同一条线）：备注里写着为什么
    /// 先不确认、要等谁，跨项目审卡前先把留过话的几张挑
    /// 出来看；备注只有空白的不算，默认关着，和以前一样。
    /// 只看验收未完成（Linear / GitHub 任务清单只看未完成项
    /// 的思路，和交接面板只看验收未完成同一条线）：验收还没
    /// 勾完的卡跨项目先挑出来对着验收审，没写验收的不算、
    /// 全勾完的不算；默认关着，和以前一样。
    /// 只看有附件（Slack 搜索按内容类型筛的思路，和交接面板、
    /// 全局搜索卡片只看有附件同一条线）：卡是跟着截图或文件
    /// 一起派的时，跨项目先挑带了附件的几张对着原图审；附件
    /// 为空数组不算带了，默认关着，和以前一样。
    static func groups(projects: [RelayProject], overdueOnly: Bool = false,
                       query: String = "", kind: CardKind? = nil,
                       projectID: UUID? = nil, sort: Sort = .oldestFirst,
                       targetID: UUID? = nil, sourceID: UUID? = nil,
                       range: GlobalSearch.TimeRange = .all,
                       notedOnly: Bool = false,
                       uncheckedAcceptanceOnly: Bool = false,
                       attachmentsOnly: Bool = false,
                       now: Date = Date()) -> [Group] {
        let query = query.trimmed
        let scoped = projects.filter { projectID == nil || $0.id == projectID }
        return scoped.compactMap { project in
            var cards: [RelayCard] = project.cards.filter { $0.status == .pending }
            cards = cards.filter { !overdueOnly || CardOverdue.isOverdue($0, now: now) }
            cards = cards.filter { kind == nil || $0.kind == kind }
            cards = cards.filter { targetID == nil || $0.target == targetID }
            cards = cards.filter { sourceID == nil || $0.source == sourceID }
            cards = cards.filter { range.contains($0.created, now: now) }
            cards = cards.filter { !notedOnly || !$0.note.trimmed.isEmpty }
            cards = cards.filter {
                !uncheckedAcceptanceOnly
                    || AcceptanceChecklist.hasUnchecked(acceptance: $0.acceptance,
                                                        checked: Set($0.checkedAcceptance))
            }
            cards = cards.filter {
                !attachmentsOnly || !($0.attachments?.isEmpty ?? true)
            }
            cards = cards.filter { query.isEmpty || matches($0, in: project, query: query) }
            cards.sort { sort == .oldestFirst ? $0.created < $1.created
                                               : $0.created > $1.created }
            return cards.isEmpty ? nil : Group(project: project, cards: cards)
        }
    }

    /// 是否有筛选动过默认（Linear 收件箱清除筛选的思路，和交接面板
    /// 一键清除同一条线）：总览的筛选叠了十来处，审完一轮想回到
    /// 全看时一个一个点回去太绕；任一处不是默认就给“清除筛选”
    /// 入口，点一下全回默认。关键字有自己的清空按钮，不算在这里，
    /// 清除筛选也不动关键字。纯函数，方便测试。
    static func hasActiveFilter(overdueOnly: Bool = false, kind: CardKind? = nil,
                                projectID: UUID? = nil, sort: Sort = .oldestFirst,
                                targetID: UUID? = nil, sourceID: UUID? = nil,
                                range: GlobalSearch.TimeRange = .all,
                                notedOnly: Bool = false,
                                uncheckedAcceptanceOnly: Bool = false,
                                attachmentsOnly: Bool = false) -> Bool {
        overdueOnly || kind != nil || projectID != nil || sort != .oldestFirst
            || targetID != nil || sourceID != nil || range != .all
            || notedOnly || uncheckedAcceptanceOnly || attachmentsOnly
    }

    private static func matches(_ card: RelayCard, in project: RelayProject, query: String) -> Bool {
        let fields = [project.name, card.title, card.brief, card.acceptance, card.note,
                      project.role(card.source)?.name ?? "",
                      project.role(card.target)?.name ?? ""]
        return fields.contains { $0.localizedCaseInsensitiveContains(query) }
    }

    /// 全部项目待确认卡总数：侧边栏总览按钮旁的角标和 Dock 徽标都用它。
    static func totalPending(in projects: [RelayProject]) -> Int {
        projects.reduce(0) { $0 + $1.cards.count { $0.status == .pending } }
    }

    /// 一个项目里的待确认卡按接收分支分段（Linear 收件箱按负责人分组的
    /// 思路）：同一项目里好几个分支都有卡等着审时，混在一起分不清哪张
    /// 是发给谁的；分段后每段写“发给开发 · 2 张”，审哪个分支的卡直接
    /// 找那一段。段按项目里分支的顺序排，段内保持 groups 给的顺序
    /// （最老优先或最新优先跟着总览排序走）；接收分支已不在项目里时
    /// 段名写“接收分支”，卡不丢。
    struct Section: Identifiable {
        let targetID: UUID
        let targetName: String
        let cards: [RelayCard]
        var id: UUID { targetID }
    }

    static func sections(for group: Group) -> [Section] {
        let roleOrder = group.project.roles.map(\.id)
        var ordered: [UUID] = []
        var byTarget: [UUID: [RelayCard]] = [:]
        for card in group.cards {
            if byTarget[card.target] == nil { ordered.append(card.target) }
            byTarget[card.target, default: []].append(card)
        }
        let sortedTargets = ordered.sorted { a, b in
            (roleOrder.firstIndex(of: a) ?? Int.max) < (roleOrder.firstIndex(of: b) ?? Int.max)
        }
        return sortedTargets.map { target in
            Section(targetID: target,
                    targetName: group.project.role(target)?.name ?? "接收分支",
                    cards: byTarget[target] ?? [])
        }
    }

    /// 键盘导航用的一行：卡本身加上它所在的项目，上下键移动、回车
    /// 打开时不用再回头找这张卡属于哪个项目。
    struct NavigationItem: Identifiable {
        let projectID: UUID
        let card: RelayCard
        var id: UUID { card.id }
    }

    /// 键盘导航用的扁平卡列（Linear 收件箱键盘流的思路）：按屏幕上
    /// 的顺序排——项目、接收分支段、段内按总览排序，和总览列出来
    /// 的一致，上下键走的顺序就是眼睛看到的顺序；段的顺序按分支
    /// 排，不是卡的创建时间交错排。
    static func flattened(groups: [Group]) -> [NavigationItem] {
        groups.flatMap { group in
            sections(for: group).flatMap { section in
                section.cards.map { NavigationItem(projectID: group.project.id, card: $0) }
            }
        }
    }

    /// 把总览现在列出来的待确认卡导出成 Markdown（Linear 收件箱导出 /
    /// GitHub 清单贴汇报的思路）：审卡前想把全部待确认的清单发给别人
    /// 或贴进周报，以前只能一张一张点开抄。按总览的分组写：项目一段、
    /// 接收分支一小节，卡带路由、放了多久（超期标出来）、口令、验收
    /// 清单（带勾选状态）和备注；筛了只看超期或关键字时导的就是筛
    /// 出来的这几张，和屏幕上看到的一致，排序也跟着总览走，标题行
    /// 写清按哪种排。纯函数，方便测试。
    static func markdown(groups: [Group], sort: Sort = .oldestFirst,
                         now: Date = Date()) -> String {
        let total = groups.reduce(0) { $0 + $1.cards.count }
        let overdue = groups.reduce(0) {
            $0 + $1.cards.count { CardOverdue.isOverdue($0, now: now) }
        }
        var lines = ["# 待处理总览", "",
                     overdue > 0
                        ? "共 \(total) 张待确认交接，其中 \(overdue) 张已超期，按\(sort.title)排。"
                        : "共 \(total) 张待确认交接，按\(sort.title)排。"]
        for group in groups {
            lines.append("")
            lines.append("## \(group.project.name) · \(group.cards.count) 张")
            for section in sections(for: group) {
                lines.append("")
                lines.append("### 发给\(section.targetName) · \(section.cards.count) 张")
                for card in section.cards {
                    lines.append("")
                    lines.append("#### \(card.title)")
                    lines.append("")
                    lines.append("- 路由：\(group.project.role(card.source)?.name ?? "来源分支") → \(section.targetName)")
                    lines.append("- 创建：\(RelayTime.agoString(from: card.created, now: now))"
                                 + (CardOverdue.isOverdue(card, now: now) ? "（已超期）" : ""))
                    if !card.note.trimmed.isEmpty {
                        lines.append("- 备注：\(card.note.trimmed)")
                    }
                    if !card.brief.trimmed.isEmpty {
                        lines.append("")
                        lines.append(card.brief.trimmed)
                    }
                    let items = AcceptanceChecklist.items(
                        from: card.acceptance, checked: Set(card.checkedAcceptance))
                    if !items.isEmpty {
                        lines.append("")
                        lines.append("验收条件：")
                        lines.append(AcceptanceChecklist.allText(items: items))
                    }
                }
            }
        }
        return lines.joined(separator: "\n") + "\n"
    }
}

/// 待处理总览“只看超期”与排序偏好（Linear 收件箱视图状态的思路）：
/// 第四十二轮加了开关、第四十四轮交接面板筛选也记住了，唯独总览这个
/// 开关每次打开都回全看；天天先审超期卡的人每回都要重新点。记进
/// UserDefaults，和全局搜索、交接面板偏好同一条线；没存过或存的值
/// 读不懂时回全看。排序跟着同一份存（第二段），旧版本存的一段值
/// 照读、排序回最老优先；改一项时另一项原样保留。
enum PendingOverviewPreference {
    static let defaultsKey = "DevRelay.pendingOverviewOverdueOnly"

    static func decode(_ raw: String?) -> Bool {
        raw?.split(separator: "|").first == "overdueOnly"
    }

    static func decodeSort(_ raw: String?) -> PendingOverview.Sort {
        let parts = raw?.split(separator: "|") ?? []
        guard parts.count > 1 else { return .oldestFirst }
        return PendingOverview.Sort(rawValue: String(parts[1])) ?? .oldestFirst
    }

    static func encode(overdueOnly: Bool, sort: PendingOverview.Sort) -> String {
        "\(overdueOnly ? "overdueOnly" : "all")|\(sort.rawValue)"
    }

    static func load() -> Bool {
        decode(UserDefaults.standard.string(forKey: defaultsKey))
    }

    static func save(_ overdueOnly: Bool) {
        let sort = decodeSort(UserDefaults.standard.string(forKey: defaultsKey))
        UserDefaults.standard.set(encode(overdueOnly: overdueOnly, sort: sort),
                                  forKey: defaultsKey)
    }

    static func loadSort() -> PendingOverview.Sort {
        decodeSort(UserDefaults.standard.string(forKey: defaultsKey))
    }

    static func save(sort: PendingOverview.Sort) {
        let overdueOnly = decode(UserDefaults.standard.string(forKey: defaultsKey))
        UserDefaults.standard.set(encode(overdueOnly: overdueOnly, sort: sort),
                                  forKey: defaultsKey)
    }
}
