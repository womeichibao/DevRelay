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

    /// 一键折起全部旧日子：长对话跨了好几天时，逐条点分隔线太费事，
    /// 一次把今天以外的天全折起来，只留日期和条数；今天不能折，
    /// 和 toggle 同一条规则。
    static func collapseAll(_ days: [Date], now: Date = Date()) -> Set<Date> {
        Set(days.filter { !Calendar.current.isDate($0, inSameDayAs: now) })
    }

    /// 这批消息里有没有今天以前的日子：没有时一键折起没有
    /// 意义，菜单项跟着禁用，和对话头按钮同一口径。
    static func hasOldDay(in messages: [RelayMessage], now: Date = Date()) -> Bool {
        messages.contains { !Calendar.current.isDate($0.created, inSameDayAs: now) }
    }

    /// 折叠状态重启后还在（Notion / GitHub 折叠分区重启后还折着的思路）：
    /// 长对话里折起来的旧日子，重启应用又全展开等于白折；按分支记进
    /// UserDefaults，key 里带分支 id，各分支互不干扰。存的是当天零点，
    /// 和分组键同一条取法；今天不能折，存里即使有今天也不渲染成按钮。
    static func key(for roleID: UUID) -> String { "DevRelay.collapsedDays.\(roleID.uuidString)" }

    static func load(roleID: UUID, defaults: UserDefaults = .standard) -> Set<Date> {
        guard let dates = defaults.array(forKey: key(for: roleID)) as? [Date] else { return [] }
        return Set(dates)
    }

    static func save(_ collapsed: Set<Date>, roleID: UUID, defaults: UserDefaults = .standard) {
        defaults.set(Array(collapsed), forKey: key(for: roleID))
    }
}
