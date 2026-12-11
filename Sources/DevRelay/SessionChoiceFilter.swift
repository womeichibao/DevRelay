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
}
