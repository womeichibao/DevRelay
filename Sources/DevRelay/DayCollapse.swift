import Foundation

/// 对话按天折叠（Notion / GitHub 的折叠分区思路）：长对话按天切开后，旧的
/// 几天点一下分隔线就能折起来，只留日期和条数，翻历史不用一路滚过几十条
/// 消息；折叠状态只记内存，切分支就清掉。纯函数，方便测试。
enum DayCollapse {
    /// 折叠 / 展开某一天：今天不能折叠，正在进行的对话不能藏起来；
    /// 其他天点一下切换状态。
    static func toggle(_ collapsed: Set<Date>, day: Date, now: Date = Date()) -> Set<Date> {
        guard !Calendar.current.isDate(day, inSameDayAs: now) else { return collapsed }
        var next = collapsed
        if next.contains(day) { next.remove(day) } else { next.insert(day) }
        return next
    }

    /// 某条消息在哪一天：按消息创建时间取当天零点，和 MessageDays.groups
    /// 用的同一条取法，分组键对得上。
    static func day(of messageID: UUID, in messages: [RelayMessage]) -> Date? {
        messages.first { $0.id == messageID }.map { Calendar.current.startOfDay(for: $0.created) }
    }

    /// 跳转、搜索或未读分隔线指到某条消息时，把它那天展开：行折起来时
    /// scrollTo 滚不到地方；那天本来就展开着、或消息不在列表里时不动。
    static func expandDay(of messageID: UUID?, in messages: [RelayMessage], collapsed: Set<Date>) -> Set<Date> {
        guard let messageID, let day = day(of: messageID, in: messages) else { return collapsed }
        var next = collapsed
        next.remove(day)
        return next
    }
}
