import Foundation

/// 交接卡按接收分支分组（Linear 的分组视图思路）：待处理卡多的时候，
/// 按接收分支分段列出来，找某个分支的卡不用在整列里扫。
/// 分组顺序按卡片首次出现的接收分支排，组内保持原有顺序。纯函数，方便测试。
struct CardGroup: Identifiable {
    let target: UUID
    let cards: [RelayCard]
    var id: UUID { target }
}

enum CardGrouping {
    static func groups(cards: [RelayCard]) -> [CardGroup] {
        var order: [UUID] = []
        var byTarget: [UUID: [RelayCard]] = [:]
        for card in cards {
            if byTarget[card.target] == nil { order.append(card.target) }
            byTarget[card.target, default: []].append(card)
        }
        return order.compactMap { target in
            guard let cards = byTarget[target] else { return nil }
            return CardGroup(target: target, cards: cards)
        }
    }

    /// 按状态分组的组头：组按固定状态顺序排（待确认、执行中、待核对、失败、
    /// 已送达、已回传、已撤销），待确认永远在最上面；只有出现过的状态才成组。
    struct StatusGroup: Identifiable {
        let status: CardStatus
        let cards: [RelayCard]
        var id: CardStatus { status }
    }

    static func groupsByStatus(cards: [RelayCard]) -> [StatusGroup] {
        let order: [CardStatus] = [.pending, .sending, .uncertain, .failed, .sent, .returned, .cancelled]
        var byStatus: [CardStatus: [RelayCard]] = [:]
        for card in cards { byStatus[card.status, default: []].append(card) }
        return order.compactMap { status in
            guard let cards = byStatus[status] else { return nil }
            return StatusGroup(status: status, cards: cards)
        }
    }

    /// 交接列表按创建时间排序（Linear 的排序菜单思路）：待处理默认最老优先、
    /// 先来先办；卡多了想先看最新来的，也可以切到最新优先。纯函数，方便测试。
    static func sorted(cards: [RelayCard], order: CardSortOrder) -> [RelayCard] {
        switch order {
        case .oldestFirst: cards.sorted { $0.created < $1.created }
        case .newestFirst: cards.sorted { $0.created > $1.created }
        }
    }
}

/// 交接列表的分组方式（Linear 的分组视图思路）：不分组、按接收分支、按状态。
/// 按状态分时待确认永远在最上面，扫一眼就知道哪类卡最多、最急。
enum CardGroupingMode: String, CaseIterable, Identifiable {
    case none, target, status

    var id: Self { self }
    var title: String {
        switch self {
        case .none: "不分组"
        case .target: "按接收分支"
        case .status: "按状态"
        }
    }
}

/// 交接列表的排序方式（Linear 的排序菜单思路）：待处理默认最老优先、先来先办；
/// 想先看最新来的卡时切到最新优先。
enum CardSortOrder: String, CaseIterable, Identifiable {
    case oldestFirst, newestFirst

    var id: Self { self }
    var title: String {
        switch self {
        case .oldestFirst: "最老优先"
        case .newestFirst: "最新优先"
        }
    }
}
