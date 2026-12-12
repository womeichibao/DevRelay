import Foundation

/// 跨项目收藏一览（Slack Saved Items 的思路）：星标的消息散在各个项目
/// 各个分支里，以前只能进每个分支开“只看收藏”一条条翻；一览把全部
/// 项目的收藏按项目、分支分段列出来，点一下跳到那条消息。纯函数，
/// 方便测试。
enum StarredOverview {
    struct Entry: Identifiable {
        let message: RelayMessage
        let roleID: UUID
        let roleName: String
        let archived: Bool
        let projectID: UUID
        let projectName: String
        var id: UUID { message.id }
    }

    struct Section: Identifiable {
        let roleID: UUID
        let roleName: String
        let archived: Bool
        let entries: [Entry]
        var id: UUID { roleID }
    }

    struct Group: Identifiable {
        let project: RelayProject
        let sections: [Section]
        var id: UUID { project.id }
        var count: Int { sections.reduce(0) { $0 + $1.entries.count } }
    }

    /// 各项目的收藏消息：项目按列表顺序，段按项目里分支的顺序，段内
    /// 最新的在上面（收藏是回头看的，最近留的先看到）；没有收藏的分支
    /// 不成段，没有收藏的项目不成组。已归档分支的收藏也列——星标是
    /// 用户亲手留的，归档分支不等于不要了，段名会注明已归档。
    /// 带关键字时只留正文、分支名或项目名对得上的（Slack Saved Items
    /// 的搜索思路）：收藏攒多了，只记得大概说了什么时敲词找，不用
    /// 一个项目一个项目翻；不区分大小写，空查询返回全部。
    static func groups(projects: [RelayProject], query: String = "") -> [Group] {
        let query = query.trimmed
        return projects.compactMap { project in
            let sections = project.roles.compactMap { role -> Section? in
                let entries = role.messages.filter { message in
                    guard message.starred else { return false }
                    guard !query.isEmpty else { return true }
                    return GlobalSearch.searchableText(message)
                        .localizedCaseInsensitiveContains(query)
                        || role.name.localizedCaseInsensitiveContains(query)
                        || project.name.localizedCaseInsensitiveContains(query)
                }
                    .sorted { $0.created > $1.created }
                    .map { Entry(message: $0, roleID: role.id, roleName: role.name,
                                 archived: role.archived,
                                 projectID: project.id, projectName: project.name) }
                return entries.isEmpty ? nil
                    : Section(roleID: role.id, roleName: role.name,
                              archived: role.archived, entries: entries)
            }
            return sections.isEmpty ? nil : Group(project: project, sections: sections)
        }
    }

    /// 全部项目收藏总数：侧边栏一览按钮旁的角标用它。
    static func totalStarred(in projects: [RelayProject]) -> Int {
        projects.reduce(0) { total, project in
            total + project.roles.reduce(0) { $0 + $1.messages.count(where: \.starred) }
        }
    }
}
