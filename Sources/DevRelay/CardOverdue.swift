import Foundation

/// 待确认卡超期提醒（Linear / Todoist 的逾期提醒思路）：一张卡在待确认里
/// 放超过一天，八成是被漏掉了；在交接列表顶部提醒一次，不用每张卡点开看时间。
/// 纯函数，方便测试。
enum CardOverdue {
    /// 放多久算超期：一天，和卡片行上的警告色是同一条线。
    static let threshold: TimeInterval = 86400

    /// 超期的待确认卡：只算待确认状态，已发送、执行中、失败的不算。
    static func overdue(cards: [RelayCard], now: Date = Date()) -> [RelayCard] {
        cards.filter { $0.status == .pending && $0.created < now.addingTimeInterval(-threshold) }
    }

    /// 单张卡是否超期：待处理总览的行和交接面板的卡片行共用这一条线，
    /// 别两处各写一份阈值判断，改天数时只改一处。
    static func isOverdue(_ card: RelayCard, now: Date = Date()) -> Bool {
        card.status == .pending && card.created < now.addingTimeInterval(-threshold)
    }

    /// 提醒文案：有几张超期、最老的一张等了几天；没有超期时为 nil，不显示提醒。
    static func summary(for cards: [RelayCard], now: Date = Date()) -> String? {
        let list = overdue(cards: cards, now: now)
        guard let oldest = list.min(by: { $0.created < $1.created }) else { return nil }
        let days = max(1, Int(now.timeIntervalSince(oldest.created) / threshold))
        return "\(list.count) 张待确认卡已放超过 1 天，最老的一张已等 \(days) 天"
    }

    /// 某个分支名下最老一张超期待确认卡等了几天：侧边栏分支行上写一句，
    /// 不用点进交接列表就知道这支分支有卡被漏了；没有超期时为 nil。
    static func oldestDays(for roleID: UUID, in cards: [RelayCard], now: Date = Date()) -> Int? {
        let list = overdue(cards: cards.filter { $0.target == roleID }, now: now)
        guard let oldest = list.min(by: { $0.created < $1.created }) else { return nil }
        return max(1, Int(now.timeIntervalSince(oldest.created) / threshold))
    }
}
