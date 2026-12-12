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

    /// 按发送者筛（Slack Saved Items 按来源筛 / 附件一览按发送者筛的
    /// 同一条线）：星标里自己定的口径和 AI 给的结论混在一起，只想看
    /// AI 的结论或自己留的话时分开看。
    enum Sender: String, CaseIterable, Sendable {
        case all, mine, ai

        var title: String {
            switch self {
            case .all: "全部"
            case .mine: "我的消息"
            case .ai: "AI 回复"
            }
        }
    }

    /// 一览排序（Slack Saved Items / Notion 列表排序的思路）：默认
    /// 最新在上，最近留的先看到；按时间顺序回看一串要点时切最旧
    /// 在上，从头顺着读。段内顺序跟着走，键盘导航和导出同一口径。
    enum Sort: String, CaseIterable, Sendable {
        case newestFirst, oldestFirst

        var title: String {
            switch self {
            case .newestFirst: "最新在上"
            case .oldestFirst: "最旧在上"
            }
        }
    }

    /// 各项目的收藏消息：项目按列表顺序，段按项目里分支的顺序，段内
    /// 默认最新的在上面（收藏是回头看的，最近留的先看到）；没有收藏
    /// 的分支不成段，没有收藏的项目不成组。已归档分支的收藏也列——星标是
    /// 用户亲手留的，归档分支不等于不要了，段名会注明已归档。
    /// 带关键字时只留正文、分支名或项目名对得上的（Slack Saved Items
    /// 的搜索思路）：收藏攒多了，只记得大概说了什么时敲词找，不用
    /// 一个项目一个项目翻；不区分大小写，空查询返回全部。
    /// 按发送者筛时只留那一类，和关键字叠加；默认全部，和以前一样。
    /// 按项目筛时只留那个项目的收藏（Linear 收件箱按项目过滤的
    /// 思路，和待处理总览同一条线）：收藏攒在好几个项目里，只想
    /// 回看一个项目的要点时收窄到那个项目；nil 看全部项目。
    /// 排序默认最新在上，切最旧在上时段内倒过来，项目和分支段
    /// 的顺序不变。
    /// 按分支筛时只留那一支的收藏（Slack Saved Items 按来源筛的
    /// 思路）：一个项目里好几支都留了要点，只想回看开发那支的
    /// 结论时收窄到那一支；nil 看全部分支，和项目、发送者、
    /// 关键字叠加。
    /// 按时间范围筛时只留范围内的收藏（Slack / GitHub 搜索时间
    /// 筛选的思路，和全局搜索同一条线）：收藏攒了几个月，只想
    /// 回看这周留的要点时不用翻过一堆旧的；默认全部时间，和
    /// 以前一样，口径和全局搜索的时间范围一致（今天按自然日、
    /// 7 天 / 30 天按 24 小时回推）。
    /// 只看有附件时只留带了附件的收藏（Slack 搜索按内容类型筛
    /// 的思路，和全局搜索只看有附件同一条线）：要点是跟着截图
    /// 或文件一起留的时，只看带了附件的那几条，点过去就能看
    /// 原图原文件；默认关着，和以前一样，附件为空数组不算带了。
    /// 按模型筛时只留那个模型答的收藏（ChatGPT / Claude 按模型
    /// 回看的思路）：分支中途换过模型，收藏里好几个模型的结论
    /// 混在一起，只想回看某个模型给的方案时收窄到它；nil 看
    /// 全部模型，和项目、分支、时间、关键字、发送者叠加。用户
    /// 消息和没记模型的老回复不算任何模型，筛了模型就不出现。
    /// 只看已中止时只留中止后留下的半截回复（ChatGPT / Linear
    /// 按状态回看的思路，和对话内搜索、全局搜索只看已中止同
    /// 一条线）：当时标了星想回头接着问的半截结论，只看这几
    /// 条不用翻过一堆答完的收藏；默认关着，和以前一样。
    static func groups(projects: [RelayProject], query: String = "",
                       sender: Sender = .all, projectID: UUID? = nil,
                       sort: Sort = .newestFirst, roleID: UUID? = nil,
                       range: GlobalSearch.TimeRange = .all,
                       attachmentsOnly: Bool = false,
                       model: String? = nil,
                       cancelledOnly: Bool = false,
                       now: Date = Date()) -> [Group] {
        let query = query.trimmed
        return projects.filter { projectID == nil || $0.id == projectID }.compactMap { project in
            let sections = project.roles.filter { roleID == nil || $0.id == roleID }
                .compactMap { role -> Section? in
                let entries = role.messages.filter { message in
                    guard message.starred else { return false }
                    guard range.contains(message.created, now: now) else { return false }
                    if attachmentsOnly, message.attachments?.isEmpty ?? true { return false }
                    if cancelledOnly, !message.cancelled { return false }
                    if let model, message.model?.trimmed != model { return false }
                    if sender == .mine, !message.isUser { return false }
                    if sender == .ai, message.isUser { return false }
                    guard !query.isEmpty else { return true }
                    return GlobalSearch.searchableText(message)
                        .localizedCaseInsensitiveContains(query)
                        || role.name.localizedCaseInsensitiveContains(query)
                        || project.name.localizedCaseInsensitiveContains(query)
                }
                    .sorted { sort == .newestFirst ? $0.created > $1.created
                                                   : $0.created < $1.created }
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

    /// 是否有筛选动过默认（Linear 清除筛选的思路，和待处理总览、
    /// 交接面板一键清除同一条线）：一览的筛选叠了八处，回看完
    /// 一轮想回到全看时一个一个点回去太绕；任一处不是默认就给
    /// “清除筛选”入口，点一下全回默认。关键字有自己的清空
    /// 按钮，不算在这里，清除筛选也不动关键字。纯函数，方便测试。
    static func hasActiveFilter(sender: Sender = .all, projectID: UUID? = nil,
                                sort: Sort = .newestFirst, roleID: UUID? = nil,
                                range: GlobalSearch.TimeRange = .all,
                                attachmentsOnly: Bool = false,
                                model: String? = nil,
                                cancelledOnly: Bool = false) -> Bool {
        sender != .all || projectID != nil || sort != .newestFirst
            || roleID != nil || range != .all || attachmentsOnly
            || model != nil || cancelledOnly
    }

    /// 全部项目收藏总数：侧边栏一览按钮旁的角标用它。
    static func totalStarred(in projects: [RelayProject]) -> Int {
        projects.reduce(0) { total, project in
            total + project.roles.reduce(0) { $0 + $1.messages.count(where: \.starred) }
        }
    }

    /// 键盘导航用的扁平收藏列（Slack Saved Items / Raycast 列表键盘
    /// 流的思路）：按屏幕上的顺序排——项目、分支段、段内按一览排序，
    /// 上下键走的顺序就是眼睛看到的顺序。
    static func flattened(groups: [Group]) -> [Entry] {
        groups.flatMap { $0.sections.flatMap(\.entries) }
    }

    /// 把一览现在列出来的收藏导出成 Markdown（Slack Saved Items 导出 /
    /// Notion 把要点带走的思路）：星标攒的是要点，想整份贴进复盘或
    /// 文档时以前只能一条一条跳过去抄。按一览的分组写：项目一段、
    /// 分支一小节（已归档注明），每条写发言人、回答模型、时间和正文
    /// 全文；搜了关键字时导的就是筛出来的这几条，和屏幕上一致。
    /// 正文走对话导出同一口径（用户消息剥掉角色前缀、AI 回复剥掉
    /// 交接块）；分支或项目找不到了退回可搜索文本，不编造。纯函数，
    /// 方便测试。
    static func markdown(groups: [Group], projects: [RelayProject]) -> String {
        let total = groups.reduce(0) { $0 + $1.count }
        var lines = ["# 收藏一览", "", "共 \(total) 条收藏。"]
        for group in groups {
            lines.append("")
            lines.append("## \(group.project.name) · \(group.count) 条")
            for section in group.sections {
                lines.append("")
                lines.append(section.archived
                             ? "### \(section.roleName)（已归档） · \(section.entries.count) 条"
                             : "### \(section.roleName) · \(section.entries.count) 条")
                for entry in section.entries {
                    let project = projects.first { $0.id == entry.projectID }
                    let role = project?.role(entry.roleID)
                    let text = if let project, let role {
                        ConversationExport.displayText(for: entry.message, from: role, in: project)
                    } else {
                        GlobalSearch.searchableText(entry.message)
                    }
                    var heading = entry.message.isUser ? "我的消息" : "AI 回复"
                    if let model = ConversationExport.modelLabel(for: entry.message) {
                        heading += " · 模型：\(model)"
                    }
                    heading += " · \(RelayTime.fullString(from: entry.message.created))"
                    lines.append("")
                    lines.append("#### \(heading)")
                    if !text.trimmed.isEmpty {
                        lines.append("")
                        lines.append(text.trimmed)
                    }
                    let attachments = entry.message.attachments ?? []
                    if !attachments.isEmpty {
                        lines.append("")
                        for attachment in attachments {
                            lines.append("- 附件：\(attachment.name)")
                        }
                    }
                }
            }
        }
        return lines.joined(separator: "\n") + "\n"
    }
}
