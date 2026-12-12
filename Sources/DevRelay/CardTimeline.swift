import Foundation

/// 卡片时间线（Linear / GitHub 的时间线思路）：创建是一定有的节点，
// 最近一次状态变化是第二个节点；待确认的卡没有第二个节点。
// 状态变化时间由 RelayStore 在每次改状态时打上；旧数据没有该时间时
// 只显示创建节点，不编造。纯函数，方便测试。
struct CardTimelineEvent: Equatable, Sendable {
    let title: String
    let date: Date
}

enum CardTimeline {
    static func events(for card: RelayCard) -> [CardTimelineEvent] {
        var events = [CardTimelineEvent(title: "创建", date: card.created)]
        if card.status != .pending, let updated = card.updated {
            events.append(CardTimelineEvent(title: card.status.title, date: updated))
        }
        return events
    }

    /// 时间线整份文案：一行一个节点，完整时刻和等待时长一起带走，
    /// 贴进汇报不用对着相对时间逐项敲；旧数据没有状态变化时间时
    /// 只有创建一行，不编造。
    static func text(for card: RelayCard, now: Date = Date()) -> String {
        let lines = events(for: card).map { "\($0.title) · \(RelayTime.fullString(from: $0.date))" }
        return (lines + [waitedLabel(for: card, now: now)]).joined(separator: "\n")
    }

    /// 从创建到最近一次状态变化的等待时长；待确认的卡算到现在。
    static func waitedSeconds(for card: RelayCard, now: Date = Date()) -> TimeInterval {
        max(0, (card.status == .pending ? now : (card.updated ?? card.created)).timeIntervalSince(card.created))
    }

    /// 等待时长文案：待确认的卡是“已等待 X”，已变化的是“创建到〈状态〉共 X”。
    static func waitedLabel(for card: RelayCard, now: Date = Date()) -> String {
        let seconds = Int(waitedSeconds(for: card, now: now))
        let span: String
        if seconds < 60 { span = "不到 1 分钟" }
        else if seconds < 3600 { span = "\(seconds / 60) 分钟" }
        else if seconds < 86400 { span = "\(seconds / 3600) 小时" }
        else { span = "\(seconds / 86400) 天" }
        if card.status == .pending { return "已等待 \(span)" }
        return "创建到\(card.status.title)共 \(span)"
    }
}
