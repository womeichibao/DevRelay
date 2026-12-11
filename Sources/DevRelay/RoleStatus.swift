import Foundation

/// 侧边栏分支状态（Slack 的在线状态 / Linear 的执行状态思路）：不用点进
/// 分支就知道它在干嘛——正在跑一轮，还是排了消息等着发，还是派出去的任务等回传。
/// 纯函数，方便测试。
enum RoleStatus: Equatable {
    case idle
    case running(startedAt: Date)
    case queued(count: Int)
    case awaitingReturn

    /// 算一个分支当前的状态：正在执行优先；没在跑、但排了消息等着发时是排队中；
    /// 没在跑、但有已送达还没回传的任务卡时是等待回传；其余是空闲。
    /// running 但没开始时间时按现在算，正常流程里 startTurn 一定会打时间，这里只是兜底。
    static func status(for role: RelayRole, running: Bool, startedAt: Date?,
                       cards: [RelayCard], queuedCount: Int = 0, now: Date = Date()) -> RoleStatus {
        if running { return .running(startedAt: startedAt ?? now) }
        if queuedCount > 0 { return .queued(count: queuedCount) }
        if cards.contains(where: { $0.source == role.id && $0.status == .sent }) { return .awaitingReturn }
        return .idle
    }

    /// 最后一条消息是多久前发的：空闲、又没有超期待确认卡时，分支行这个位置
    /// 本来是空的，写一句“最后消息 · 3 小时前”，哪个分支最近动过一眼看到；
    /// 没有消息时返回 nil，不显示。
    static func lastMessageAgo(for role: RelayRole, now: Date = Date()) -> String? {
        guard let last = role.messages.last else { return nil }
        return "最后消息 · \(RelayTime.agoString(from: last.created, now: now))"
    }

    /// 等回传等了多久：派出去的任务已送达、还没回传时，分支行只写“等待回传”
    /// 不知道等了多久；取最早一张已送达未回传卡的送达时间（updated，没有时用
    /// created），等得久了就知道该去催还是再等等；没有这样的卡时返回 nil。
    static func awaitingReturnSince(cards: [RelayCard], for roleID: UUID) -> Date? {
        cards.filter { $0.source == roleID && $0.status == .sent }
            .map { $0.updated ?? $0.created }.min()
    }
}
