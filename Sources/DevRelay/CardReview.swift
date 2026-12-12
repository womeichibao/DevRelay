import Foundation

/// 逐张审卡（Linear 收件箱 / Gmail 逐封处理的思路）：待确认卡一多，审完一张
/// 关掉、再点下一张很打断，详情页里直接跳到下一张待确认，确认完也自动进下一张，
/// 一口气把待处理清完。纯函数，方便测试。
enum CardReview {
    /// 待确认列表里当前卡的下一张：按列表顺序（最老优先）往后找；
    /// 当前是最后一张时没有下一张；当前不在列表里时从第一张开始。
    static func nextPending(after cardID: UUID, in cards: [RelayCard]) -> UUID? {
        guard !cards.isEmpty else { return nil }
        guard let index = cards.firstIndex(where: { $0.id == cardID }) else { return cards.first?.id }
        let next = index + 1
        return next < cards.count ? cards[next].id : nil
    }

    /// 待确认列表里当前卡的上一张：逐张审卡时想回看刚审过的那张，
    /// 不用关掉详情再去列表里找；当前是第一张、或不在列表里
    /// （从记录里打开的卡）时没有上一张。
    static func previousPending(before cardID: UUID, in cards: [RelayCard]) -> UUID? {
        guard let index = cards.firstIndex(where: { $0.id == cardID }), index > 0 else { return nil }
        return cards[index - 1].id
    }
}
