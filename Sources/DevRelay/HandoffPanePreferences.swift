import Foundation

/// 交接面板筛选偏好（Linear 视图状态的思路）：状态药丸、分组、排序
/// 以前每次重启应用都回默认，天天按“待确认 + 按接收分支分组”审卡
/// 的人每回都要重新点一遍；记进 UserDefaults，下次打开接着上次的
/// 口径，和全局搜索筛选偏好同一条线。接收/来源分支是某个项目里的
/// 分支 id，换个项目就对不上，不记；关键字是临时找卡用的，不记。
/// 纯函数做编解码，存的值读不懂时回退到默认，不把面板筛成一片空。
struct HandoffPanePreferences: Equatable, Sendable {
    var status: CardFilterStatus = .all
    var grouping: CardGroupingMode = .none
    var sortOrder: CardSortOrder = .oldestFirst
    // 时间范围跟着同一份存（第四段）：上次限了最近 7 天，下次打开
    // 面板还是只看最近 7 天的卡，时间菜单写着当前口径，和附件
    // 一览时间范围偏好同一条线。
    var range: GlobalSearch.TimeRange = .all

    static let defaultsKey = "DevRelay.handoffPanePreferences"

    /// 编成一个字符串存：状态|分组|排序|时间范围。
    var encoded: String {
        [status.rawValue, grouping.rawValue, sortOrder.rawValue, range.rawValue]
            .joined(separator: "|")
    }

    /// 解码：段数不对整份回退默认；旧版本存的三段值照读、时间
    /// 范围回全部时间；某一段读不懂只回退那一段，其余读得懂的
    /// 照用，不因为一个坏值把四项全清掉。
    static func decode(_ raw: String?) -> HandoffPanePreferences {
        guard let raw else { return HandoffPanePreferences() }
        let parts = raw.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
        guard parts.count == 3 || parts.count == 4 else { return HandoffPanePreferences() }
        return HandoffPanePreferences(
            status: CardFilterStatus(rawValue: parts[0]) ?? .all,
            grouping: CardGroupingMode(rawValue: parts[1]) ?? .none,
            sortOrder: CardSortOrder(rawValue: parts[2]) ?? .oldestFirst,
            range: parts.count == 4
                ? GlobalSearch.TimeRange(rawValue: parts[3]) ?? .all : .all)
    }

    static func load() -> HandoffPanePreferences {
        decode(UserDefaults.standard.string(forKey: defaultsKey))
    }

    func save() {
        UserDefaults.standard.set(encoded, forKey: Self.defaultsKey)
    }
}
