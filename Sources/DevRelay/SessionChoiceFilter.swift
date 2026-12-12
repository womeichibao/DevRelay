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

    /// 按时间范围筛（Slack / GitHub 搜索时间筛选的思路，和全局
    /// 搜索、收藏一览、附件一览、交接面板同一条线）：会话攒了
    /// 几个月，只想绑这周动过的那个时按今天 / 最近 7 天 /
    /// 最近 30 天收窄，按最后活动时间算，口径和全局搜索一致；
    /// 拿不到时间的会话限了范围就筛掉（证明不了在范围内），
    /// 全部时间原样全留。纯函数，方便测试。
    static func filter(_ sessions: [SessionChoice], range: GlobalSearch.TimeRange,
                       now: Date = Date()) -> [SessionChoice] {
        guard range != .all else { return sessions }
        return sessions.filter { session in
            guard let lastActive = session.lastActive else { return false }
            return range.contains(lastActive, now: now)
        }
    }

    /// 是否有筛选动过默认（Linear 清除筛选的思路，和待处理
    /// 总览、全局搜索、⌘K 一键清除筛选同一条线）：时间范围
    /// 限着时想回到全看，不用再点开菜单选回全部时间；搜索词
    /// 有自己的清空按钮，不算在这里，清除筛选也不动搜索词。
    /// 纯函数，方便测试。
    static func hasActiveFilter(range: GlobalSearch.TimeRange = .all) -> Bool {
        range != .all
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

    /// 当前绑定的会话置顶（VS Code 已选标记的思路）：第三十四轮行尾
    /// 已标“当前绑定”，但会话多了、绑定的是个旧会话时，它沉在列表
    /// 下面，打开选择器先得翻半天才确认现在绑的是哪个；置顶后第一眼
    /// 就看到，其余会话保持传入的顺序（搜索筛完、按最近活动排完再置顶）。
    /// 没绑定、或绑定的不在列表里时原样返回。
    static func boundFirst(_ sessions: [SessionChoice], boundID: String?) -> [SessionChoice] {
        guard let boundID,
              let index = sessions.firstIndex(where: { $0.id == boundID }),
              index > 0 else { return sessions }
        var next = sessions
        next.insert(next.remove(at: index), at: 0)
        return next
    }
}
