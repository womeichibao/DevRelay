import Foundation

/// 待处理卡片的筛选（Linear 的 F 过滤）：按状态、接收分支和关键字
/// （标题、口令、验收、备注、分支名）缩小交接列表，卡多的时候
/// 不用一眼一眼翻。纯函数，方便测试。
enum CardFilterStatus: String, CaseIterable, Sendable {
    case all
    case pending
    case active
    case failed
    case overdue

    var title: String {
        switch self {
        case .all: "全部"
        case .pending: "待确认"
        case .active: "执行中"
        case .failed: "失败"
        case .overdue: "超期"
        }
    }

    /// 该筛选项对应的卡片状态；全部时不限制状态。超期不是一个状态，
    /// 是待确认里放超过一天的，apply 里单独用 CardOverdue 判断。
    var statuses: [CardStatus]? {
        switch self {
        case .all, .overdue: nil
        case .pending: [.pending]
        case .active: [.sending, .uncertain]
        case .failed: [.failed]
        }
    }
}

enum CardFilter {
    /// 对传入的卡片列表做筛选：状态、接收分支、来源分支（nil 为全部）、类型
    /// （派单 / 回传 / 子需求合并，nil 为全部）、关键字
    /// （标题、口令、验收、备注、来源或接收分支名，忽略大小写，
    /// 和待处理总览关键字、全局搜索搜卡片同一口径）。空查询不限制。
    /// 超期只留待确认里放超过一天的卡，超期多久以 now 为准，默认现在。
    /// 时间范围（Slack / GitHub 搜索时间筛选的思路，和全局搜索、
    /// 收藏一览、附件一览同一条线）：记录页攒了几个月的卡，只想
    /// 看这周的交接时按今天 / 最近 7 天 / 最近 30 天收窄，按卡片
    /// 创建时间算，口径和全局搜索一致；默认全部时间，和以前一样。
    /// 只看有备注（Linear 只看带评论议题的思路）：备注里写着
    /// 为什么先不确认、要等谁，审卡前想先把留过话的几张挑出来
    /// 看时开着；备注只有空白的不算留过话，默认关着，和以前一样。
    /// 只看有附件（Slack 搜索按内容类型筛的思路，和全局搜索、
    /// 收藏一览只看有附件同一条线）：口令跟着截图或文件一起
    /// 派的卡，审之前先把带了附件的几张挑出来对着图看；
    /// 附件为空数组不算带了，默认关着，和以前一样。
    /// 只看验收未完成（Linear / GitHub 任务清单只看未完成项
    /// 的思路）：审卡前先把验收还没勾完的卡挑出来，没写
    /// 验收条件的卡不算未完成，默认关着，和以前一样。
    static func apply(cards: [RelayCard], status: CardFilterStatus, target: UUID?,
                      source: UUID? = nil, kind: CardKind? = nil, query: String,
                      range: GlobalSearch.TimeRange = .all,
                      notedOnly: Bool = false,
                      attachmentsOnly: Bool = false,
                      uncheckedAcceptanceOnly: Bool = false,
                      roleName: (UUID) -> String?,
                      now: Date = Date()) -> [RelayCard] {
        let needle = query.trimmed.lowercased()
        return cards.filter { card in
            if let statuses = status.statuses, !statuses.contains(card.status) { return false }
            if status == .overdue, !CardOverdue.isOverdue(card, now: now) { return false }
            if let target, card.target != target { return false }
            if let source, card.source != source { return false }
            if let kind, card.kind != kind { return false }
            if !range.contains(card.created, now: now) { return false }
            if notedOnly, card.note.trimmed.isEmpty { return false }
            if attachmentsOnly, card.attachments?.isEmpty ?? true { return false }
            if uncheckedAcceptanceOnly,
               !AcceptanceChecklist.hasUnchecked(acceptance: card.acceptance,
                                                 checked: Set(card.checkedAcceptance)) {
                return false
            }
            guard !needle.isEmpty else { return true }
            let haystack = [
                card.title, card.brief, card.acceptance, card.note,
                roleName(card.source) ?? "", roleName(card.target) ?? "",
            ].joined(separator: " ").lowercased()
            return haystack.contains(needle)
        }
    }

    /// 交接面板现在列出来的卡：先按状态、接收/来源、类型、关键字筛，
    /// 再按最老/最新优先排，和屏幕上看到的顺序一致。导出当前筛选时
    /// 导的就是这一份，不用把筛掉的也带上。纯函数，方便测试。
    static func visible(cards: [RelayCard], status: CardFilterStatus, target: UUID?,
                        source: UUID? = nil, kind: CardKind? = nil, query: String,
                        range: GlobalSearch.TimeRange = .all,
                        notedOnly: Bool = false,
                        attachmentsOnly: Bool = false,
                        uncheckedAcceptanceOnly: Bool = false,
                        sortOrder: CardSortOrder,
                        roleName: (UUID) -> String?,
                        now: Date = Date()) -> [RelayCard] {
        CardGrouping.sorted(
            cards: apply(cards: cards, status: status, target: target, source: source,
                         kind: kind, query: query, range: range, notedOnly: notedOnly,
                         attachmentsOnly: attachmentsOnly,
                         uncheckedAcceptanceOnly: uncheckedAcceptanceOnly,
                         roleName: roleName, now: now),
            order: sortOrder)
    }

    /// 各筛选项对应的卡片数：筛卡片的药丸上直接写数量（Linear 的过滤计数思路），
    /// 不用点进去才知道每个状态有几张；全部就是列表总数。
    static func counts(cards: [RelayCard], now: Date = Date()) -> [CardFilterStatus: Int] {
        var result: [CardFilterStatus: Int] = [.all: cards.count]
        for status in CardFilterStatus.allCases where status != .all {
            if status == .overdue {
                result[status] = cards.count { CardOverdue.isOverdue($0, now: now) }
            } else {
                let wanted = status.statuses ?? []
                result[status] = cards.count { wanted.contains($0.status) }
            }
        }
        return result
    }
}
