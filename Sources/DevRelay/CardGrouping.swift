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
}
