import Foundation

/// 全局搜索筛选偏好（VS Code 搜索开关的思路）：排序、类型、时间范围、
/// 区分大小写 / 全词每次打开面板都重置，搜代码标识符的人每回都要
/// 重新点一遍；记进 UserDefaults，下次打开接着上次的口径。纯函数
/// 做编解码，存的值读不懂（旧版本留下的或手改的）时回退到默认，
/// 不把面板筛成一片空。
struct GlobalSearchPreferences: Equatable, Sendable {
    var sort: GlobalSearch.Sort = .branchOrder
    var kind: GlobalSearch.Kind = .all
    var timeRange: GlobalSearch.TimeRange = .all
    var options = GlobalSearch.Options()
    /// 只搜当前项目（VS Code 搜索范围的思路）：项目一多，同句话在
    /// 别的项目里也命中，翻结果时先被无关项目占满；开着时只搜
    /// 当前打开的项目，关着时搜全部，和以前一样。
    var currentProjectOnly = false
    /// 消息按发送者筛（Slack 搜索按发送者筛的思路）：同句话自己
    /// 发过、AI 也回过时只看一边的；默认全部消息，和以前一样。
    var speaker: MessageSpeaker = .all
    /// 只看收藏的消息（Slack 搜索只看已保存的思路）：收藏攒的是
    /// 要点，搜词时只想看当时标过的那几条；默认关着，和以前一样。
    var starredOnly = false
    /// 只看有附件的消息（Slack 搜索按内容类型筛的思路）：记得
    /// 某句话是跟着截图或文件一起发的时，只看带了附件的那几条；
    /// 默认关着，和以前一样。
    var attachmentsOnly = false

    static let defaultsKey = "DevRelay.globalSearchPreferences"

    /// 编成一个字符串存：排序|类型|时间范围|区分大小写|全词匹配|只搜当前项目|发送者|只看收藏|只看有附件。
    var encoded: String {
        [sort.rawValue, kind.rawValue, timeRange.rawValue,
         options.caseSensitive ? "1" : "0",
         options.wholeWord ? "1" : "0",
         currentProjectOnly ? "1" : "0",
         speaker.rawValue,
         starredOnly ? "1" : "0",
         attachmentsOnly ? "1" : "0"].joined(separator: "|")
    }

    /// 解码：段数不对整份回退默认；某一段读不懂只回退那一段，
    /// 其余读得懂的照用，不因为一个坏值把四项全清掉。旧版本存的
    /// 五段（还没有只搜当前项目）照读，范围回退到搜全部；六段
    /// （还没有发送者）照读，发送者回退到全部消息；七段（还没有
    /// 只看收藏）照读，只看收藏回退到关着；八段（还没有只看
    /// 有附件）照读，只看有附件回退到关着。
    static func decode(_ raw: String?) -> GlobalSearchPreferences {
        guard let raw else { return GlobalSearchPreferences() }
        let parts = raw.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
        guard (5...9).contains(parts.count) else { return GlobalSearchPreferences() }
        return GlobalSearchPreferences(
            sort: GlobalSearch.Sort(rawValue: parts[0]) ?? .branchOrder,
            kind: GlobalSearch.Kind(rawValue: parts[1]) ?? .all,
            timeRange: GlobalSearch.TimeRange(rawValue: parts[2]) ?? .all,
            options: GlobalSearch.Options(caseSensitive: parts[3] == "1",
                                          wholeWord: parts[4] == "1"),
            currentProjectOnly: parts.count >= 6 && parts[5] == "1",
            speaker: parts.count >= 7 ? MessageSpeaker(rawValue: parts[6]) ?? .all : .all,
            starredOnly: parts.count >= 8 && parts[7] == "1",
            attachmentsOnly: parts.count >= 9 && parts[8] == "1")
    }

    static func load() -> GlobalSearchPreferences {
        decode(UserDefaults.standard.string(forKey: defaultsKey))
    }

    func save() {
        UserDefaults.standard.set(encoded, forKey: Self.defaultsKey)
    }
}
