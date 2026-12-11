import Foundation

/// 关联卡片（Linear 关联议题的思路）：一张回传卡总有个原任务卡，一张任务卡
/// 发出去也总有个回传卡，但详情页里看不到这条链，想核对得回列表里翻。
/// 纯函数，方便测试。
enum CardLinks {
    /// 原任务卡：回传卡的 original 指着它；回传卡：kind 是 .result 且
    /// original 指着这张卡。没有关联时对应项为 nil。
    static func related(for card: RelayCard, in cards: [RelayCard]) -> (original: RelayCard?, result: RelayCard?) {
        let original = card.original.flatMap { id in cards.first { $0.id == id } }
        let result = cards.first { $0.kind == .result && $0.original == card.id }
        return (original, result)
    }
}
