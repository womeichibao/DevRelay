import Foundation

/// 全局搜索的最近搜索（Raycast / VS Code 的最近搜索思路）：同一句话
/// 隔几天又要搜时，不用重新敲一遍；空查询时列出最近 5 条，点一下
/// 填进搜索框。只记用户真正搜过的词：回车提交或点开一条结果时记，
/// 空查询不记。纯函数做去重与截断，方便测试。
enum RecentSearches {
    static let defaultsKey = "DevRelay.recentGlobalSearches"
    static let maximumCount = 5

    /// 新词放最前面，搜过的词提到前面不重复，最多留 5 条；
    /// 空词不记，原列表原样返回。
    static func appending(_ query: String, to recents: [String]) -> [String] {
        let term = query.trimmed
        guard !term.isEmpty else { return recents }
        return Array(([term] + recents.filter { $0 != term }).prefix(maximumCount))
    }

    /// 删掉一条最近搜索（Raycast / Safari 最近搜索单条删除的思路）：
    /// 敲错的词、一次性的词混在最近里，以前只能全清、好词一起没；
    /// 只删这一条，其余顺序不变，删不存在的词原样返回。
    static func removing(_ term: String, from recents: [String]) -> [String] {
        recents.filter { $0 != term }
    }

    static func load() -> [String] {
        UserDefaults.standard.stringArray(forKey: defaultsKey) ?? []
    }

    static func save(_ recents: [String]) {
        UserDefaults.standard.set(recents, forKey: defaultsKey)
    }
}
