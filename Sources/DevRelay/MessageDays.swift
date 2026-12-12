import Foundation

/// 消息按天分组（Slack / Telegram 的日期分隔线思路）：长对话按天切开，
/// 每天开头一条日期药丸，今天和昨天写中文，同年只写月日，跨年写完整年份。
/// 纯函数，方便测试。
enum MessageDays {
    struct Day: Identifiable {
        var id: Date { date }
        let date: Date
        let label: String
        var messages: [RelayMessage]
    }

    /// 按消息顺序分组：同一天的消息进同一组，组按时间升序。
    static func groups(for messages: [RelayMessage], now: Date = Date()) -> [Day] {
        var days: [Day] = []
        for message in messages {
            let day = Calendar.current.startOfDay(for: message.created)
            if days.last?.date == day {
                days[days.count - 1].messages.append(message)
            } else {
                days.append(Day(date: day, label: label(for: day, now: now), messages: [message]))
            }
        }
        return days
    }

    /// 按日期跳转的入口（Slack / Telegram 的日期跳转思路）：长对话按天列出来，
    /// 点哪天就滚到那天第一条消息；返回 (日期, 文案, 第一条消息 id, 当天条数)，
    /// 空对话返回空数组。菜单里写清每天几条，翻到冷清的那天不用猜。
    struct JumpTarget: Equatable {
        let date: Date
        let label: String
        let messageID: UUID
        let count: Int
    }

    static func jumpTargets(for messages: [RelayMessage], now: Date = Date()) -> [JumpTarget] {
        groups(for: messages, now: now).compactMap { day in
            guard let first = day.messages.first else { return nil }
            return JumpTarget(date: day.date, label: day.label, messageID: first.id,
                              count: day.messages.count)
        }
    }

    /// 上一天 / 下一天的落点（Slack 按日期跳转的键盘思路）：
    /// 长对话跨了好几天时，按日期跳转菜单要点开再选哪天；
    /// ⌘⇧[ / ⌘⇧] 一天一天跳到那天第一条消息，最后一天
    /// 之后绕回第一天、第一天之前绕回最后一天。还没跳过、
    /// 或上次落点不在这个对话里时，下一天从第一天算起、
    /// 上一天从最后一天算起。不到两天时返回 nil，菜单项
    /// 跟着禁用。纯函数，方便测试。
    static func adjacentDayMessageID(in messages: [RelayMessage], after id: UUID?,
                                     step: Int) -> UUID? {
        let targets = jumpTargets(for: messages)
        guard targets.count >= 2 else { return nil }
        let firstIDs = Set(targets.map(\.messageID))
        if step >= 0 {
            return MessageJump.next(in: messages, after: id) { firstIDs.contains($0.id) }
        }
        return MessageJump.previous(in: messages, before: id) { firstIDs.contains($0.id) }
    }

    /// 某一天的分隔线文案：今天、昨天、同年写月日、跨年写完整年份。
    static func label(for day: Date, now: Date = Date()) -> String {
        let calendar = Calendar.current
        if calendar.isDate(day, inSameDayAs: now) { return "今天" }
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: now),
           calendar.isDate(day, inSameDayAs: yesterday) { return "昨天" }
        let year = calendar.component(.year, from: day)
        let month = calendar.component(.month, from: day)
        let dayNumber = calendar.component(.day, from: day)
        if year == calendar.component(.year, from: now) { return "\(month)月\(dayNumber)日" }
        return "\(year)年\(month)月\(dayNumber)日"
    }

    /// 某一天的完整日期文案：不管今天昨天还是同年，都写全年月日。
    /// 分隔线右键复制日期时用它，贴进汇报里不用再换算“昨天”是哪天。
    static func fullLabel(for day: Date) -> String {
        let calendar = Calendar.current
        let year = calendar.component(.year, from: day)
        let month = calendar.component(.month, from: day)
        let dayNumber = calendar.component(.day, from: day)
        return "\(year)年\(month)月\(dayNumber)日"
    }
}
