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

    /// 各项目的待确认卡：只算待确认的，执行中、待核对、失败的卡还在原项目
    /// 的交接列表里跟进；项目按列表顺序，卡按最老优先；没有待确认的项目不成组。
    /// 只看超期时（Linear 收件箱只看逾期任务的思路）再筛掉放不到一天的卡，
    /// 和交接面板的“只看超期”药丸同一条线；默认不过滤，和以前一样。
    /// 关键字（Linear 收件箱搜索的思路）按标题、口令、验收、备注和
    /// 来源/接收分支名筛，项目名对上时整个项目的待确认卡都留；
    /// 空关键字不过滤，和以前一样。
    static func groups(projects: [RelayProject], overdueOnly: Bool = false,
                       query: String = "", now: Date = Date()) -> [Group] {
        let query = query.trimmed
        return projects.compactMap { project in
            let cards = project.cards.filter { $0.status == .pending }
                .filter { !overdueOnly || CardOverdue.isOverdue($0, now: now) }
                .filter { query.isEmpty || matches($0, in: project, query: query) }
                .sorted { $0.created < $1.created }
            return cards.isEmpty ? nil : Group(project: project, cards: cards)
        }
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
    /// 找那一段。段按项目里分支的顺序排，段内卡按最老优先；接收分支
    /// 已不在项目里时段名写“接收分支”，卡不丢。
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
        for card in group.cards.sorted(by: { $0.created < $1.created }) {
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
}

/// 待处理总览“只看超期”偏好（Linear 收件箱视图状态的思路）：第四十二轮
/// 加了开关、第四十四轮交接面板筛选也记住了，唯独总览这个开关每次打开
/// 都回全看；天天先审超期卡的人每回都要重新点。记进 UserDefaults，
/// 和全局搜索、交接面板偏好同一条线；没存过或存的值读不懂时回全看。
enum PendingOverviewPreference {
    static let defaultsKey = "DevRelay.pendingOverviewOverdueOnly"

    static func decode(_ raw: String?) -> Bool { raw == "overdueOnly" }

    static func load() -> Bool {
        decode(UserDefaults.standard.string(forKey: defaultsKey))
    }

    static func save(_ overdueOnly: Bool) {
        UserDefaults.standard.set(overdueOnly ? "overdueOnly" : "all", forKey: defaultsKey)
    }
}
