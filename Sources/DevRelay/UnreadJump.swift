import Foundation

/// 第一条未读消息（Slack / Telegram 的“回到未读”思路）：点开一个有未读角标的
/// 分支时，直接滚到第一条没看过的消息，不用从底部往上翻；上面再画一条
/// “N 条未读”分隔线，看一眼就知道从哪开始是新的。
/// 纯函数：readCount 是点开前记下的已读数，旧数据没有已读数（nil）时按全部已读算。
enum UnreadJump {
    /// 返回第一条未读的 id 和未读条数；没有未读时返回 nil。
    static func firstUnread(in messages: [RelayMessage], readCount: Int?) -> (id: UUID, count: Int)? {
        let read = readCount ?? messages.count
        guard read < messages.count else { return nil }
        return (messages[read].id, messages.count - read)
    }

    /// 全部项目按项目顺序、项目内侧边栏顺序（置顶在前）摊平的
    /// 没归档分支：下一个/上一个未读共用同一份顺序。
    static func ordered(projects: [RelayProject]) -> [(projectID: UUID, role: RelayRole)] {
        projects.flatMap { project in
            RoleOrdering.sorted(project.roles.filter { !$0.archived })
                .map { (projectID: project.id, role: $0) }
        }
    }

    /// 下一个有未读的分支（Slack 跳到下一个未读频道的思路）：未读角标
    /// 散在几个项目、几个分支上时，一个一个点过去太绕；按项目顺序、
    /// 项目内侧边栏顺序（置顶在前）从当前分支往后找，找不到绕回开头。
    /// 已归档分支不算（侧边栏收在已归档里，跳过去反而找不到），当前
    /// 分支本身不算（正在看的分支标了未读也不原地打转）。没有时 nil。
    static func nextUnread(projects: [RelayProject], currentProjectID: UUID?,
                           currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 + 1 } ?? 0
        for offset in 0..<ordered.count {
            let entry = ordered[(start + offset) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.unreadCount > 0 {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }

    /// 上一个有未读的分支（Slack 上一个未读频道的思路）：⌘⇧U 清
    /// 未读时跳过头了、或想先回头看刚跳过的那个，不用绕一整圈；
    /// 顺序和下一个未读同一份，从当前分支往前找，找不到绕回末尾。
    /// 已归档分支和当前分支本身同样不算。没有时 nil。
    static func previousUnread(projects: [RelayProject], currentProjectID: UUID?,
                               currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 - 1 } ?? ordered.count - 1
        for offset in 0..<ordered.count {
            let entry = ordered[((start - offset) % ordered.count + ordered.count) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.unreadCount > 0 {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }
}

/// 正在执行的分支之间跳转（Slack 跳到下一个未读频道
/// 的同款思路，用在执行中）：几个项目、几个分支同时
/// 在跑时，想挨个看它们跑到哪了，只能在侧边栏和项目
/// 菜单里翻“执行中”标记；按项目顺序、项目内侧边栏
/// 顺序（置顶在前）从当前分支往后/往前找下一个正在
/// 执行的，找不到绕回开头/末尾。已归档分支不算（侧
/// 边栏收在已归档里），当前分支本身不算（正在看的这
/// 支在跑也不原地打转）。纯函数，方便测试。
enum RunningJump {
    static func nextRunning(projects: [RelayProject], running: Set<UUID>,
                            currentProjectID: UUID?,
                            currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 + 1 } ?? 0
        for offset in 0..<ordered.count {
            let entry = ordered[(start + offset) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if running.contains(entry.role.id) {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }

    static func previousRunning(projects: [RelayProject], running: Set<UUID>,
                                currentProjectID: UUID?,
                                currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 - 1 } ?? ordered.count - 1
        for offset in 0..<ordered.count {
            let entry = ordered[((start - offset) % ordered.count + ordered.count) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if running.contains(entry.role.id) {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }
}

/// 有草稿的分支之间跳转（Slack 草稿汇总的同款思路，用在跳转上）：
/// 几个项目、几个分支各留了半句没发出去的口令时，⌘K 只看草稿还要
/// 敲字选、侧边栏草稿标记要挨个项目翻；按项目顺序、项目内侧边栏
/// 顺序（置顶在前）从当前分支往后/往前找下一个有草稿的，找不到
/// 绕回开头/末尾。已归档分支不算（侧边栏收在已归档里），当前分支
/// 本身不算（正在写的这支有草稿也不原地打转）。纯函数，方便测试。
enum DraftJump {
    static func nextDraft(projects: [RelayProject], drafts: Set<UUID>,
                          currentProjectID: UUID?,
                          currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 + 1 } ?? 0
        for offset in 0..<ordered.count {
            let entry = ordered[(start + offset) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if drafts.contains(entry.role.id) {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }

    static func previousDraft(projects: [RelayProject], drafts: Set<UUID>,
                              currentProjectID: UUID?,
                              currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 - 1 } ?? ordered.count - 1
        for offset in 0..<ordered.count {
            let entry = ordered[((start - offset) % ordered.count + ordered.count) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if drafts.contains(entry.role.id) {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }
}

/// 有待确认卡的分支之间跳转（Linear 审队列按分支走的
/// 思路）：待确认卡散在几个项目、几个接收分支上时，
/// ⌘⇧P 直接弹最老的一张审，⌘⌥⇧→ 是先落到有卡等着
/// 审的分支上看上下文，再决定审哪张；按项目顺序、项
/// 目内侧边栏顺序（置顶在前）从当前分支往后/往前找，
/// 找不到绕回开头/末尾。已归档分支不算（侧边栏收在
/// 已归档里），当前分支本身不算（正在看的这支有卡也
/// 不原地打转）。纯函数，方便测试。
enum PendingJump {
    /// 有待确认卡指向的分支 id 集合：只算待确认状态，
    /// 已送达、已回传、已撤销的卡不算。
    static func pendingRoleIDs(in project: RelayProject) -> Set<UUID> {
        Set(project.cards.filter { $0.status == .pending }.map(\.target))
    }

    static func nextPending(projects: [RelayProject],
                            currentProjectID: UUID?,
                            currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        var pending: [UUID: Set<UUID>] = [:]
        for project in projects { pending[project.id] = pendingRoleIDs(in: project) }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 + 1 } ?? 0
        for offset in 0..<ordered.count {
            let entry = ordered[(start + offset) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if pending[entry.projectID]?.contains(entry.role.id) == true {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }

    static func previousPending(projects: [RelayProject],
                                currentProjectID: UUID?,
                                currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        var pending: [UUID: Set<UUID>] = [:]
        for project in projects { pending[project.id] = pendingRoleIDs(in: project) }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 - 1 } ?? ordered.count - 1
        for offset in 0..<ordered.count {
            let entry = ordered[((start - offset) % ordered.count + ordered.count) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if pending[entry.projectID]?.contains(entry.role.id) == true {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }
}

/// 等待回传的分支之间跳转（Linear 按状态巡视队列的
/// 思路，用在派单方）：任务派出去、还没回传的分支
/// 散在几个项目时，侧边栏“等待回传”标记要挨个项目
/// 翻；按项目顺序、项目内侧边栏顺序（置顶在前）从
/// 当前分支往后/往前找下一个等回传的，找不到绕回
/// 开头/末尾。已归档分支不算（侧边栏收在已归档
/// 里），当前分支本身不算（正在看的这支在等也不原
/// 地打转）。纯函数，方便测试。
enum AwaitingJump {
    /// 等待回传的分支 id 集合：只算已送达还没回传的
    /// 任务卡的来源分支，和侧边栏“等待回传”状态同
    /// 一口径（RoleStatus.awaitingReturn）。
    static func awaitingRoleIDs(in project: RelayProject) -> Set<UUID> {
        Set(project.cards.filter { $0.status == .sent }.map(\.source))
    }

    static func nextAwaiting(projects: [RelayProject],
                             currentProjectID: UUID?,
                             currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        var awaiting: [UUID: Set<UUID>] = [:]
        for project in projects { awaiting[project.id] = awaitingRoleIDs(in: project) }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 + 1 } ?? 0
        for offset in 0..<ordered.count {
            let entry = ordered[(start + offset) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if awaiting[entry.projectID]?.contains(entry.role.id) == true {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }

    static func previousAwaiting(projects: [RelayProject],
                                 currentProjectID: UUID?,
                                 currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        var awaiting: [UUID: Set<UUID>] = [:]
        for project in projects { awaiting[project.id] = awaitingRoleIDs(in: project) }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 - 1 } ?? ordered.count - 1
        for offset in 0..<ordered.count {
            let entry = ordered[((start - offset) % ordered.count + ordered.count) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if awaiting[entry.projectID]?.contains(entry.role.id) == true {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }
}

/// 有收藏消息的分支之间跳转（Slack Saved Items 按来源巡视的
/// 同款思路，用在跳转上）：星标要点散在几个项目、几个分支
/// 时，收藏一览只列要点、看不到上下文，侧边栏又没有收藏标
/// 记；按项目顺序、项目内侧边栏顺序（置顶在前）从当前分支
/// 往后/往前找下一个有收藏的，找不到绕回开头/末尾。已归档
/// 分支不算（侧边栏收在已归档里，收藏一览里仍能看），当前
/// 分支本身不算（正在看的这支有收藏也不原地打转）。纯函
/// 数，方便测试。
enum StarredJump {
    static func nextStarred(projects: [RelayProject],
                            currentProjectID: UUID?,
                            currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 + 1 } ?? 0
        for offset in 0..<ordered.count {
            let entry = ordered[(start + offset) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.messages.contains(where: \.starred) {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }

    static func previousStarred(projects: [RelayProject],
                                currentProjectID: UUID?,
                                currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 - 1 } ?? ordered.count - 1
        for offset in 0..<ordered.count {
            let entry = ordered[((start - offset) % ordered.count + ordered.count) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.messages.contains(where: \.starred) {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }
}

/// 有附件的分支之间跳转（Slack 文件浏览按来源巡视的
/// 同款思路，用在跳转上）：截图和日志散在几个项目、
/// 几个分支时，附件一览只列当前分支的、全局搜索搜文
/// 件名还要敲字；按项目顺序、项目内侧边栏顺序（置顶
/// 在前）从当前分支往后/往前找下一个有附件的，找不
/// 到绕回开头/末尾。已归档分支不算（侧边栏收在已归
/// 档里），当前分支本身不算（正在看的这支有附件也不
/// 原地打转）。空附件数组不算，和下一条带附件的消息
/// 同一口径。纯函数，方便测试。
enum AttachmentJump {
    static func nextAttachment(projects: [RelayProject],
                               currentProjectID: UUID?,
                               currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 + 1 } ?? 0
        for offset in 0..<ordered.count {
            let entry = ordered[(start + offset) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.messages.contains { !($0.attachments ?? []).isEmpty } {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }

    static func previousAttachment(projects: [RelayProject],
                                   currentProjectID: UUID?,
                                   currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 - 1 } ?? ordered.count - 1
        for offset in 0..<ordered.count {
            let entry = ordered[((start - offset) % ordered.count + ordered.count) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.messages.contains { !($0.attachments ?? []).isEmpty } {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }
}

/// 有超期待确认卡的分支之间跳转（Linear / Todoist 逾期
/// 任务巡视的同款思路，用在跳转上）：卡放超过一天多半
/// 是被漏了，待处理总览只看超期还要逐张点开，侧边栏
/// 超期天数要挨个项目翻；按项目顺序、项目内侧边栏顺
/// 序（置顶在前）从当前分支往后/往前找下一个有超期
/// 卡等着审的接收分支，找不到绕回开头/末尾。已归档
/// 分支不算（侧边栏收在已归档里），当前分支本身不算
/// （正在看的这支有超期卡也不原地打转）。超期口径和
/// 卡片行警告色同一条线（CardOverdue）。纯函数，方便
/// 测试。
enum OverdueJump {
    /// 有超期待确认卡指向的分支 id 集合：只算待确认且
    /// 放超过一天的卡，刚派的、已送达的不算。
    static func overdueRoleIDs(in project: RelayProject, now: Date = Date()) -> Set<UUID> {
        Set(CardOverdue.overdue(cards: project.cards, now: now).map(\.target))
    }

    static func nextOverdue(projects: [RelayProject], now: Date = Date(),
                            currentProjectID: UUID?,
                            currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        var overdue: [UUID: Set<UUID>] = [:]
        for project in projects { overdue[project.id] = overdueRoleIDs(in: project, now: now) }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 + 1 } ?? 0
        for offset in 0..<ordered.count {
            let entry = ordered[(start + offset) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if overdue[entry.projectID]?.contains(entry.role.id) == true {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }

    static func previousOverdue(projects: [RelayProject], now: Date = Date(),
                                currentProjectID: UUID?,
                                currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        var overdue: [UUID: Set<UUID>] = [:]
        for project in projects { overdue[project.id] = overdueRoleIDs(in: project, now: now) }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 - 1 } ?? ordered.count - 1
        for offset in 0..<ordered.count {
            let entry = ordered[((start - offset) % ordered.count + ordered.count) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if overdue[entry.projectID]?.contains(entry.role.id) == true {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }
}

/// 上下跳有备注待确认卡的分支（Linear 私人备注巡视的
/// 思路）：审卡时写下的顾虑散在几个项目、几个分支
/// 里时，挨个落到有备注卡的接收分支上连上下文一起
/// 处理，不用开待处理总览只看有备注再逐张点。只算
/// 待确认且备注不是空白的卡，落点是接收分支；已归
/// 档分支不参与摊平顺序，当前分支不原地打转。
enum NotedJump {
    /// 有备注待确认卡指向的分支 id 集合。
    static func notedRoleIDs(in project: RelayProject) -> Set<UUID> {
        Set(project.cards.filter {
            $0.status == .pending && !$0.note.trimmed.isEmpty
        }.map(\.target))
    }

    static func nextNoted(projects: [RelayProject],
                          currentProjectID: UUID?,
                          currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        var noted: [UUID: Set<UUID>] = [:]
        for project in projects { noted[project.id] = notedRoleIDs(in: project) }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 + 1 } ?? 0
        for offset in 0..<ordered.count {
            let entry = ordered[(start + offset) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if noted[entry.projectID]?.contains(entry.role.id) == true {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }

    static func previousNoted(projects: [RelayProject],
                              currentProjectID: UUID?,
                              currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        var noted: [UUID: Set<UUID>] = [:]
        for project in projects { noted[project.id] = notedRoleIDs(in: project) }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 - 1 } ?? ordered.count - 1
        for offset in 0..<ordered.count {
            let entry = ordered[((start - offset) % ordered.count + ordered.count) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if noted[entry.projectID]?.contains(entry.role.id) == true {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }
}

/// 跳验收未完成卡的分支（Linear / GitHub 任务清单未
/// 完成项巡视的思路）：验收没勾完的卡散在几个项
/// 目、几个分支里时，挨个落到有未完成卡的接收分支
/// 上连上下文一起处理，不用开待处理总览只看验收未
/// 完成再逐张点。只算待确认且验收没勾完的卡（没写
/// 验收、全勾完的不算），落点是接收分支；已归档分
/// 支不参与摊平顺序，当前分支不原地打转。
enum UncheckedJump {
    /// 验收未完成待确认卡指向的分支 id 集合。
    static func uncheckedRoleIDs(in project: RelayProject) -> Set<UUID> {
        Set(project.cards.filter {
            $0.status == .pending
                && AcceptanceChecklist.hasUnchecked(acceptance: $0.acceptance,
                                                    checked: Set($0.checkedAcceptance))
        }.map(\.target))
    }

    static func nextUnchecked(projects: [RelayProject],
                              currentProjectID: UUID?,
                              currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        var unchecked: [UUID: Set<UUID>] = [:]
        for project in projects { unchecked[project.id] = uncheckedRoleIDs(in: project) }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 + 1 } ?? 0
        for offset in 0..<ordered.count {
            let entry = ordered[(start + offset) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if unchecked[entry.projectID]?.contains(entry.role.id) == true {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }

    static func previousUnchecked(projects: [RelayProject],
                                  currentProjectID: UUID?,
                                  currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        var unchecked: [UUID: Set<UUID>] = [:]
        for project in projects { unchecked[project.id] = uncheckedRoleIDs(in: project) }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 - 1 } ?? ordered.count - 1
        for offset in 0..<ordered.count {
            let entry = ordered[((start - offset) % ordered.count + ordered.count) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if unchecked[entry.projectID]?.contains(entry.role.id) == true {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }
}

/// 跳有附件待确认卡的分支（Slack 搜索按内容类型筛的
/// 思路，用在跳转上）：跟着截图或文件一起派的卡散在
/// 几个项目、几个分支里时，挨个落到有附件卡的接收
/// 分支上连上下文一起处理，不用开待处理总览只看有
/// 附件再逐张点。只算待确认且真的带了附件的卡（附
/// 件空数组不算），落点是接收分支；已归档分支不参
/// 与摊平顺序，当前分支不原地打转。纯函数，方便测
/// 试。
enum AttachmentPendingJump {
    /// 有附件待确认卡指向的分支 id 集合。
    static func attachmentPendingRoleIDs(in project: RelayProject) -> Set<UUID> {
        Set(project.cards.filter {
            $0.status == .pending && !($0.attachments ?? []).isEmpty
        }.map(\.target))
    }

    static func nextAttachmentPending(projects: [RelayProject],
                                      currentProjectID: UUID?,
                                      currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        var pending: [UUID: Set<UUID>] = [:]
        for project in projects { pending[project.id] = attachmentPendingRoleIDs(in: project) }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 + 1 } ?? 0
        for offset in 0..<ordered.count {
            let entry = ordered[(start + offset) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if pending[entry.projectID]?.contains(entry.role.id) == true {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }

    static func previousAttachmentPending(projects: [RelayProject],
                                          currentProjectID: UUID?,
                                          currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        var pending: [UUID: Set<UUID>] = [:]
        for project in projects { pending[project.id] = attachmentPendingRoleIDs(in: project) }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 - 1 } ?? ordered.count - 1
        for offset in 0..<ordered.count {
            let entry = ordered[((start - offset) % ordered.count + ordered.count) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if pending[entry.projectID]?.contains(entry.role.id) == true {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }
}

/// 跳置顶分支（Slack 钉选频道巡视的思路）：置顶就是
/// 标了「这几支最重要」，但之前只能 ⌘K 只看置顶再敲
/// 字选；现在挨个落到各项目置顶的分支上巡视，不用
/// 记名字。已归档分支不参与摊平顺序，当前分支不原
/// 地打转。纯函数，方便测试。
enum PinnedJump {
    static func nextPinned(projects: [RelayProject],
                           currentProjectID: UUID?,
                           currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 + 1 } ?? 0
        for offset in 0..<ordered.count {
            let entry = ordered[(start + offset) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.pinned {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }

    static func previousPinned(projects: [RelayProject],
                               currentProjectID: UUID?,
                               currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 - 1 } ?? ordered.count - 1
        for offset in 0..<ordered.count {
            let entry = ordered[((start - offset) % ordered.count + ordered.count) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.pinned {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }
}

/// 跳已归档分支（Slack / Linear 归档巡视的思路）：
/// 做完收起来的分支散在几个项目里时，之前只能
/// ⌘K 只看已归档再敲字选、或在侧边栏已归档里
/// 翻；现在挨个落到各项目已归档的分支上巡视，
/// 看完决定恢复还是删掉。摊平顺序把已归档也算
/// 进来（项目顺序、项目内侧边栏顺序置顶在前），
/// 当前分支不原地打转。纯函数，方便测试。
enum ArchivedJump {
    /// 全部项目摊平、已归档也算进来的顺序：跳已
    /// 归档专用，和 UnreadJump.ordered 只算没归
    /// 档的不同。
    static func orderedIncludingArchived(projects: [RelayProject]) -> [(projectID: UUID, role: RelayRole)] {
        projects.flatMap { project in
            RoleOrdering.sorted(project.roles)
                .map { (projectID: project.id, role: $0) }
        }
    }

    static func nextArchived(projects: [RelayProject],
                             currentProjectID: UUID?,
                             currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = orderedIncludingArchived(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 + 1 } ?? 0
        for offset in 0..<ordered.count {
            let entry = ordered[(start + offset) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.archived {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }

    static func previousArchived(projects: [RelayProject],
                                 currentProjectID: UUID?,
                                 currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = orderedIncludingArchived(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 - 1 } ?? ordered.count - 1
        for offset in 0..<ordered.count {
            let entry = ordered[((start - offset) % ordered.count + ordered.count) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.archived {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }
}

/// 跳有分支备注的分支（Linear / Notion 分支说明巡
/// 视的思路）：备注写了「这支负责什么」，但之前只
/// 能 ⌘K 按备注过滤再敲字选；现在挨个落到各项目
/// 写了备注的分支上巡视，顺手把过时的备注改掉。
/// 备注只有空白不算，已归档分支不参与摊平顺序，
/// 当前分支不原地打转。纯函数，方便测试。
enum BranchNoteJump {
    static func nextBranchNote(projects: [RelayProject],
                               currentProjectID: UUID?,
                               currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 + 1 } ?? 0
        for offset in 0..<ordered.count {
            let entry = ordered[(start + offset) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if !entry.role.note.trimmed.isEmpty {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }

    static func previousBranchNote(projects: [RelayProject],
                                   currentProjectID: UUID?,
                                   currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 - 1 } ?? ordered.count - 1
        for offset in 0..<ordered.count {
            let entry = ordered[((start - offset) % ordered.count + ordered.count) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if !entry.role.note.trimmed.isEmpty {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }
}

/// 跳有已中止消息的分支（GitHub Actions 失败运行巡
/// 视的思路）：中止过的轮次多半还欠一个交代，之
/// 前只能在对话里 ⌘⇧= 一条一条跳已中止消息、或
/// 全局搜索只看已中止逐条点；现在挨个落到各项目
/// 有已中止消息的分支上巡视，决定重新生成还是就
/// 这么算了。已归档分支不参与摊平顺序，当前分支
/// 不原地打转。纯函数，方便测试。
enum CancelledJump {
    static func nextCancelled(projects: [RelayProject],
                              currentProjectID: UUID?,
                              currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 + 1 } ?? 0
        for offset in 0..<ordered.count {
            let entry = ordered[(start + offset) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.messages.contains(where: \.cancelled) {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }

    static func previousCancelled(projects: [RelayProject],
                                  currentProjectID: UUID?,
                                  currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 - 1 } ?? ordered.count - 1
        for offset in 0..<ordered.count {
            let entry = ordered[((start - offset) % ordered.count + ordered.count) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.messages.contains(where: \.cancelled) {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }
}

/// 跳已绑会话的分支（Slack 已连外部频道的巡视思
/// 路）：绑了 Codex / Claude 原生会话的分支散在
/// 几个项目里时，之前只能挨个点开看分支设置里绑
/// 没绑；现在挨个落到各项目已绑会话的分支上巡
/// 视，确认绑的还是想要的那段对话。会话 ID 只有
/// 空白不算绑上，已归档分支不参与摊平顺序，当前
/// 分支不原地打转。纯函数，方便测试。
enum BoundSessionJump {
    static func nextBoundSession(projects: [RelayProject],
                                 currentProjectID: UUID?,
                                 currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 + 1 } ?? 0
        for offset in 0..<ordered.count {
            let entry = ordered[(start + offset) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.sessionID?.trimmed.isEmpty == false {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }

    static func previousBoundSession(projects: [RelayProject],
                                     currentProjectID: UUID?,
                                     currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 - 1 } ?? ordered.count - 1
        for offset in 0..<ordered.count {
            let entry = ordered[((start - offset) % ordered.count + ordered.count) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.sessionID?.trimmed.isEmpty == false {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }
}

/// 跳有排队消息的分支（Slack 待发队列巡视的思
/// 路）：几支分支都排了等着发的口令时，之前只能
/// 挨个点开看输入框上方的排队条；现在挨个落到各
/// 项目排了消息的分支上巡视，决定撤回还是调序。
/// 排队只记内存、按分支 id 传进来，已归档分支不
/// 参与摊平顺序，当前分支不原地打转。纯函数，
/// 方便测试。
enum QueuedJump {
    static func nextQueued(projects: [RelayProject],
                           queuedRoleIDs: Set<UUID>,
                           currentProjectID: UUID?,
                           currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 + 1 } ?? 0
        for offset in 0..<ordered.count {
            let entry = ordered[(start + offset) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if queuedRoleIDs.contains(entry.role.id) {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }

    static func previousQueued(projects: [RelayProject],
                               queuedRoleIDs: Set<UUID>,
                               currentProjectID: UUID?,
                               currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 - 1 } ?? ordered.count - 1
        for offset in 0..<ordered.count {
            let entry = ordered[((start - offset) % ordered.count + ordered.count) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if queuedRoleIDs.contains(entry.role.id) {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }
}

/// 跳最近一轮失败的分支（GitHub Actions 失败运行巡视的
/// 思路）：几支分支最近一轮跑挂了时，失败横幅只在点开
/// 那支时看得到，通知也只报一次；现在挨个落到各项目
/// 最近一轮失败的分支上巡视，决定重新生成还是改口令。
/// 只认最近一轮的结果：失败后又跑成功的不算，已中止
/// 不算失败（⌃⌥⌘S 跳有已中止消息的分支）。已归档
/// 分支不参与摊平顺序，当前分支不原地打转。纯函数，
/// 方便测试。
enum FailedTurnJump {
    static func nextFailedTurn(projects: [RelayProject],
                               currentProjectID: UUID?,
                               currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 + 1 } ?? 0
        for offset in 0..<ordered.count {
            let entry = ordered[(start + offset) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.recentTurns.last?.outcome == .failed {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }

    static func previousFailedTurn(projects: [RelayProject],
                                   currentProjectID: UUID?,
                                   currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 - 1 } ?? ordered.count - 1
        for offset in 0..<ordered.count {
            let entry = ordered[((start - offset) % ordered.count + ordered.count) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.recentTurns.last?.outcome == .failed {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }
}

/// 跳子需求分支（Linear 子任务巡视的思路）：子需求
/// 分支散在几个项目里时，之前只能挨个项目翻侧边栏
/// 找那一行；现在挨个落到各项目的子需求分支上巡
/// 视，看子 PRD 讨论到哪了、要不要合并回主业务。
/// 已归档分支不参与摊平顺序，当前分支不原地打转。
/// 纯函数，方便测试。
enum RequirementJump {
    static func nextRequirement(projects: [RelayProject],
                                currentProjectID: UUID?,
                                currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 + 1 } ?? 0
        for offset in 0..<ordered.count {
            let entry = ordered[(start + offset) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.kind == .requirement {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }

    static func previousRequirement(projects: [RelayProject],
                                    currentProjectID: UUID?,
                                    currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 - 1 } ?? ordered.count - 1
        for offset in 0..<ordered.count {
            let entry = ordered[((start - offset) % ordered.count + ordered.count) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.kind == .requirement {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }
}

/// 跳空对话分支（Slack 空频道清理巡视的思路）：新
/// 建了没开聊、或清过对话的分支散在几个项目里时，
/// 之前只能挨个点开看是不是空的；现在挨个落到各项
/// 目的空对话分支上巡视，决定开场还是归档删掉。已
/// 归档分支不参与摊平顺序，当前分支不原地打转。
/// 纯函数，方便测试。
enum EmptyConversationJump {
    static func nextEmptyConversation(projects: [RelayProject],
                                      currentProjectID: UUID?,
                                      currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 + 1 } ?? 0
        for offset in 0..<ordered.count {
            let entry = ordered[(start + offset) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.messages.isEmpty {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }

    static func previousEmptyConversation(projects: [RelayProject],
                                          currentProjectID: UUID?,
                                          currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 - 1 } ?? ordered.count - 1
        for offset in 0..<ordered.count {
            let entry = ordered[((start - offset) % ordered.count + ordered.count) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.messages.isEmpty {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }
}

/// 跳开发分支（Linear 按角色巡视的思路）：几个
/// 项目各有一支开发分支时，之前只能挨个项目翻侧
/// 边栏找那一行；现在挨个落到各项目的开发分支上
/// 巡视。已归档分支不参与摊平顺序，当前分支不原
/// 地打转。纯函数，方便测试。
enum DeveloperJump {
    static func nextDeveloper(projects: [RelayProject],
                       currentProjectID: UUID?,
                       currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 + 1 } ?? 0
        for offset in 0..<ordered.count {
            let entry = ordered[(start + offset) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.kind == .developer {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }

    static func previousDeveloper(projects: [RelayProject],
                       currentProjectID: UUID?,
                       currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 - 1 } ?? ordered.count - 1
        for offset in 0..<ordered.count {
            let entry = ordered[((start - offset) % ordered.count + ordered.count) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.kind == .developer {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }
}

/// 跳测试分支（Linear 按角色巡视的思路）：几个
/// 项目各有一支测试分支时，之前只能挨个项目翻侧
/// 边栏找那一行；现在挨个落到各项目的测试分支上
/// 巡视。已归档分支不参与摊平顺序，当前分支不原
/// 地打转。纯函数，方便测试。
enum TesterJump {
    static func nextTester(projects: [RelayProject],
                       currentProjectID: UUID?,
                       currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 + 1 } ?? 0
        for offset in 0..<ordered.count {
            let entry = ordered[(start + offset) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.kind == .tester {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }

    static func previousTester(projects: [RelayProject],
                       currentProjectID: UUID?,
                       currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 - 1 } ?? ordered.count - 1
        for offset in 0..<ordered.count {
            let entry = ordered[((start - offset) % ordered.count + ordered.count) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.kind == .tester {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }
}

/// 下一个主业务分支（Linear 按角色巡视的思路，主业务是各项目的派单中枢）：已归档分支不参与摊平顺序，当前分支不原地打转。纯函数，方便测试。
enum BusinessJump {
    static func nextBusiness(projects: [RelayProject],
                       currentProjectID: UUID?,
                       currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 + 1 } ?? 0
        for offset in 0..<ordered.count {
            let entry = ordered[(start + offset) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.kind == .business {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }
    static func previousBusiness(projects: [RelayProject],
                       currentProjectID: UUID?,
                       currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 - 1 } ?? ordered.count - 1
        for offset in 0..<ordered.count {
            let entry = ordered[((start - offset) % ordered.count + ordered.count) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.kind == .business {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }
}

/// 下一个改 Bug 分支（Linear 按角色巡视的思路，改 Bug 是五种角色里最后一个没巡视入口的）：已归档分支不参与摊平顺序，当前分支不原地打转。纯函数，方便测试。
enum FixerJump {
    static func nextFixer(projects: [RelayProject],
                       currentProjectID: UUID?,
                       currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 + 1 } ?? 0
        for offset in 0..<ordered.count {
            let entry = ordered[(start + offset) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.kind == .fixer {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }
    static func previousFixer(projects: [RelayProject],
                       currentProjectID: UUID?,
                       currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 - 1 } ?? ordered.count - 1
        for offset in 0..<ordered.count {
            let entry = ordered[((start - offset) % ordered.count + ordered.count) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.kind == .fixer {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }
}

/// 下一个 Claude 分支（Slack 按来源巡视的思路，用 Claude 的分支散在几个项目里时挨个落过去确认会话与模型）：已归档分支不参与摊平顺序，当前分支不原地打转。纯函数，方便测试。
enum ClaudeJump {
    static func nextClaude(projects: [RelayProject],
                       currentProjectID: UUID?,
                       currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 + 1 } ?? 0
        for offset in 0..<ordered.count {
            let entry = ordered[(start + offset) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.provider == .claude {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }
    static func previousClaude(projects: [RelayProject],
                       currentProjectID: UUID?,
                       currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 - 1 } ?? ordered.count - 1
        for offset in 0..<ordered.count {
            let entry = ordered[((start - offset) % ordered.count + ordered.count) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.provider == .claude {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }
}

/// 下一个 Codex 分支（Slack 按来源巡视的思路，用 Codex 的分支散在几个项目里时挨个落过去确认会话与模型）：已归档分支不参与摊平顺序，当前分支不原地打转。纯函数，方便测试。
enum CodexJump {
    static func nextCodex(projects: [RelayProject],
                       currentProjectID: UUID?,
                       currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 + 1 } ?? 0
        for offset in 0..<ordered.count {
            let entry = ordered[(start + offset) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.provider == .codex {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }
    static func previousCodex(projects: [RelayProject],
                       currentProjectID: UUID?,
                       currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 - 1 } ?? ordered.count - 1
        for offset in 0..<ordered.count {
            let entry = ordered[((start - offset) % ordered.count + ordered.count) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.provider == .codex {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }
}

/// 下一个自配模型分支（Slack 按来源巡视的思路，用自配模型的分支散在几个项目里时挨个落过去确认接入与模型）：已归档分支不参与摊平顺序，当前分支不原地打转。纯函数，方便测试。
enum CompatibleJump {
    static func nextCompatible(projects: [RelayProject],
                       currentProjectID: UUID?,
                       currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 + 1 } ?? 0
        for offset in 0..<ordered.count {
            let entry = ordered[(start + offset) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.provider == .compatible {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }
    static func previousCompatible(projects: [RelayProject],
                       currentProjectID: UUID?,
                       currentRoleID: UUID?) -> (projectID: UUID, roleID: UUID)? {
        let ordered = UnreadJump.ordered(projects: projects)
        guard !ordered.isEmpty else { return nil }
        let start = ordered.firstIndex {
            $0.projectID == currentProjectID && $0.role.id == currentRoleID
        }.map { $0 - 1 } ?? ordered.count - 1
        for offset in 0..<ordered.count {
            let entry = ordered[((start - offset) % ordered.count + ordered.count) % ordered.count]
            if entry.projectID == currentProjectID && entry.role.id == currentRoleID { continue }
            if entry.role.provider == .compatible {
                return (projectID: entry.projectID, roleID: entry.role.id)
            }
        }
        return nil
    }
}
