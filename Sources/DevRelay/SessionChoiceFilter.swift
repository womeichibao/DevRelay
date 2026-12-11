import Foundation

/// 会话选择器搜索（VS Code / Finder 的列表筛选思路）：Codex / Claude
/// 的会话越攒越多，标题相似的好几个时，敲几个字按标题、目录或会话 id
/// 筛出来，不用一页一页翻；空查询返回全部。纯函数，方便测试。
enum SessionChoiceFilter {
    static func filter(_ sessions: [SessionChoice], query: String) -> [SessionChoice] {
        let needle = query.trimmed.lowercased()
        guard !needle.isEmpty else { return sessions }
        return sessions.filter {
            $0.title.lowercased().contains(needle)
                || $0.directory.lowercased().contains(needle)
                || $0.id.lowercased().contains(needle)
        }
    }

    /// 按最后活动时间排（VS Code 最近打开的思路）：最近动过的会话在上面，
    /// 标题相似的会话好几个时不用先翻旧的；拿不到时间的沉底，原有顺序不变。
    static func sortedByRecency(_ sessions: [SessionChoice]) -> [SessionChoice] {
        sessions.enumerated().sorted { lhs, rhs in
            switch (lhs.element.lastActive, rhs.element.lastActive) {
            case let (a?, b?): return a == b ? lhs.offset < rhs.offset : a > b
            case (_?, nil): return true
            case (nil, _?): return false
            case (nil, nil): return lhs.offset < rhs.offset
            }
        }.map(\.element)
    }
}
