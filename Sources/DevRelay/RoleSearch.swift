import Foundation

/// 侧边栏分支搜索（Slack / Discord 的侧边栏过滤思路）：分支多了不用 ⌘K
/// 也能直接筛，敲名字、模型或备注里的词就找到。纯函数，方便测试。
enum RoleSearch {
    /// 按名字、模型（含提供方名）或备注筛；空查询返回全部，不区分大小写。
    static func filter(roles: [RelayRole], query: String) -> [RelayRole] {
        let query = query.trimmed.lowercased()
        guard !query.isEmpty else { return roles }
        return roles.filter { role in
            role.name.lowercased().contains(query)
                || role.model.lowercased().contains(query)
                || role.provider.title.lowercased().contains(query)
                || role.note.lowercased().contains(query)
        }
    }
}
