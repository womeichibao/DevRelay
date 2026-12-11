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
    static func groups(projects: [RelayProject]) -> [Group] {
        projects.compactMap { project in
            let cards = project.cards.filter { $0.status == .pending }.sorted { $0.created < $1.created }
            return cards.isEmpty ? nil : Group(project: project, cards: cards)
        }
    }

    /// 全部项目待确认卡总数：侧边栏总览按钮旁的角标和 Dock 徽标都用它。
    static func totalPending(in projects: [RelayProject]) -> Int {
        projects.reduce(0) { $0 + $1.cards.count { $0.status == .pending } }
    }
}
