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

    static func load() -> [String] {
        UserDefaults.standard.stringArray(forKey: defaultsKey) ?? []
    }

    static func save(_ recents: [String]) {
        UserDefaults.standard.set(recents, forKey: defaultsKey)
    }
}
