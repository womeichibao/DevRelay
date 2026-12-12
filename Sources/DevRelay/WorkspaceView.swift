import AppKit
import SwiftUI
import UniformTypeIdentifiers

private enum WorkspaceSheet: Identifiable {
    case project
    case projectSettings(RelayProject)
    case role
    case models
    case settings(RelayRole)
    case sessions(RelayRole)
    case draft(RelayCard)
    case review(UUID)

    var id: String {
        switch self {
        case .project: "project"
        case .projectSettings(let project): "project-\(project.id)"
        case .role: "role"
        case .models: "models"
        case .settings(let role): "settings-\(role.id)"
        case .sessions(let role): "sessions-\(role.id)"
        case .draft(let card): "draft-\(card.id)"
        case .review(let id): "review-\(id)"
        }
    }
}

struct WorkspaceView: View {
    let store: RelayStore
    @State private var sheet: WorkspaceSheet?
    @State private var showArchive = false
    // 侧边栏分支搜索（Slack / Discord 的侧边栏过滤）：分支多了敲几个字就筛出来，
    // 不用在列表里一眼一眼找，也不用每次都开 ⌘K。
    @State private var roleQuery = ""
    // 各分支输入框的草稿：切分支不丢字，回来继续写；清空发送后对应草稿也清空。
    @State private var composerDrafts: [UUID: String] = [:]
    // 删除分支前的二次确认（侧边栏右键或 ⌘⇧⌫）：删了就没了，先弹确认框。
    @State private var confirmDeleteRole: UUID?
    // 删除项目前的二次确认（⌘⌥⌫）：和删分支共用一张确认框，
    // 标题、按钮和文案按删的是哪个走。
    @State private var confirmDeleteProject: UUID?
    // 清理已完成交接卡前的二次确认（⌘⌥Z）：和删分支、删项目
    // 共用一张确认框，标题、按钮和文案按要做的是哪个走。
    @State private var confirmClearFinishedProject: UUID?
    // 清空当前分支轮次记录前的二次确认（⌘⇧0）：和删分支、
    // 删项目、清理已完成共用一张确认框。
    @State private var confirmClearTurnsRole: UUID?
    // 复制工作目录路径后的“已复制”提示：两秒后恢复，避免一直停在已复制上。
    @State private var copiedDirectory = false
    // 当前项目目录的 Git 分支：切项目或改目录时重新读 .git/HEAD，不是仓库就不显示。
    @State private var gitBranch: String?
    // 当前项目的工作目录还在不在：和 Git 分支同一时机查，目录被移动或
    // 删掉时侧边栏先警告，不用等发送轮次时才报错。
    @State private var directoryMissing = false
    // 侧边栏拖拽排序（Slack / Linear 的拖拽）：拖着的分支半透明，
    // 拖到哪个分支上面时那行顶上画一条暖橙线，松手就排过去。
    @State private var draggingRoleID: UUID?
    @State private var dropTargetRoleID: UUID?
    // 侧边栏宽度（VS Code / Finder 的分隔线拖拽思路）：拖拽中的偏移
    // 只记手势里，松手才写进 sidebarWidth 并存盘，拖的过程中按
    // 起始宽度加偏移实时算显示宽度。
    @State private var sidebarWidth = SidebarWidth.load()
    @State private var sidebarHovering = false
    @GestureState private var sidebarDragOffset: CGFloat = 0
    // 交接面板宽度（VS Code / Finder 的分隔线拖拽思路）：和侧边栏
    // 同一条线，拖的过程中只改显示宽度，松手才写盘。面板在右边，
    // 往左拖是变宽，偏移要反着算。
    @State private var handoffPaneWidth = HandoffPaneWidth.load()
    @State private var handoffPaneHovering = false
    @GestureState private var handoffPaneDragOffset: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // body 链太长编译器类型推断超时（第十七轮新增的 onChange 后报
    // unable to type-check in reasonable time）：把主内容抽成单独的
    // workspaceContent，body 只留 sheet / onChange / alert 一层。
    private var workspaceContent: some View {
        HStack(spacing: 0) {
            if store.showSidebar {
                sidebar.frame(width: displayedSidebarWidth)
                    .task(id: store.project?.directory) {
                        gitBranch = store.project.flatMap { GitBranch.current(in: $0.directory) }
                        directoryMissing = store.project.map { !ProjectDirectory.exists($0.directory) } ?? false
                    }
                sidebarResizeHandle
            }
            if let project = store.project {
                ZStack {
                    if let role = store.role {
                        ConversationView(
                            store: store,
                            project: project,
                            role: role,
                            prompt: Binding(
                                get: { composerDrafts[role.id] ?? "" },
                                set: { composerDrafts[role.id] = $0 }
                            ),
                            settings: { sheet = .settings(role) },
                            draft: { newDraft(source: role) },
                            openCard: { sheet = .review($0) }
                        )
                        .id(role.id)
                        .transition(reduceMotion ? .identity : .relayRise)
                    } else {
                        ContentUnavailableView("选择一个对话分支", systemImage: "sidebar.left")
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .animation(reduceMotion ? nil : .easeOut(duration: 0.24), value: store.selectedRoleID)
                // 交接面板可以藏起来：14 英寸屏幕上对话区窄了就把面板收掉，
                // 要审卡时从对话头或“显示”菜单再打开，偏好存在 UserDefaults。
                // 面板宽度也能拖：审长口令时往左拖宽一点，看对话时收窄。
                if store.showHandoffPane {
                    handoffPaneResizeHandle
                    HandoffPane(store: store, project: project, openCard: { sheet = .review($0) }, newCard: {
                        if let role = store.role ?? project.business, !role.archived { newDraft(source: role) }
                    }, canCreate: store.role.map { !$0.archived } ?? (project.business != nil))
                    .frame(width: displayedHandoffPaneWidth)
                }
            } else {
                emptyWorkspace
            }
        }
        .foregroundStyle(RelayPalette.ink)
        .navigationTitle(windowTitle)
        .onAppear { composerDrafts = ComposerDrafts.load() }
        .onChange(of: composerDrafts) { _, drafts in ComposerDrafts.save(drafts) }
        // Dock 徽标（Mail / Messages 的思路）：待确认卡数写在 Dock 图标上，
        // 应用不在前台时也不会漏掉要审的卡；总数变了就跟着更新。
        .onAppear { updateDockBadge() }
        .onChange(of: totalPending) { _, _ in updateDockBadge() }
        // 点了通知横幅后跳到跑完的分支（Slack / Mail 点通知进对话的思路）：
        // 横幅只打开应用等于白点；AppDelegate 把目标写进 UserDefaults，
        // 这里出现时取走、切过去。应用已经开着时，点横幅的当下也走同一条路。
        .onAppear { consumePendingNotificationTarget() }
        .onReceive(NotificationCenter.default.publisher(for: TurnNotification.didReceiveNotification)) { _ in
            consumePendingNotificationTarget()
        }
        // 轮次跑完的 Dock 提醒（Slack / Mail 的后台提醒思路）：上次用时和
        // 失败原因都是轮次结束时才记一条新的，条数变多就是一轮刚跑完；
        // 应用不在前台时 Dock 图标跳一下，免得切出去就忘了回来看。
        .onChange(of: store.lastTurnDuration) { old, new in
            nudgeIfTurnFinished(oldCount: old.count, newCount: new.count,
                                finishedIDs: TurnNotification.finishedIDs(old: old, new: new),
                                outcome: .success)
        }
        .onChange(of: store.lastTurnError) { old, new in
            nudgeIfTurnFinished(oldCount: old.count, newCount: new.count,
                                finishedIDs: TurnNotification.finishedIDs(old: old, new: new),
                                outcome: .failed, errors: new)
        }
        // ⌘⇧⌫ 删除当前分支 / ⌘⌥⌫ 删除当前项目 / ⌘⌥Z 清理
        // 已完成交接卡 / ⌘⇧0 清空轮次记录：菜单经 store 发
        // 请求，这里把当前分支或项目记下来弹确认框，和侧边
        // 栏右键、项目设置、交接面板记录页、分支设置同一张
        // 确认框文案；确认框挂在工作台层，侧边栏和交接面
        // 板藏着时也能弹。四项共用一个
        // onChange 和一张确认框，不拉长修饰链。确认后才
        // 删 / 清，不直接动手。
        .onChange(of: [store.deleteCurrentRoleRequest,
                       store.deleteCurrentProjectRequest,
                       store.clearFinishedCardsRequest,
                       store.clearCurrentTurnHistoryRequest]) { old, new in
            if new[0] != old[0] {
                if let role = store.role { confirmDeleteRole = role.id }
            } else if new[1] != old[1] {
                confirmDeleteProject = store.project?.id
            } else if new[2] != old[2] {
                confirmClearFinishedProject = store.project?.id
            } else if new[3] != old[3] {
                confirmClearTurnsRole = store.role?.id
            }
        }
        .confirmationDialog(
            confirmClearTurnsRole != nil
                ? LocalizedStringKey("清空轮次耗时统计和最近轮次记录？")
                : confirmClearFinishedProject != nil
                ? LocalizedStringKey("清理已完成的交接卡？")
                : confirmDeleteProject != nil
                ? LocalizedStringKey("删除这个项目？")
                : LocalizedStringKey("删除这个对话分支？"),
            isPresented: Binding(
                get: { confirmDeleteRole != nil || confirmDeleteProject != nil
                    || confirmClearFinishedProject != nil || confirmClearTurnsRole != nil },
                set: { if !$0 {
                    confirmDeleteRole = nil
                    confirmDeleteProject = nil
                    confirmClearFinishedProject = nil
                    confirmClearTurnsRole = nil
                } }
            )) {
            if let id = confirmClearTurnsRole {
                Button("清空记录", role: .destructive) {
                    store.clearTurnHistory(for: id)
                    confirmClearTurnsRole = nil
                }
            } else if let id = confirmClearFinishedProject {
                Button("清理 \(store.finishedCardCount) 张", role: .destructive) {
                    _ = store.clearFinishedCards(in: id)
                    confirmClearFinishedProject = nil
                }
            } else if confirmDeleteProject != nil {
                Button("删除项目", role: .destructive) {
                    if let id = confirmDeleteProject { _ = store.deleteProject(id) }
                    confirmDeleteProject = nil
                }
            } else {
                Button("删除分支", role: .destructive) {
                    if let id = confirmDeleteRole { _ = store.deleteRole(id) }
                    confirmDeleteRole = nil
                }
            }
            Button("取消", role: .cancel) {
                confirmDeleteRole = nil
                confirmDeleteProject = nil
                confirmClearFinishedProject = nil
                confirmClearTurnsRole = nil
            }
        } message: {
            if let id = confirmClearTurnsRole,
               let role = store.project?.role(id) {
                Text("会清空「\(role.name)」的轮次耗时统计和最近 10 轮的记录，之后跑的新轮次照常记。")
            } else if confirmClearFinishedProject != nil {
                Text("会删掉本项目 \(store.finishedCardCount) 张已回传和已撤销的交接卡，待处理和等待回传的不动。删了不能恢复，想留记录先导出全部交接记录。")
            } else if let id = confirmDeleteProject,
               let project = store.data.projects.first(where: { $0.id == id }) {
                Text(ProjectDelete.message(for: project))
            } else if let id = confirmDeleteRole, let role = store.project?.role(id) {
                Text("会删除「\(role.name)」的全部消息（共 \(role.messages.count) 条），并撤销它名下未完成的交接。已送达/已回传的记录会保留。")
            } else if confirmDeleteProject != nil {
                Text("会删除这个项目的全部分支、对话和交接记录。")
            } else {
                Text("会删除这个分支的全部消息，并撤销它名下未完成的交接。")
            }
        }
    }

    /// 取走点通知时记下的跳转目标，切到那个项目、那个分支；目标里的项目
    /// 或分支已经不在了就不跳，免得跳到一半停在半路。取完目标就清掉，
    /// 下次打开应用不再重复跳。
    private func consumePendingNotificationTarget() {
        guard let target = TurnNotification.takePendingTarget(),
              store.data.projects.contains(where: { $0.id == target.projectID }) else { return }
        store.select(projectID: target.projectID, roleID: target.roleID)
    }

    /// 轮次刚跑完、应用又不在前台时 Dock 图标跳一下，再发一条系统通知横幅；
    /// 只跳一下、只发一条，不一直跳。应用在前台时什么都不做，人正看着。
    private func nudgeIfTurnFinished(oldCount: Int, newCount: Int, finishedIDs: [UUID],
                                     outcome: TurnRecord.Outcome, errors: [UUID: String] = [:]) {
        guard TurnAttention.shouldNudge(oldCount: oldCount, newCount: newCount,
                                        appActive: NSApp.isActive) else { return }
        NSApp.requestUserAttention(.informationalRequest)
        for id in finishedIDs {
            guard let project = store.data.projects.first(where: { $0.roles.contains { $0.id == id } }),
                  let role = project.role(id) else { continue }
            // 成功时把回复首行带进横幅正文（Slack 通知带消息预览的
            // 思路）：扫一眼就知道跑出了什么，不用点进去才知道；
            // 走对话显示同一份正文，交接块不进横幅。
            let summary = outcome == .success
                ? role.messages.last(where: { !$0.isUser }).map {
                    ConversationExport.displayText(for: $0, from: role, in: project)
                }
                : nil
            TurnNotification.post(roleName: role.name, projectName: project.name,
                                  projectID: project.id, roleID: id,
                                  outcome: outcome, error: errors[id],
                                  summary: summary)
        }
    }

    var body: some View {
        workspaceContent
        .sheet(item: $sheet) { action in
            switch action {
            case .project:
                ProjectSettingsSheet(store: store)
            case .projectSettings(let project):
                ProjectSettingsSheet(store: store, project: project)
            case .role:
                CreateRoleSheet(store: store)
            case .models:
                ModelSettingsSheet(store: store)
            case .settings(let role):
                if let project = store.project {
                    RoleSettingsSheet(store: store, project: project, role: role)
                }
            case .sessions(let role):
                // ⌘⌥/ 直接选会话：选完直接落盘，不用再回分支
                // 设置点“保存”；解除绑定同理。会话已被别的
                // 分支绑了时 saveRole 会拦下并弹错。
                SessionPickerSheet(store: store, role: role,
                                   onUnbind: { _ = store.bindSession(nil, for: role.id) }) { choice in
                    _ = store.bindSession(choice.id, for: role.id)
                }
            case .draft(let card):
                if let project = store.project {
                    CardDraftSheet(store: store, project: project, card: card)
                }
            case .review(let id):
                // 逐张审卡：待确认按最老优先排，详情页里直接跳下一张，不用关掉再点。
                let pending = store.project?.awaitingCards().filter { $0.status == .pending } ?? []
                CardReviewSheet(store: store, cardID: id,
                                nextPendingID: CardReview.nextPending(after: id, in: pending),
                                previousPendingID: CardReview.previousPending(before: id, in: pending),
                                pendingRemaining: max(0, pending.count - 1)) { nextID in
                    sheet = .review(nextID)
                }
            }
        }
        .sheet(isPresented: Binding(
            get: { store.showQuickSwitcher },
            set: { store.showQuickSwitcher = $0 }
        )) {
            QuickSwitcherSheet(store: store)
        }
        .sheet(isPresented: Binding(
            get: { store.showShortcuts },
            set: { store.showShortcuts = $0 }
        )) {
            ShortcutsSheet()
        }
        .sheet(isPresented: Binding(
            get: { store.showDiagnostics },
            set: { store.showDiagnostics = $0 }
        )) {
            DiagnosticsSheet()
        }
        .sheet(isPresented: Binding(
            get: { store.showGlobalSearch },
            set: { store.showGlobalSearch = $0 }
        )) {
            GlobalSearchSheet(store: store)
        }
        .sheet(isPresented: Binding(
            get: { store.showPendingOverview },
            set: { store.showPendingOverview = $0 }
        )) {
            PendingOverviewSheet(store: store)
        }
        .sheet(isPresented: Binding(
            get: { store.showStarredOverview },
            set: { store.showStarredOverview = $0 }
        )) {
            StarredOverviewSheet(store: store)
        }
        // 菜单里的“新建项目 / 新建分支”（⇧⌘N / ⌘N）：菜单在 App 层，表单在
        // 工作台层，store 的标志位接一下，打开表单后清掉。
        .onChange(of: store.showNewProject) { _, shown in
            guard shown else { return }
            store.showNewProject = false
            sheet = .project
        }
        .onChange(of: store.showNewRole) { _, shown in
            guard shown else { return }
            store.showNewRole = false
            sheet = .role
        }
        // 菜单里的“模型设置…”：同新建项目/分支，菜单在 App 层，表单在工作台层。
        .onChange(of: store.showModels) { _, shown in
            guard shown else { return }
            store.showModels = false
            sheet = .models
        }
        // ⌘⌥, 当前分支设置 / ⌘⌥⇧, 当前项目设置 / ⌘⌥⇧X
        // 导出整个项目 / ⌘⌥/ 选择会话 / ⌘⌥= 重置面板宽度 /
        // ⌘⌥` 导出当前分支配置：菜单在 App 层，表单、
        // 保存面板和面板宽度状态在工作台层，请求次数变了
        // 就弹对应的表单、走现成的导出或把宽度设回默认，
        // 和侧边栏右键、项目菜单同一张表、同一份内容。
        // 六项共用一个 onChange 按下标分发，不拉长 body
        // 修饰链。
        .onChange(of: [store.showRoleSettingsRequest,
                       store.showProjectSettingsRequest,
                       store.exportProjectRequest,
                       store.showSessionPickerRequest,
                       store.resetPaneWidthsRequest,
                       store.exportRoleConfigRequest]) { old, new in
            if new[0] != old[0] {
                if let role = store.role { sheet = .settings(role) }
            } else if new[1] != old[1] {
                if let project = store.project { sheet = .projectSettings(project) }
            } else if new[2] != old[2] {
                if let project = store.project { exportProject(project) }
            } else if new[3] != old[3] {
                if let role = store.role { sheet = .sessions(role) }
            } else if new[4] != old[4] {
                sidebarWidth = SidebarWidth.default
                handoffPaneWidth = HandoffPaneWidth.default
            } else if new[5] != old[5] {
                if let role = store.role { exportRoleConfig(role) }
            }
        }
        // 全局搜索跳到交接卡：搜索面板关掉后，再把卡片详情页弹出来；
        // 面板还开着时直接弹会被 SwiftUI 拦掉，所以等它关掉再弹。
        .onChange(of: store.showGlobalSearch) { _, shown in
            guard !shown, let id = store.pendingCardJump else { return }
            store.pendingCardJump = nil
            sheet = .review(id)
        }
        // 待处理总览跳到交接卡：同全局搜索，总览面板关掉后，再把卡片详情页弹出来。
        .onChange(of: store.showPendingOverview) { _, shown in
            guard !shown, let id = store.pendingCardJump else { return }
            store.pendingCardJump = nil
            sheet = .review(id)
        }
        // ⌘⇧P 审下一张待确认卡：没有面板开着时 pendingCardJump
        // 一设上就直接弹详情；面板开着时等上面两个 onChange 在
        // 面板关掉后弹，免得两张面板叠在一起被 SwiftUI 拦掉。
        .onChange(of: store.pendingCardJump) { _, id in
            guard let id, !store.showGlobalSearch, !store.showPendingOverview else { return }
            store.pendingCardJump = nil
            sheet = .review(id)
        }
        .alert("操作未完成", isPresented: Binding(
            get: { store.errorMessage != nil },
            set: { if !$0 { store.errorMessage = nil } }
        )) {
            // 复制错误信息（VS Code 错误通知复制的思路）：导出失败、
            // 连接失败这类原因要贴进 issue 或发给同事时，提示框里
            // 直接复制，不用对着弹窗逐字敲；复制完提示框照常关掉。
            Button("复制错误信息") { _ = copyMessageText(store.errorMessage ?? "") }
            Button("好", role: .cancel) { store.errorMessage = nil }
        } message: {
            Text(store.errorMessage ?? "")
        }
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 24) {
            HStack(spacing: 10) {
                Image(systemName: "point.topleft.down.to.point.bottomright.curvepath")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(RelayPalette.paper)
                    .frame(width: 33, height: 33)
                    .background(RelayPalette.ink, in: RoundedRectangle(cornerRadius: 11))
                    .accessibilityHidden(true)
                Text("DevRelay")
                    .font(.system(size: 20, weight: .semibold))
                    .tracking(-0.5)
            }

            VStack(alignment: .leading, spacing: 7) {
                sidebarSection("项目", action: "添加项目") { sheet = .project }
                if !store.data.projects.isEmpty {
                    Menu {
                        // 最近打开的项目放顶部（Raycast / Linear 的最近使用思路）：
                        // 刚用过的项目不用在菜单里翻，直接点一下。
                        let recents = RecentProjects.recentItems(store.data.projects, ids: RecentProjects.load())
                        if !recents.isEmpty {
                            Section("最近") {
                                ForEach(recents) { project in projectMenuButton(project) }
                            }
                            Divider()
                        }
                        ForEach(store.data.projects) { project in projectMenuButton(project) }
                        if let project = store.project {
                            Divider()
                            // 项目快捷操作（VS Code / Finder 的右键思路）：项目目录是
                            // 每天都要打开的地方，不用先开 Finder 再一层层点进去。
                            Button("在 Finder 中打开") {
                                NSWorkspace.shared.open(URL(fileURLWithPath: project.directory))
                            }
                            .disabled(project.directory.isEmpty)
                            // 在终端中打开（VS Code / Finder 的右键思路）：项目目录是每天都要
                            // 进去跑命令的地方，直接在终端开一个窗口，不用先开终端再 cd。
                            Button("在终端中打开") {
                                _ = NSWorkspace.shared.open(
                                    [URL(fileURLWithPath: project.directory)],
                                    withAppBundleIdentifier: "com.apple.Terminal",
                                    options: [], additionalEventParamDescriptor: nil,
                                    launchIdentifiers: nil)
                            }
                            .disabled(project.directory.isEmpty)
                            Button(copiedDirectory ? "已复制工作目录路径" : "复制工作目录路径") {
                                copiedDirectory = copyMessageText(project.directory)
                            }
                            .disabled(project.directory.isEmpty)
                            // 复制项目名（Finder / VS Code 复制名称的思路）：
                            // 写周报、建同名目录时不用对着菜单一个字一个字敲。
                            Button("复制项目名") { _ = copyMessageText(project.name) }
                            // 复制项目备注（Notion 复制页面说明的思路，
                            // 和复制项目名同一条线）：备注里写着这个
                            // 项目是干嘛的，贴进周报或交接文档不用
                            // 先进项目设置对着文本框选；没写备注时
                            // 不给这一项。
                            if !project.note.trimmed.isEmpty {
                                Button("复制项目备注") { _ = copyMessageText(project.note.trimmed) }
                            }
                            // 复制 Git 分支名（VS Code 状态栏点分支名的
                            // 思路，和复制项目名同一条线）：侧边栏已经
                            // 显示当前分支，写提交信息、提 PR、贴进
                            // 任务卡时不用对着那行字一个字一个字敲；
                            // 没读到分支（不是 Git 仓库）时不给这一项，
                            // 菜单点完即关、没有已复制反馈，和复制
                            // 项目名同一口径。
                            if let gitBranch {
                                Button("复制 Git 分支名") { _ = copyMessageText(gitBranch) }
                            }
                            // 导出整个项目（Notion 的导出整个工作区思路）：全部支的对话
                            // 写进一个 Markdown 文件，归档留底或发给别人看，不用一个
                            // 分支一个分支导；数据备份是 JSON、只给恢复用。
                            Button("导出整个项目为 Markdown…") { exportProject(project) }
                            // 复制整个项目（Notion 复制整个工作区的思路，
                            // 和第六十一轮各面板复制当前筛选同一条线）：
                            // 整份贴进周报或复盘只要剪贴板，不用先走
                            // 保存面板存文件再打开抄；复制的就是导出
                            // 的同一份 Markdown，菜单点完即关、没有
                            // 已复制反馈，和复制项目名同一口径。
                            Button("复制整个项目为 Markdown") {
                                _ = copyMessageText(
                                    ConversationExport.projectMarkdown(project: project))
                            }
                            Divider()
                            // 项目排序（Linear / Slack 工作区排序的思路）：顺序
                            // 决定菜单列法和 ⌘⌥←/→ 循环走法，天天用的项目
                            // 挪到前面；已经在最前/最后时对应按钮禁用。
                            let projectIndex = store.data.projects.firstIndex { $0.id == project.id } ?? 0
                            Button("项目上移") { store.moveProject(project.id, offset: -1) }
                                .disabled(projectIndex == 0)
                            Button("项目下移") { store.moveProject(project.id, offset: 1) }
                                .disabled(projectIndex >= store.data.projects.count - 1)
                            Divider()
                            Button { sheet = .projectSettings(project) } label: {
                                Label("项目设置…", systemImage: "gearshape")
                            }
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "folder").foregroundStyle(RelayPalette.muted)
                            Text(store.project?.name ?? "选择项目").lineLimit(1)
                            Spacer(minLength: 0)
                        }
                        .font(.system(size: 13, weight: .medium))
                        .padding(.vertical, 5)
                    }
                    .menuStyle(.borderlessButton)
                    .menuIndicator(.visible)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 5)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .relayGlass(in: RoundedRectangle(cornerRadius: 13), interactive: true)
                    .help(store.project?.directory ?? "选择项目")
                    // 项目备注（Linear / Notion 的项目说明）：一句话说明这个项目是干嘛的，
                    // 侧边栏直接显示，项目多了不用点进去才知道它是哪个。
                    if let note = store.project?.note, !note.trimmed.isEmpty {
                        Text(note)
                            .font(.system(size: 11))
                            .foregroundStyle(RelayPalette.muted)
                            .lineLimit(1)
                            .padding(.horizontal, 11)
                    }
                    // 当前 Git 分支（VS Code / Xcode 状态栏的思路）：项目常指着一个
                    // Git worktree，侧边栏直接写分支名，切项目就知道现在在哪个分支上；
                    // 不是 Git 仓库时不显示。
                    if let branch = gitBranch {
                        HStack(spacing: 5) {
                            Image(systemName: "arrow.triangle.branch")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(RelayPalette.muted)
                                .accessibilityHidden(true)
                            Text(branch)
                                .font(.system(size: 11))
                                .foregroundStyle(RelayPalette.muted)
                                .lineLimit(1)
                        }
                        .padding(.horizontal, 11)
                        .accessibilityLabel("当前 Git 分支 \(branch)")
                    }
                    // 工作目录不存在（VS Code 工作区文件夹丢失的思路）：目录
                    // 被移动或删掉时，发送轮次才报错太晚，侧边栏先写一句。
                    if directoryMissing {
                        HStack(spacing: 5) {
                            Image(systemName: "exclamationmark.triangle")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(RelayPalette.warning)
                                .accessibilityHidden(true)
                            Text("工作目录不存在，发送前先在项目设置里改目录")
                                .font(.system(size: 11))
                                .foregroundStyle(RelayPalette.warning)
                        }
                        .padding(.horizontal, 11)
                        .accessibilityLabel("工作目录不存在，发送前先在项目设置里改目录")
                    }
                }
            }

            if let project = store.project {
                VStack(alignment: .leading, spacing: 9) {
                    sidebarSection("对话分支", action: "新建对话分支") { sheet = .role }
                    HStack(spacing: 6) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(RelayPalette.muted)
                            .accessibilityHidden(true)
                        TextField("搜索分支、模型或备注…", text: $roleQuery)
                            .textFieldStyle(.plain)
                            .font(.system(size: 12))
                        if !roleQuery.isEmpty {
                            Button { roleQuery = "" } label: {
                                Label("清空搜索", systemImage: "xmark.circle.fill").labelStyle(.iconOnly)
                            }
                            .buttonStyle(.plain)
                            .foregroundStyle(RelayPalette.muted)
                        }
                    }
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(RelayPalette.pane, in: Capsule())
                    .overlay { Capsule().strokeBorder(RelayPalette.line).allowsHitTesting(false) }
                    // 全部标为已读（Slack / Telegram 的思路）：好几个分支都有未读角标时，
                    // 不用一个一个点开清，一键全清掉；没有未读时不显示，别让侧边栏变吵。
                    if project.roles.contains(where: { $0.unreadCount > 0 }) {
                        HStack {
                            Spacer()
                            Button("全部标为已读") { store.markAllRead() }
                                .buttonStyle(.plain)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(RelayPalette.muted)
                                .help("把本项目所有分支的未读角标一次清掉")
                                .accessibilityLabel("全部标为已读")
                        }
                        .padding(.horizontal, 4)
                        .padding(.top, 2)
                    }
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 4) {
                            // 置顶的分支排在前面（Slack / Linear 的钉选），组内保持原有顺序。
                            let visible = RoleSearch.filter(roles: project.roles.filter { !$0.archived }, query: roleQuery)
                            let visibleArchived = RoleSearch.filter(roles: project.roles.filter(\.archived), query: roleQuery)
                            ForEach(RoleOrdering.sorted(visible)) { role in
                                roleButton(role)
                                    .opacity(draggingRoleID == role.id ? 0.5 : 1)
                                    .overlay(alignment: .top) {
                                        if dropTargetRoleID == role.id {
                                            Rectangle().fill(RelayPalette.accent).frame(height: 2)
                                        }
                                    }
                                    .onDrag {
                                        draggingRoleID = role.id
                                        return NSItemProvider(object: role.id.uuidString as NSString)
                                    }
                                    .onDrop(of: [.text], delegate: RoleDropDelegate(
                                        targetID: role.id,
                                        dropTargetID: $dropTargetRoleID,
                                        draggingID: $draggingRoleID,
                                        move: { dragged, target in store.moveRole(dragged, before: target) }
                                    ))
                            }
                            if visible.isEmpty && visibleArchived.isEmpty && !roleQuery.trimmed.isEmpty {
                                Text("没有匹配的分支")
                                    .font(.system(size: 12))
                                    .foregroundStyle(RelayPalette.muted)
                                    .padding(.horizontal, 4)
                                    .padding(.vertical, 8)
                            }
                            if !visibleArchived.isEmpty {
                                DisclosureGroup("已归档", isExpanded: $showArchive) {
                                    ForEach(visibleArchived) { roleButton($0) }
                                }
                                .font(.system(size: 12, weight: .medium))
                                .padding(.top, 14)
                                .padding(.horizontal, 4)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                    .scrollIndicators(.never)
                }
            }
            Spacer(minLength: 0)
            Divider()
            // 待处理总览（Linear 收件箱 / Slack 未读汇总的思路）：待确认卡分散在
            // 各个项目里，不切项目就看不到；点一下列出全部项目的待确认卡，
            // 角标写总数，应用在后台时 Dock 上也有这个数。
            Button { store.showPendingOverview = true } label: {
                HStack {
                    Label("待处理总览", systemImage: "tray.full")
                        .font(.system(size: 13, weight: .medium))
                    Spacer()
                    if totalPending > 0 {
                        Text("\(totalPending)")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(RelayPalette.paper)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(RelayPalette.accent, in: Capsule())
                            .accessibilityLabel("\(totalPending) 张待确认交接")
                    }
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 9)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(RelayRowStyle())
            .help("查看全部项目的待确认交接 (⌘⇧T)")
            // 收藏一览（Slack Saved Items 的思路）：星标的消息散在各个项目
            // 各个分支里，不用逐个分支开“只看收藏”翻；角标写总数，
            // 颜色用辅助灰——收藏不催人，不和待确认的暖橙抢注意力。
            Button { store.showStarredOverview = true } label: {
                HStack {
                    Label("收藏一览", systemImage: "star")
                        .font(.system(size: 13, weight: .medium))
                    Spacer()
                    if totalStarred > 0 {
                        Text("\(totalStarred)")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(RelayPalette.paper)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(RelayPalette.muted, in: Capsule())
                            .accessibilityLabel("\(totalStarred) 条收藏消息")
                    }
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 9)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(RelayRowStyle())
            .help("查看全部项目的收藏消息 (⌘⇧S)")
            Button { store.showQuickSwitcher = true } label: {
                HStack {
                    Label("快速切换", systemImage: "magnifyingglass")
                        .font(.system(size: 13, weight: .medium))
                    Spacer()
                    Text("⌘K")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(RelayPalette.muted)
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 9)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(RelayRowStyle())
            .help("快速切换分支 (⌘K)")
            Button { sheet = .models } label: {
                Label("模型配置", systemImage: "slider.horizontal.3")
                    .font(.system(size: 13, weight: .medium))
                    .padding(.vertical, 8)
                    .padding(.horizontal, 9)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(RelayRowStyle())
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 20)
        .frame(maxHeight: .infinity, alignment: .topLeading)
        .background(RelayPalette.sidebar)
        .task(id: copiedDirectory) {
            guard copiedDirectory, (try? await Task.sleep(for: .seconds(2))) != nil, !Task.isCancelled else { return }
            copiedDirectory = false
        }
    }

    /// 全部项目待确认卡总数：侧边栏总览按钮旁的角标和 Dock 徽标都用它，
    /// 应用在后台时也能一眼看到有几张卡等着审。
    private var totalPending: Int { PendingOverview.totalPending(in: store.data.projects) }

    private var totalStarred: Int { StarredOverview.totalStarred(in: store.data.projects) }

    /// 窗口标题写当前项目和分支（VS Code 窗口标题写当前文件的思路）：
    /// 标题栏、窗口菜单、调度中心里一眼看出正看的是哪个项目的哪条
    /// 分支，不用切回来看侧边栏；没选项目时退回应用名。
    private var windowTitle: String {
        guard let project = store.project else { return "DevRelay" }
        guard let role = store.role else { return "\(project.name) — DevRelay" }
        return "\(project.name) · \(role.name) — DevRelay"
    }

    /// Dock 徽标（Mail / Messages 的思路）：待确认卡数写在 Dock 图标上，
    /// 应用不在前台时也不会漏掉要审的卡；没有待确认时清掉徽标。
    private func updateDockBadge() {
        NSApp.dockTile.badgeLabel = totalPending > 0 ? "\(totalPending)" : ""
    }

    /// 拖拽中显示的侧边栏宽度：起始宽度加手势偏移，夹在 180 到 320 之间；
    /// 没拖的时候就是存下来的宽度。
    private var displayedSidebarWidth: CGFloat {
        SidebarWidth.clamped(sidebarWidth + sidebarDragOffset)
    }

    /// 侧边栏和对话区之间的拖拽手柄（VS Code / Finder 的分隔线拖拽思路）：
    /// 7 宽的透明热区好抓，中间 1 宽的线就是原来的分隔线，悬停时变暖橙加粗；
    /// 拖的过程中只改显示宽度，松手才写盘。光标不改，避免 NSCursor 的
    /// push/pop 配对在悬停进出时失衡。
    private var sidebarResizeHandle: some View {
        Rectangle()
            .fill(Color.clear)
            .frame(width: 7)
            .overlay(alignment: .center) {
                Rectangle()
                    .fill(sidebarHovering ? RelayPalette.accent : RelayPalette.line)
                    .frame(width: sidebarHovering ? 2 : 1)
            }
            .contentShape(Rectangle())
            .onHover { hovering in sidebarHovering = hovering }
            .gesture(
                DragGesture()
                    .updating($sidebarDragOffset) { value, state, _ in
                        state = value.translation.width
                    }
                    .onEnded { value in
                        let next = SidebarWidth.clamped(sidebarWidth + value.translation.width)
                        sidebarWidth = next
                        SidebarWidth.save(next)
                    }
            )
            .accessibilityLabel("拖拽调整侧边栏宽度")
    }

    /// 拖拽中显示的交接面板宽度：面板在右边，往左拖（偏移为负）是
    /// 变宽，所以起始宽度减偏移，夹在 240 到 460 之间；没拖的时候
    /// 就是存下来的宽度。
    private var displayedHandoffPaneWidth: CGFloat {
        HandoffPaneWidth.clamped(handoffPaneWidth - handoffPaneDragOffset)
    }

    /// 对话区和交接面板之间的拖拽手柄（VS Code / Finder 的分隔线
    /// 拖拽思路）：和侧边栏手柄同一款，7 宽透明热区、中间 1 宽的线，
    /// 悬停时变暖橙加粗；拖的过程中只改显示宽度，松手才写盘。光标
    /// 不改，避免 NSCursor 的 push/pop 配对失衡。
    private var handoffPaneResizeHandle: some View {
        Rectangle()
            .fill(Color.clear)
            .frame(width: 7)
            .overlay(alignment: .center) {
                Rectangle()
                    .fill(handoffPaneHovering ? RelayPalette.accent : RelayPalette.line)
                    .frame(width: handoffPaneHovering ? 2 : 1)
            }
            .contentShape(Rectangle())
            .onHover { hovering in handoffPaneHovering = hovering }
            .gesture(
                DragGesture()
                    .updating($handoffPaneDragOffset) { value, state, _ in
                        state = value.translation.width
                    }
                    .onEnded { value in
                        let next = HandoffPaneWidth.clamped(
                            handoffPaneWidth - value.translation.width)
                        handoffPaneWidth = next
                        HandoffPaneWidth.save(next)
                    }
            )
            .accessibilityLabel("拖拽调整交接面板宽度")
    }

    /// 导出整个项目：全部支的对话写进一个 Markdown 文件；文件名带导出
    /// 当天的日期，同一天导两次也不会撞名字。
    private func exportProject(_ project: RelayProject) {
        let payload = Data(ConversationExport.projectMarkdown(project: project).utf8)
        let panel = NSSavePanel()
        panel.nameFieldStringValue = ConversationExport.filename(base: "\(project.name) 全部对话", fileExtension: "md")
        panel.allowedContentTypes = [UTType(filenameExtension: "md") ?? .plainText]
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try payload.write(to: url, options: .atomic)
        } catch {
            store.errorMessage = "导出失败：\(error.localizedDescription)"
        }
    }

    /// ⌘⌥` 导出当前分支配置：保存面板写配置文本，和分支
    /// 设置里的“导出配置…”同一份 RoleConfigText、同一个
    /// 默认文件名；写失败走工作台错误提示。
    private func exportRoleConfig(_ role: RelayRole) {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = RoleConfigText.filename(for: role)
        panel.allowedContentTypes = [.plainText]
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try RoleConfigText.summary(for: role).write(to: url, atomically: true, encoding: .utf8)
        } catch {
            store.errorMessage = "导出失败：\(error.localizedDescription)"
        }
    }

    /// 项目菜单里的一行：当前项目打勾；最近区和全部列表共用。
    private func projectMenuButton(_ project: RelayProject) -> some View {
        // 每个项目待确认几张，菜单里直接写出来（侧边栏总览角标的思路）：
        // 切项目之前就知道哪个项目有卡等着审，不用一个个点进去看。
        let pending = PendingOverview.totalPending(in: [project])
        // 每个项目未读几条，菜单里一起写出来（侧边栏分支行未读角标的思路）：
        // 切项目之前就知道哪个项目有新消息等着看；正在看的分支读数已记满，不算在内。
        let unread = project.unreadCount
        // 正在执行的分支数（Slack 工作区角标的思路）：切项目之前就知道
        // 哪个项目还在跑，不用一个个点进去看侧边栏。
        let running = store.runningCount(in: project.id)
        return Button { store.selectProject(project.id) } label: {
            VStack(alignment: .leading, spacing: 1) {
                HStack {
                    if store.project?.id == project.id {
                        Label(project.name, systemImage: "checkmark")
                    } else {
                        Text(project.name)
                    }
                    // 当前 Git 分支写在名字后面（VS Code 的仓库切换器思路）：
                    // 同名项目、多个 worktree 时，不用先进去看状态栏就知道
                    // 这个项目现在切在哪个分支上；不是仓库时不显示。
                    if let branch = GitBranch.current(in: project.directory) {
                        Text(branch)
                            .font(.system(size: 10))
                            .foregroundStyle(RelayPalette.muted)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 8)
                    if running > 0 {
                        HStack(spacing: 4) {
                            Circle().fill(RelayPalette.accent).frame(width: 6, height: 6)
                            Text(running == 1 ? "执行中" : "执行中 \(running)")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundStyle(RelayPalette.accent)
                        }
                        .accessibilityLabel("\(running) 个分支正在执行")
                    }
                    if pending > 0 {
                        Text("\(pending)")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(RelayPalette.paper)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(RelayPalette.accent, in: Capsule())
                            .accessibilityLabel("\(pending) 张待确认交接")
                    }
                    if unread > 0 {
                        Text("\(unread)")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(RelayPalette.muted)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(RelayPalette.pane, in: Capsule())
                            .accessibilityLabel("\(unread) 条未读消息")
                    }
                }
                // 工作目录写在名字下面：同名项目、多个 worktree 时一眼分清
                // 指的是哪个目录，不用先进去再看项目设置。
                Text(project.directory)
                    .font(.system(size: 10))
                    .foregroundStyle(RelayPalette.muted)
                    .lineLimit(1)
                    .truncationMode(.middle)
                // 项目备注写在目录下面：切项目之前就知道这个项目是干嘛的，
                // 不用先进去再看项目设置；没写备注时不占地方。
                if !project.note.trimmed.isEmpty {
                    Text(project.note)
                        .font(.system(size: 10))
                        .foregroundStyle(RelayPalette.muted)
                        .lineLimit(1)
                }
            }
        }
    }

    private func sidebarSection(_ title: String, action: String, perform: @escaping () -> Void) -> some View {
        HStack {
            SidebarHeading(title)
            Spacer()
            Button(action: perform) {
                Image(systemName: "plus")
                    .font(.system(size: 11, weight: .semibold))
                    .frame(width: 22, height: 22)
            }
            .buttonStyle(.plain)
            .foregroundStyle(RelayPalette.muted)
            .relayGlass(in: Circle(), interactive: true)
            .help(action)
            .accessibilityLabel(action)
        }
        .padding(.horizontal, 4)
    }

    /// 等回传的文案：只写“等待回传”不知道等了多久，取最早一张已送达未回传卡
    /// 的送达时间拼上“已等 3 小时”；旧数据没有 updated 时用创建时间兜底，
    /// 一张这样的卡都没有时只写“等待回传”。
    private func awaitingReturnText(for roleID: UUID, cards: [RelayCard]) -> String {
        guard let since = RoleStatus.awaitingReturnSince(cards: cards, for: roleID) else { return "等待回传" }
        return "等待回传 · 已等 \(RelayTime.elapsedString(from: since))"
    }

    private func roleButton(_ role: RelayRole) -> some View {
        let selected = store.selectedRoleID == role.id
        let running = store.isRunning(role.id)
        // 发给该分支、等审核的待确认卡数：一眼看出哪个分支有卡等着审。
        let pending = store.project?.pendingCardCount(for: role.id) ?? 0
        // 没在看的分支新消息数：回传轮次跑在别的分支时，这里一眼看出来。
        let unread = selected ? 0 : role.unreadCount
        return Button { store.selectRole(role.id) } label: {
            HStack(spacing: 10) {
                RelayRoleAvatar(kind: role.kind, size: 35, presence: running ? .working : .still, reactsToHover: true)
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 4) {
                        Text(role.name)
                            .font(.system(size: 13, weight: selected ? .semibold : .medium))
                            .foregroundStyle(RelayPalette.ink)
                            .lineLimit(1)
                        if role.pinned {
                            Image(systemName: "pin.fill")
                                .font(.system(size: 9, weight: .semibold))
                                .foregroundStyle(RelayPalette.muted)
                                .accessibilityHidden(true)
                                // Liquid Glass 透镜的弹簧思路：置顶状态切换时小图钉弹一下。
                                .transition(.scale)
                        }
                    }
                    .animation(reduceMotion ? nil : .spring(response: 0.34, dampingFraction: 0.55),
                               value: role.pinned)
                    Text(role.model.isEmpty ? role.provider.title : role.model)
                        .font(.system(size: 11))
                        .foregroundStyle(RelayPalette.muted)
                        .lineLimit(1)
                    // 模型已停用或已移除：点发送才报错太晚，侧边栏先写一句警告。
                    if let warning = ModelAvailability.warning(for: role, catalog: store.modelCatalog) {
                        HStack(spacing: 5) {
                            Image(systemName: "exclamationmark.triangle")
                                .font(.system(size: 9, weight: .semibold))
                                .foregroundStyle(RelayPalette.warning)
                                .accessibilityHidden(true)
                            Text(warning)
                                .font(.system(size: 11))
                                .foregroundStyle(RelayPalette.warning)
                        }
                    }
                    // 分支备注：一句话说明这个分支负责什么，侧边栏直接显示。
                    if !role.note.trimmed.isEmpty {
                        Text(role.note)
                            .font(.system(size: 11))
                            .foregroundStyle(RelayPalette.muted)
                            .lineLimit(1)
                    }
                    // 没发出去的草稿（Slack 的 Draft 标记思路）：切走的分支里还留着
                    // 半句话时，侧边栏直接写出来，不用点进去才发现；当前分支的草稿
                    // 就在输入框里，不重复标。
                    if !selected, ComposerDrafts.hasDraft(for: role.id, in: composerDrafts) {
                        HStack(spacing: 5) {
                            Image(systemName: "pencil")
                                .font(.system(size: 9, weight: .semibold))
                                .foregroundStyle(RelayPalette.muted)
                                .accessibilityHidden(true)
                            Text("草稿")
                                .font(.system(size: 11))
                                .foregroundStyle(RelayPalette.muted)
                        }
                        .accessibilityLabel("该分支有未发送的草稿")
                    }
                    // 分支状态（Slack 的在线状态思路）：正在跑一轮、排了消息等着发、
                    // 还是派出去的任务等回传，不用点进分支就知道；空闲时不显示，别让侧边栏变吵。
                    switch RoleStatus.status(for: role, running: running,
                                            startedAt: store.turnStartedAt[role.id],
                                            cards: store.project?.cards ?? [],
                                            queuedCount: store.queuedCount(for: role.id)) {
                    case .running(let startedAt):
                        TimelineView(.periodic(from: startedAt, by: 1)) { context in
                            HStack(spacing: 5) {
                                Circle()
                                    .fill(RelayPalette.accent)
                                    .frame(width: 6, height: 6)
                                    .accessibilityHidden(true)
                                Text("执行中 · \(RelayTime.elapsedString(from: startedAt, now: context.date))")
                                    .font(.system(size: 11))
                                    .foregroundStyle(RelayPalette.muted)
                            }
                        }
                    case .queued(let count):
                        HStack(spacing: 5) {
                            Image(systemName: "tray.full")
                                .font(.system(size: 9, weight: .semibold))
                                .foregroundStyle(RelayPalette.muted)
                                .accessibilityHidden(true)
                            Text("排队 \(count) 条")
                                .font(.system(size: 11))
                                .foregroundStyle(RelayPalette.muted)
                        }
                    case .awaitingReturn:
                        HStack(spacing: 5) {
                            Image(systemName: "hourglass")
                                .font(.system(size: 9, weight: .semibold))
                                .foregroundStyle(RelayPalette.muted)
                                .accessibilityHidden(true)
                            Text(awaitingReturnText(for: role.id, cards: store.project?.cards ?? []))
                                .font(.system(size: 11))
                                .foregroundStyle(RelayPalette.muted)
                        }
                    case .idle:
                        // 超期待确认（Linear 的逾期提醒思路）：空闲时也不用点进交接列表，
                        // 分支行上直接写最老一张待确认等了几天，漏掉的卡一眼看到。
                        if let days = CardOverdue.oldestDays(for: role.id, in: store.project?.cards ?? []) {
                            HStack(spacing: 5) {
                                Image(systemName: "exclamationmark.circle")
                                    .font(.system(size: 9, weight: .semibold))
                                    .foregroundStyle(RelayPalette.warning)
                                    .accessibilityHidden(true)
                                Text("最老待确认已等 \(days) 天")
                                    .font(.system(size: 11))
                                    .foregroundStyle(RelayPalette.warning)
                            }
                        } else if let ago = RoleStatus.lastMessageAgo(for: role) {
                            // 最后消息时间（Slack 的最近活动思路）：空闲、又没有超期
                            // 卡时这个位置本来是空的，写一句最近动过的时间，哪个
                            // 分支刚聊过一眼看到；没有消息时不显示。
                            HStack(spacing: 5) {
                                Image(systemName: "clock")
                                    .font(.system(size: 9, weight: .semibold))
                                    .foregroundStyle(RelayPalette.muted)
                                    .accessibilityHidden(true)
                                Text(ago)
                                    .font(.system(size: 11))
                                    .foregroundStyle(RelayPalette.muted)
                            }
                        }
                    }
                }
                Spacer(minLength: 0)
                if unread > 0 {
                    Text("\(unread)")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(RelayPalette.paper)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(RelayPalette.ink, in: Capsule())
                        .accessibilityLabel("\(unread) 条未读消息")
                }
                if pending > 0 {
                    Text("\(pending)")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(RelayPalette.paper)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(RelayPalette.accent, in: Capsule())
                        .accessibilityLabel("\(pending) 张待确认交接")
                }
            }
            .padding(7)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(RelayRowStyle(selected: selected))
        .contextMenu {
            // 停止执行（Slack / Linear 右键直接处理的思路）：别的分支
            // 跑太久想停，以前得先切过去点“停止”，切过去还会把未读
            // 清掉；右键直接停，和对话里的停止同一条路。没在跑不给。
            if running {
                Button("停止执行") { store.cancelTurn(for: role.id) }
            }
            // 分支设置：改别的分支的模型、备注不用先切过去再开设置，
            // 右键直接打开那一支的设置页，和对话头入口同一张表。
            Button("分支设置…") { sheet = .settings(role) }
            Button(role.pinned ? "取消置顶" : "置顶分支") { store.togglePin(role.id) }
            // 上移 / 下移一位（Linear / Slack 侧边栏排序的思路）：
            // 拖拽在分支多时不好拖，右键挪一位更稳；只在同组内
            // 挪，已经在同组最前 / 最后时对应项禁用。
            if !role.archived {
                Button("分支上移") { store.moveRole(role.id, offset: -1) }
                    .disabled(!store.canMoveRole(role.id, offset: -1))
                Button("分支下移") { store.moveRole(role.id, offset: 1) }
                    .disabled(!store.canMoveRole(role.id, offset: 1))
            }
            // 标为已读（Slack 右键标为已读的思路）：只清这一个分支的未读
            // 角标，不用点进去再退出来；没未读时不给这一项。
            if role.unreadCount > 0 {
                Button("标为已读") { store.markRead(role.id) }
            }
            // 标为未读（Slack 右键标为未读的思路）：看完想留着提醒自己
            // 回头处理时，把最后一条重新标成未读；没消息或已有未读时不给。
            if role.unreadCount == 0, !role.messages.isEmpty {
                Button("标为未读") { store.markUnread(role.id) }
            }
            // 归档分支：做完的开发/测试分支先收进“已归档”，不用删掉历史；
            // 主业务不能归档，已归档的分支在这里不重复出现（对话头有“恢复分支”）。
            if role.kind != .business && !role.archived {
                Button("归档分支") { store.archiveRole(role.id) }
                    .disabled(store.isRunning(role.id))
            }
            // 复制分支：再开一条同配置的分支并行干活，不用重新填提供方、模型和提示词。
            if role.kind != .business {
                Button("复制分支") { store.duplicateRole(role.id) }
                    .disabled(store.isRunning(role.id))
            }
            // 复制配置（VS Code 复制设置的思路）：分支设置里能复制，侧边栏
            // 右键里也能直接复制，不用先进设置页；贴到别的项目对照着建分支。
            Button("复制配置") { _ = copyMessageText(RoleConfigText.summary(for: role)) }
            // 复制分支名（Finder / VS Code 复制名称的思路）：写文档、
            // 汇报里提这个分支时不用对着侧边栏一个字一个字敲。
            Button("复制分支名") { _ = copyMessageText(role.name) }
            // 复制分支备注（Notion 复制页面说明的思路，和复制
            // 分支名同一条线）：备注里写着这个分支负责什么，
            // 贴进汇报或交接文档不用先进分支设置对着文本框
            // 选；没写备注时不给这一项。
            if !role.note.trimmed.isEmpty {
                Button("复制分支备注") { _ = copyMessageText(role.note.trimmed) }
            }
            // 复制草稿（Slack 草稿汇总的思路，和复制分支名、备注
            // 同一条线）：切走的分支里留着半句没发的话，想贴到
            // 别的分支或文档里接着写，以前得切过去全选复制，切
            // 过去还会把未读清掉；右键直接复制原文，没草稿或
            // 只有空白时不给这一项。
            if ComposerDrafts.hasDraft(for: role.id, in: composerDrafts) {
                Button("复制草稿") { _ = copyMessageText(composerDrafts[role.id] ?? "") }
            }
            // 复制会话 ID（VS Code 复制会话标识的思路）：去终端里按
            // ID 恢复 Codex / Claude 会话时，分支设置里能复制，侧边栏
            // 右键也能直接复制，不用先进设置页；没绑会话时不给。
            if let sessionID = role.sessionID?.trimmed, !sessionID.isEmpty {
                Button("复制会话 ID") { _ = copyMessageText(sessionID) }
            }
            // 复制模型名（VS Code 复制模型标识的思路，和复制分支名、
            // 会话 ID 同一条线）：汇报里写这一支用的什么模型、贴进
            // 配置对照时不用先进分支设置对着模型菜单抄；模型为空
            // 时不给这一项，菜单点完即关、没有已复制反馈，和复制
            // 分支名同一口径。
            if !role.model.trimmed.isEmpty {
                Button("复制模型名") { _ = copyMessageText(role.model.trimmed) }
            }
            // 导出对话（Slack / ChatGPT 导出对话的思路）：对话头导出菜单
            // 只能导当前打开的分支，想导别的分支得先切过去；侧边栏右键
            // 直接导这一支的 Markdown，和对话头导出同一份内容。
            Button("导出对话为 Markdown…") { exportRoleConversation(role) }
                .disabled(role.messages.isEmpty)
            // 删除分支（Slack / Linear 的右键删除思路）：主业务分支不能删，
            // 正在执行也不能删；点下去先弹确认框，不直接删。
            if role.kind != .business {
                Button("删除分支…", role: .destructive) { confirmDeleteRole = role.id }
                    .disabled(store.isRunning(role.id))
            }
        }
        .accessibilityAddTraits(selected ? .isSelected : [])
        .accessibilityValue(running ? "执行中" : "")
    }

    /// 侧边栏右键导出这一支的对话：和对话头导出 Markdown 同一份内容
    /// （带时间、收藏标记、思路与相关交接卡），只是不用先切过去；
    /// 正文走显示口径，用户消息剥掉角色前缀、AI 回复剥掉交接块。
    private func exportRoleConversation(_ role: RelayRole) {
        guard let project = store.project, !role.messages.isEmpty else { return }
        let text = ConversationExport.markdown(
            projectName: project.name, role: role, messages: role.messages,
            displayText: { ConversationExport.displayText(for: $0, from: role, in: project) },
            cards: project.cards,
            roleName: { project.role($0)?.name ?? "" })
        let panel = NSSavePanel()
        panel.nameFieldStringValue = ConversationExport.filename(
            base: "\(project.name)-\(role.name)", fileExtension: "md")
        panel.allowedContentTypes = [UTType(filenameExtension: "md") ?? .plainText]
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try text.write(to: url, atomically: true, encoding: .utf8)
        } catch {
            store.errorMessage = "导出失败：\(error.localizedDescription)"
        }
    }

    private var emptyWorkspace: some View {
        VStack(alignment: .leading, spacing: 20) {
            WelcomeBotRow()
            VStack(alignment: .leading, spacing: 9) {
                Text("从项目开始")
                    .font(.system(size: 42, weight: .semibold))
                    .tracking(-1.8)
                    .accessibilityAddTraits(.isHeader)
                Text("绑定主业务、开发和测试会话，在一个工作台确认每次交接。")
                    .font(.system(size: 15))
                    .foregroundStyle(RelayPalette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button { sheet = .project } label: {
                Label("添加项目", systemImage: "plus")
            }
            .relayAction(prominent: true)
            .controlSize(.large)
        }
        .padding(.horizontal, 62)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
    }

    private func newDraft(source: RelayRole) {
        guard let project = store.project else { return }
        let kind: CardKind = source.kind == .requirement ? .requirements : .task
        let recipients = project.roles.filter { !$0.archived && $0.id != source.id }
        let target = kind == .requirements
            ? recipients.first { $0.kind == .business }
            : recipients.first { $0.kind == .business } ?? recipients.first
        guard let target else {
            store.errorMessage = "请先添加一个接收分支。"
            return
        }
        sheet = .draft(RelayCard(source: source.id, target: target.id, title: "", brief: "", kind: kind))
    }
}

private struct RelayRowStyle: ButtonStyle {
    @State private var hovering = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var selected = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                selected || hovering || configuration.isPressed ? RelayPalette.rowHighlight : .clear,
                in: RoundedRectangle(cornerRadius: 13)
            )
            .overlay {
                if selected {
                    RoundedRectangle(cornerRadius: 13).strokeBorder(RelayPalette.line).allowsHitTesting(false)
                }
            }
            .contentShape(RoundedRectangle(cornerRadius: 13))
            .opacity(configuration.isPressed ? 0.76 : 1)
            .onHover { hovering = $0 }
            .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: hovering)
    }
}

struct SidebarHeading: View {
    var title: String

    init(_ title: String) { self.title = title }

    var body: some View {
        Text(title)
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(RelayPalette.muted)
            .accessibilityAddTraits(.isHeader)
    }
}

/// 侧边栏分支拖拽的落点代理（Slack / Linear 的拖拽思路）：拖进某行时那行
/// 顶上画线，松手后把拖着的分支 id 读出来、移到这行前面；读不到 id 或
/// 拖到自己身上时什么都不做。拖拽的 id 经 NSItemProvider 传，读出来是
/// 异步的，所以真正的移动包在 Task 里回主线程做。
private struct RoleDropDelegate: DropDelegate {
    let targetID: UUID
    @Binding var dropTargetID: UUID?
    @Binding var draggingID: UUID?
    let move: (UUID, UUID) -> Void

    func dropEntered(info: DropInfo) {
        dropTargetID = targetID
    }

    func dropExited(info: DropInfo) {
        if dropTargetID == targetID { dropTargetID = nil }
    }

    func performDrop(info: DropInfo) -> Bool {
        guard let provider = info.itemProviders(for: [.text]).first else { return false }
        provider.loadObject(ofClass: NSString.self) { object, _ in
            guard let string = object as? String, let id = UUID(uuidString: string) else { return }
            Task { @MainActor in
                move(id, targetID)
                draggingID = nil
            }
        }
        dropTargetID = nil
        return true
    }
}

private struct ConversationView: View {
    let store: RelayStore
    let project: RelayProject
    let role: RelayRole
    // 输入框文本由父视图按分支保存：切分支不丢草稿，回来继续写。
    @Binding var prompt: String
    let settings: () -> Void
    let draft: () -> Void
    let openCard: (UUID) -> Void

    @State private var sendingAttachments = false
    @State private var editorDragTarget = false
    @State private var attachmentLoads = 0
    @State private var composerDragTarget = false
    @State private var cursor: NSRange? = NSRange(location: 0, length: 0)
    @State private var focusRequest = 0
    @State private var mentionIndex = 0
    /// 按天折叠起来的日期（当天零点）：只记内存，切分支就清掉；
    /// 今天不能折叠，正在进行的对话不能藏起来。
    @State private var collapsedDays: Set<Date> = []
    @State private var hideSuggestions = false
    // 斜杠快捷指令（Slack 的 / 命令）：敲 `/` 唤出常用口令模板，选一个填进输入框。
    @State private var slashIndex = 0
    @State private var hideSlash = false
    // 已发口令（Slack 的 ↑ 回忆）：输入框为空时按 ↑ 找回上一条发过的口令，
    // ↓ 回到更新的或清空；按分支记进 UserDefaults，切分支、重启应用
    // 回来 ↑ 还能找回，不用同一句口令重新敲。
    @State private var sentHistory: [String] = []
    @State private var historyIndex: Int?
    @State private var remote: [RelayMessage] = []
    @State private var loadedConversation: ConversationIdentity?
    @State private var historyError: String?
    @State private var refreshing = false
    @State private var historyReload = 0
    @State private var confirmArchive = false
    // ⌘⌥⇧Z 清空当前对话前的确认：和分支设置里“清空对话”同一张
    // 确认框（写清条数与收藏数、可保留收藏），确认后才清。
    @State private var confirmClearConversation = false
    // 用户是否在底部附近：在底部附近时新消息才自动滚到底，上翻后不自动滚，改由“回到最新”按钮。
    @State private var isNearBottom = true
    @State private var viewportHeight: CGFloat = 0
    // 对话内搜索（ChatGPT / Linear 的 ⌘F）：输入后只看匹配的消息，上下键在匹配之间跳。
    @State private var searching = false
    @State private var searchText = ""
    @State private var matchIndex = 0
    // 对话内搜索选项：区分大小写 / 全词匹配，默认都关着，和以前的行为一致。
    @State private var searchCaseSensitive = false
    @State private var searchWholeWord = false
    // 对话内搜索只看有附件：记得某句话是跟着截图或文件一起
    // 发的时，只在带了附件的消息里找，默认关着。
    @State private var searchAttachmentsOnly = false
    // 对话内搜索只看已中止：一轮跑一半中止后只留了半截回复，
    // 复盘时想找当时中止在哪一句，只在中止过的消息里找，
    // 默认关着。
    @State private var searchCancelledOnly = false
    // 跳转目标高亮：全局搜索、未读分隔线、按日期跳转、附件定位跳过来时，
    // 只滚到那条消息还不够，长对话里一眼找不到它；⌘F 的当前匹配有淡色底，
    // 跳过来的目标也一样给三秒淡色底，找得到再消失。
    @State private var jumpHighlightID: UUID?
    // 正在引用的那条原文（Slack / ChatGPT 的引用回复思路）：引用块插进
    // 输入框的同时记下原文 id，发送时一起存到新消息上，之后点“引用原文”
    // 才能跳回去；ConversationView 按分支建，切分支就清掉。
    @State private var quotedMessageID: UUID?

    /// 正在引用的原文：只在当前对话里找得到时才算，翻页或清空对话后找
    /// 不到就不显示引用条，发送时也不带引用 id，不指到一条不存在的消息。
    private var quotedMessage: RelayMessage? {
        guard let quotedMessageID else { return nil }
        return messages.first { $0.id == quotedMessageID }
    }

    /// 发送按钮提示里的按键说明：跟着发送键偏好走，关掉回车发送时
    /// 写明 ⌘+回车发送，免得提示和实际行为对不上。
    private var sendKeyHint: String {
        store.enterSends
            ? "回车发送，Shift+回车或 Ctrl+回车换行"
            : "⌘+回车发送，回车换行"
    }

    /// 排队发送时的按键说明：和 sendKeyHint 同一条线，只把“发送”换成“排队”。
    private var queueKeyHint: String {
        store.enterSends
            ? "回车排队，Shift+回车或 Ctrl+回车换行"
            : "⌘+回车排队，回车换行"
    }
    @FocusState private var searchFocused: Bool
    // 只看收藏（Slack / ChatGPT 的星标筛选）：对话长了，好回复不用一页一页翻。
    @State private var showingStarredOnly = false
    // 按发言人筛选（Slack / ChatGPT 的消息筛选）：只看我发的、只看 AI 回的、只看交接。
    @State private var speakerFilter: MessageSpeaker = .all
    // 常用口令模板（Raycast / Slack 的 Snippets）：点一下把存好的口令填进输入框。
    // 打开状态在 store 里，输入框旁的菜单和“对话”菜单的 ⌘⇧L 都能开。
    // 输入框高度（Slack / ChatGPT 的自适应输入框）：内容长了框跟着长高，
    // 56 到 180 之间，超过 180 在框内滚动。
    @State private var composerHeight: CGFloat = 56
    // 复制对话全文后的“已复制”提示：点一下就变，两秒后恢复，别一直占着按钮。
    @State private var copiedConversation = false
    // 输入框 Markdown 预览：口令里常带代码块和列表，发出前看一眼渲染效果，
    // 围栏没闭合、列表缩进错了一眼看到；预览时只读，发送按钮照常能用。
    @State private var showingComposerPreview = false
    // 全部展开长消息（ChatGPT / Slack 的展开全部思路）：长对话里每条超 1200 字的
    // 回复都要逐条点“展开全文”，翻旧对话复盘时太费事；这里一次全展开，再点收回。
    // ConversationView 按分支建，切分支就清掉。
    @State private var expandAllLongMessages = false

    private var searchMatches: [RelayMessage] {
        ConversationSearch.matches(in: displayedMessages, query: searchText, text: searchableMessageText,
                                   options: ConversationSearch.Options(caseSensitive: searchCaseSensitive,
                                                                       wholeWord: searchWholeWord,
                                                                       attachmentsOnly: searchAttachmentsOnly,
                                                                       cancelledOnly: searchCancelledOnly))
    }

    /// 对话内搜索用的正文：正文加附件名；复制和引用仍用 messageText，
    /// 不把文件名拼进引用块和剪贴板。
    private func searchableMessageText(_ message: RelayMessage) -> String {
        ConversationSearch.searchableText(for: message, displayText: messageText)
    }

    /// 当前显示的消息：先按发言人筛，再只看收藏；搜索也在显示的消息里找。
    private var displayedMessages: [RelayMessage] {
        let bySpeaker = MessageSpeakerFilter.apply(messages: messages, speaker: speakerFilter)
        return showingStarredOnly ? bySpeaker.filter(\.starred) : bySpeaker
    }

    /// 当前显示的消息里有没有需要折叠的长消息：没有时“展开全部长消息”不用给入口。
    /// 折叠用的正文和渲染时同一份：交接消息是原文，用户消息和 AI 回复是 messageText。
    private var hasFoldableMessage: Bool {
        displayedMessages.contains { message in
            MessageFold.needsFold(message.handoffCardIDs == nil ? messageText(message) : message.text)
        }
    }

    /// 今天以外的天的零点：按天折叠只折旧日子，今天不能折；
    /// 一键折起 / 展开就按这份日期算。
    private var oldDayDates: [Date] {
        MessageDays.groups(for: displayedMessages).map(\.date)
            .filter { !Calendar.current.isDate($0, inSameDayAs: Date()) }
    }

    /// 旧日子是不是全折起来了：全折起来时按钮变成“展开全部天”，
    /// 点一下把这批天全展开；没有旧日子时为 false，按钮禁用。
    private var allOldDaysCollapsed: Bool {
        !oldDayDates.isEmpty && oldDayDates.allSatisfy(collapsedDays.contains)
    }

    private var searchMatchIDs: Set<UUID> {
        Set(searchMatches.map(\.id))
    }

    /// 当前跳到的那条匹配（GitHub / Linear 搜索定位的思路）：上下键在匹配
    /// 之间跳时，只靠“不匹配的变淡”不够，当前这条要一眼看出来，
    /// 所以给它加一层淡色底；没在搜索时没有当前匹配。
    private var currentMatchID: UUID? {
        guard searching, !searchText.trimmed.isEmpty, !searchMatches.isEmpty else { return nil }
        return searchMatches[min(matchIndex, searchMatches.count - 1)].id
    }

    private func searchDim(for message: RelayMessage) -> Double {
        guard searching, !searchText.trimmed.isEmpty else { return 1 }
        return searchMatchIDs.contains(message.id) ? 1 : 0.35
    }

    private struct ScrollEndKey: PreferenceKey {
        static let defaultValue: CGFloat = 0
        static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = nextValue() }
    }

    private struct ConversationIdentity: Hashable {
        let session: String?
        let provider: String
        let workspace: String
    }

    private struct HistoryKey: Hashable {
        let identity: ConversationIdentity
        let count: Int
        let running: Bool
        let reload: Int
    }

    private var conversationIdentity: ConversationIdentity {
        ConversationIdentity(
            session: role.sessionID, provider: role.provider.rawValue, workspace: project.directory
        )
    }

    private var historyKey: HistoryKey {
        HistoryKey(
            identity: conversationIdentity, count: role.messages.lazy.filter { $0.handoffCardIDs == nil }.count,
            running: store.isRunning(role.id), reload: historyReload
        )
    }

    private var messages: [RelayMessage] {
        guard loadedConversation == conversationIdentity, !remote.isEmpty else { return role.messages }
        return ConversationMerge.merge(local: role.messages, remote: remote, displayText: messageText)
    }

    var body: some View {
        VStack(spacing: 0) {
            header
                // ⌘⌥⇧Z 清空当前对话：菜单经 store 发请求，这里弹
                // 确认框；挂在 header 上，不拉长 body 的修饰链。
                .onChange(of: store.clearCurrentConversationRequest) { _, _ in
                    confirmClearConversation = true
                }
                .confirmationDialog("清空这个分支的对话？", isPresented: $confirmClearConversation) {
                    Button("清空对话", role: .destructive) {
                        _ = store.clearMessages(for: role.id)
                    }
                    if role.messages.contains(where: \.starred) {
                        Button("保留收藏并清空") {
                            _ = store.clearMessages(for: role.id, keepStarred: true)
                        }
                    }
                    Button("取消", role: .cancel) {}
                } message: {
                    Text(ClearConversation.message(roleName: role.name,
                                                   messageCount: role.messages.count,
                                                   starredCount: role.messages.filter(\.starred).count))
                }
            Divider()
            if role.archived {
                HStack {
                    Label("对话已归档", systemImage: "archivebox")
                    Spacer()
                    Button("恢复分支") { store.restoreRole(role.id) }
                        .buttonStyle(.bordered)
                }
                .font(.system(size: 12))
                .padding(.horizontal, 24)
                .padding(.vertical, 10)
                .background(RelayPalette.pane)
            }
            conversation
            if !role.archived { composer }
        }
        .task(id: historyKey) { await loadHistory() }
        // 跳转高亮三秒后自己消失：一直留着会和 ⌘F 的当前匹配混淆，
        // 找得到目标就够了；切到别的分支也清掉，不留别的对话里的 id。
        .task(id: jumpHighlightID) {
            guard let id = jumpHighlightID else { return }
            try? await Task.sleep(for: .seconds(3))
            guard !Task.isCancelled, jumpHighlightID == id else { return }
            jumpHighlightID = nil
        }
        .onChange(of: conversationIdentity) { _, _ in jumpHighlightID = nil }
        // 切分支后折叠状态按新分支的来：上个分支折起来的天，在这个分支
        // 没有意义；新分支上次折起来的天重启后还在，不用重新折。
        .onChange(of: store.selectedRoleID) { _, newID in
            collapsedDays = newID.map { DayCollapse.load(roleID: $0) } ?? []
        }
        .onAppear {
            if let id = store.selectedRoleID { collapsedDays = DayCollapse.load(roleID: id) }
            // 已发口令历史按分支读回来：切分支、重启后 ↑ 还能找回
            // 上次发的那句；本视图按分支建（.id(role.id)），读一次就够。
            if sentHistory.isEmpty { sentHistory = SentPromptHistory.load(for: role.id) }
        }
        // 折叠状态变了就写盘：折起来、展开、跳转时自动展开都走这里，重启
        // 后读回来还是折着的。
        .onChange(of: collapsedDays) { _, new in
            if let id = store.selectedRoleID { DayCollapse.save(new, roleID: id) }
        }
        // “N 条未读”分隔线指到折起来的那天时自动展开：点开分支就是来看
        // 新消息的，藏在折叠里等于没提醒。
        .onChange(of: store.unreadDividerID) { _, id in
            collapsedDays = DayCollapse.expandDay(of: id, in: displayedMessages, collapsed: collapsedDays)
        }
        .confirmationDialog("归档此对话分支？", isPresented: $confirmArchive) {
            Button("归档分支") { store.archiveRole(role.id) }
            Button("取消", role: .cancel) {}
        } message: {
            Text("你仍可查看对话与任务记录，也可以恢复分支。")
        }
        .sheet(isPresented: Binding(
            get: { store.showTemplates },
            set: { store.showTemplates = $0 }
        )) { TemplatesSheet(store: store) }
        // 分支附件一览（Slack / Linear 的文件浏览）：本分支发过的所有
        // 附件集中看；对话头按钮和“对话”菜单的 ⌘⇧A 都走 store
        // 的标志位，和收藏一览同一条线。
        .sheet(isPresented: Binding(
            get: { store.showAttachments },
            set: { store.showAttachments = $0 }
        )) {
            AttachmentsSheet(store: store, role: role, messages: messages)
        }
    }

    private var header: some View {
        let running = store.isRunning(role.id)
        let presence: RelayRoleAvatar.Presence = role.archived ? .still : running ? .working : .present
        let dateTargets = MessageDays.jumpTargets(for: displayedMessages)
        return HStack(spacing: 11) {
            RelayRoleAvatar(kind: role.kind, size: 43, presence: presence, reactsToHover: !role.archived)
            VStack(alignment: .leading, spacing: 4) {
                Text(role.name)
                    .font(.system(size: 21, weight: .semibold))
                    .tracking(-0.5)
                    .lineLimit(1)
                    .accessibilityAddTraits(.isHeader)
                HStack(spacing: 5) {
                    Text(role.model.isEmpty ? role.provider.title : role.model)
                        .lineLimit(1)
                        .help(role.provider.title)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 7, weight: .semibold))
                        .accessibilityHidden(true)
                    Text(project.directory)
                        .lineLimit(1)
                        .truncationMode(.middle)
                        .help(project.directory)
                }
                .foregroundStyle(RelayPalette.muted)
                .font(.system(size: 11, weight: .medium))
            }
            Spacer(minLength: 6)

            if role.kind == .requirement, !role.archived {
                Menu {
                    Button("生成子需求交接") { prepareHandoff() }
                        .disabled(store.isRunning(role.id))
                    Button("手动创建交接", action: draft)
                    Button("归档子需求") { confirmArchive = true }
                        .disabled(store.isRunning(role.id))
                } label: {
                    Label("子需求操作", systemImage: "ellipsis")
                        .labelStyle(.iconOnly)
                }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .frame(width: 30, height: 30)
                .relayGlass(in: Circle(), interactive: true)
                .help("子需求操作")
                .accessibilityLabel("子需求操作")
            }

            if role.sessionID != nil && role.provider != .compatible {
                Button { historyReload += 1 } label: {
                    Label("刷新会话", systemImage: "arrow.clockwise").labelStyle(.iconOnly)
                }
                .relayAction()
                .disabled(refreshing || store.isRunning(role.id))
                .help("刷新会话 (⌘⌥R)")
            }
            Button { showingStarredOnly.toggle() } label: {
                Label("只看收藏", systemImage: showingStarredOnly ? "star.fill" : "star").labelStyle(.iconOnly)
            }
            .relayAction()
            .help("只看收藏的消息")
            .accessibilityLabel("只看收藏的消息")
            Menu {
                ForEach(MessageSpeaker.allCases, id: \.self) { speaker in
                    Button { speakerFilter = speaker } label: {
                        if speakerFilter == speaker {
                            Label(speaker.title, systemImage: "checkmark")
                        } else {
                            Text(speaker.title)
                        }
                    }
                }
            } label: {
                Label("按发言人筛选", systemImage: "line.3.horizontal.decrease.circle").labelStyle(.iconOnly)
            }
            .relayAction()
            .help("只看一类消息：我的消息、AI 回复或交接消息")
            .accessibilityLabel("按发言人筛选")
            // 按日期跳转（Slack / Telegram 的日期跳转思路）：长对话按天列出来，
            // 点哪天就滚到那天第一条消息，不用一直滚滚轮翻；每行写清那天几条
            // 消息，翻到冷清的那天不用猜；被筛选藏起来的消息滚不到，和全局
            // 搜索跳转是同一个限制。
            Menu {
                ForEach(dateTargets, id: \.messageID) { target in
                    Button("\(target.label) · \(target.count) 条") { store.jumpToMessage(target.messageID, in: role.id) }
                }
            } label: {
                Label("按日期跳转", systemImage: "calendar").labelStyle(.iconOnly)
            }
            .relayAction()
            .help("跳到某一天的第一条消息")
            .accessibilityLabel("按日期跳转")
            .disabled(dateTargets.isEmpty)
            Button { searching.toggle() } label: {
                Label("搜索对话", systemImage: "magnifyingglass").labelStyle(.iconOnly)
            }
            .relayAction()
            .keyboardShortcut("f", modifiers: .command)
            .help("在对话内搜索 (⌘F)")
            // 展开全部长消息：超 1200 字的回复默认只看开头，逐条点开太费事，
            // 这里一次全展开；没有长消息时不给入口，免得点了没反应。
            Button { expandAllLongMessages.toggle() } label: {
                Label(expandAllLongMessages ? "收起长消息" : "展开全部长消息",
                      systemImage: expandAllLongMessages ? "rectangle.compress.vertical" : "rectangle.expand.vertical")
                    .labelStyle(.iconOnly)
            }
            .relayAction()
            .disabled(!hasFoldableMessage)
            .help(expandAllLongMessages ? "把长消息收回只看开头" : "把当前对话里的长消息一次展开完")
            .accessibilityLabel(expandAllLongMessages ? "收起长消息" : "展开全部长消息")
            // 一键折起全部旧日子：长对话跨了好几天时，逐条点日期分隔线太费事，
            // 这里一次把今天以外的天全折起来，只留日期和条数；已经全折起来
            // 时再点一下全展开。只留今天一天时不给入口，免得点了没反应。
            Button { toggleCollapseOldDays() } label: {
                Label(allOldDaysCollapsed ? "展开全部天" : "折起全部旧日子",
                      systemImage: allOldDaysCollapsed ? "rectangle.expand.vertical" : "rectangle.compress.vertical")
                    .labelStyle(.iconOnly)
            }
            .relayAction()
            .disabled(oldDayDates.isEmpty)
            .help(allOldDaysCollapsed ? "把折起来的旧日子一次展开完" : "把今天以外的天一次折起来，只留日期和条数")
            .accessibilityLabel(allOldDaysCollapsed ? "展开全部天" : "折起全部旧日子")
            Menu {
                Button("导出为 Markdown") { exportConversation(format: .markdown) }
                Button("导出为纯文本") { exportConversation(format: .plainText) }
                Button("导出为 JSON") { exportConversation(format: .json) }
                Button("导出为 HTML") { exportConversation(format: .html) }
                Button("导出为 PDF") { exportConversation(format: .pdf) }
                // 只导出收藏的消息（Notion / ChatGPT 的思路）：星标是对话里
                // 的要点，复盘或汇报时只想要这几条，不用整段导出来再删；
                // 一条收藏都没有时不给入口，免得导个空文件。
                Button("导出收藏的消息为 Markdown…") { exportStarred() }
                    .disabled(!messages.contains(where: \.starred))
                // 导出当前筛选（Notion / ChatGPT 的筛选后导出思路）：按发言人
                // 筛了只看 AI 回复、或开了只看收藏时，整段导出会把筛掉的也带
                // 上；筛着的时候多一个入口，只导屏幕上这几条。没筛选时不显示。
                if speakerFilter != .all || showingStarredOnly {
                    Button("导出当前筛选（\(displayedMessages.count) 条）为 Markdown…") { exportFiltered() }
                        .disabled(displayedMessages.isEmpty)
                }
            } label: {
                Label("导出对话", systemImage: "square.and.arrow.up").labelStyle(.iconOnly)
            }
            .relayAction()
            .help("把当前对话导出成 Markdown、纯文本、JSON、HTML 或 PDF 文件")
            // 复制对话全文（ChatGPT 桌面端的复制对话）：导出要走保存面板选文件，
            // 只是想贴到别处核对时，点一下直接进剪贴板更快。
            Button { copyConversation() } label: {
                Label(copiedConversation ? "已复制" : "复制对话",
                      systemImage: copiedConversation ? "checkmark" : "doc.on.doc").labelStyle(.iconOnly)
            }
            .relayAction()
            .help("把当前对话全文（Markdown，带时间与交接卡）复制到剪贴板")
            .accessibilityLabel("复制对话全文")
            Button { store.showAttachments = true } label: {
                Label("附件", systemImage: "paperclip").labelStyle(.iconOnly)
            }
            .relayAction()
            .help("查看本分支发过的所有附件 (⌘⇧A)")
            // 隐藏/显示左侧边栏（VS Code / Slack 的侧边栏开关）：14 英寸屏幕上
            // 对话区窄了就把侧边栏也藏起来，只留对话和交接面板，⌘B 也能切；
            // 藏起来后切项目、切分支走 ⌘K、⌘⌥←/→ 或待处理总览。
            Button { store.toggleSidebar() } label: {
                Label(store.showSidebar ? "隐藏侧边栏" : "显示侧边栏",
                      systemImage: "sidebar.left").labelStyle(.iconOnly)
            }
            .relayAction()
            .help(store.showSidebar ? "隐藏左侧边栏 (⌘B)" : "显示左侧边栏 (⌘B)")
            .accessibilityLabel(store.showSidebar ? "隐藏侧边栏" : "显示侧边栏")
            // 隐藏/显示右侧交接面板（VS Code / Slack 的面板开关）：14 英寸屏幕上
            // 对话区窄了就把 302 宽的面板藏起来，要审卡时再打开，⌘⌥I 也能切。
            Button { store.toggleHandoffPane() } label: {
                Label(store.showHandoffPane ? "隐藏交接面板" : "显示交接面板",
                      systemImage: "sidebar.right").labelStyle(.iconOnly)
            }
            .relayAction()
            .help(store.showHandoffPane ? "隐藏右侧交接面板 (⌘⌥I)" : "显示右侧交接面板 (⌘⌥I)")
            .accessibilityLabel(store.showHandoffPane ? "隐藏交接面板" : "显示交接面板")
            Button(action: settings) {
                Label("分支设置", systemImage: "slider.horizontal.3").labelStyle(.iconOnly)
            }
            .relayAction()
            .help("分支设置")
        }
        .controlSize(.regular)
        .padding(.horizontal, 18)
        .frame(height: 72)
    }

    private var conversation: some View {
        GeometryReader { outer in
            ScrollViewReader { proxy in
                ZStack(alignment: .bottom) {
                    ScrollView {
                        LazyVStack(spacing: 20) {
                            if messages.isEmpty && !store.isRunning(role.id) && !refreshing {
                                conversationIntro
                            }
                            if displayedMessages.isEmpty && showingStarredOnly && !messages.isEmpty {
                                Text("暂无收藏消息")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(RelayPalette.muted)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 36)
                            }
                            if displayedMessages.isEmpty && !showingStarredOnly && speakerFilter != .all
                                && !messages.isEmpty {
                                Text("没有\(speakerFilter.title)")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(RelayPalette.muted)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 36)
                            }
                            // 按天分组（Slack / Telegram 的日期分隔线）：同一天只有一条药丸，
                            // 今天和昨天写中文，翻长对话时知道这句话是哪天的。
                            // 旧的天点一下分隔线能折起来，只留日期和条数。
                            ForEach(MessageDays.groups(for: displayedMessages)) { group in
                                daySeparator(group)
                                if !collapsedDays.contains(group.date) {
                                    ForEach(group.messages) { message in
                                    // “N 条未读”分隔线：点开分支时第一条没看过的消息上面
                                    // 画一条线，写几条未读，从哪开始是新的、不用猜。
                                    if message.id == store.unreadDividerID {
                                        unreadDivider(count: store.unreadDividerCount)
                                    }
                                    Group {
                                        if let ids = message.handoffCardIDs {
                                            handoffMessage(message, cardIDs: ids)
                                        } else if message.isUser {
                                            userMessage(message)
                                        } else {
                                            AssistantMessage(role: role, message: message, reply: messageText(message),
                                                             retry: message.id == messages.last?.id && !store.isRunning(role.id)
                                                                ? { store.retryLastTurn(for: role.id) } : nil,
                                                             quote: { insertQuote($0, messageID: $1) },
                                                             starred: message.starred,
                                                             toggleStar: { store.toggleStarred(messageID: message.id, for: role.id) },
                                                             turnDuration: message.id == messages.last?.id
                                                                ? store.lastTurnDuration[role.id] : nil,
                                                             forceExpanded: expandAllLongMessages)
                                        }
                                    }
                                    .id(message.id)
                                    .opacity(searchDim(for: message))
                                    .background {
                                        if currentMatchID == message.id || jumpHighlightID == message.id {
                                            RoundedRectangle(cornerRadius: 12)
                                                .fill(RelayPalette.accentWash)
                                        }
                                    }
                                }
                            }
                            }
                            // 轮次失败留在对话里（Slack / ChatGPT 的行内失败态）：失败原因只弹一次
                            // alert 很容易错过，这里留一条横幅，原因和重新生成都在眼前，下一轮开始才消失。
                            if let failure = store.lastTurnError[role.id], !store.isRunning(role.id) {
                                HStack(alignment: .top, spacing: 8) {
                                    Image(systemName: "exclamationmark.circle.fill")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundStyle(RelayPalette.warning)
                                        .accessibilityHidden(true)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("执行失败")
                                            .font(.system(size: 12, weight: .semibold))
                                        Text(failure)
                                            .font(.system(size: 12))
                                            .foregroundStyle(RelayPalette.muted)
                                            .lineLimit(3)
                                    }
                                    Spacer(minLength: 8)
                                    // 复制失败原因（VS Code 错误通知复制的思路，
                                    // 和错误提示框复制错误信息同一条线）：横幅
                                    // 里原因只露三行，整段贴进 issue 或对话里
                                    // 问别的分支不用逐字敲。
                                    Button("复制原因") { _ = copyMessageText(failure) }
                                        .buttonStyle(.bordered)
                                        .controlSize(.small)
                                        .help("复制整段失败原因")
                                        .accessibilityLabel("复制失败原因")
                                    if store.canRetry(for: role.id) {
                                        Button("重新生成") { store.retryLastTurn(for: role.id) }
                                            .buttonStyle(.bordered)
                                            .controlSize(.small)
                                            .help("用同一条口令再生成一次")
                                            .accessibilityLabel("重新生成回复")
                                    }
                                }
                                .padding(12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(RelayPalette.warning.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
                            }
                            if store.isRunning(role.id) || refreshing {
                                HStack(alignment: .top, spacing: 10) {
                                    if store.isRunning(role.id) {
                                        RelayRoleAvatar(kind: role.kind, size: 31, presence: .working)
                                    } else {
                                        ProgressView().controlSize(.small).frame(width: 31)
                                    }
                                    VStack(alignment: .leading, spacing: 3) {
                                        // 执行中显示已用时间：跑了多久一眼看到，跑得久了就知道该等还是该停。
                                        if store.isRunning(role.id), let started = store.turnStartedAt[role.id] {
                                            TimelineView(.periodic(from: started, by: 1)) { context in
                                                Text("执行中 · \(RelayTime.elapsedString(from: started, now: context.date))")
                                                    .font(.system(size: 12))
                                                    .foregroundStyle(RelayPalette.muted)
                                            }
                                        } else {
                                            Text(store.isRunning(role.id) ? "执行中" : "读取会话历史")
                                                .font(.system(size: 12))
                                                .foregroundStyle(RelayPalette.muted)
                                        }
                                        if store.isRunning(role.id) {
                                            ForEach(store.turnActivity[role.id] ?? ["AI 正在思考…"], id: \.self) { step in
                                                Text(step)
                                                    .font(.system(size: 11))
                                                    .foregroundStyle(RelayPalette.muted)
                                            }
                                            // 流式进行中的部分回复：轮次结束或中止后由正式回复或保留的部分文本接替。
                                            if let partial = store.streamingText[role.id], !partial.trimmed.isEmpty {
                                                MarkdownMessageView(source: partial)
                                                    .equatable()
                                                    .padding(.top, 4)
                                            }
                                            Button("停止") { store.cancelTurn(for: role.id) }
                                                .buttonStyle(.bordered)
                                                .controlSize(.small)
                                                .padding(.top, 4)
                                                .help("中止本轮执行，已流出的回复会保留")
                                                .accessibilityLabel("停止执行")
                                        }
                                    }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            if let historyError {
                                Text(historyError)
                                    .font(.system(size: 12))
                                    .foregroundStyle(RelayPalette.warning)
                                    .textSelection(.enabled)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            Color.clear.frame(height: 1).id("end-of-conversation")
                        }
                        .background(GeometryReader { geo in
                            // 量整个内容容器的底端位置：LazyVStack 底部的锚点视图在上翻很远时
                            // 会被懒加载卸载，量容器本身则任何滚动位置都有值。
                            Color.clear.preference(
                                key: ScrollEndKey.self,
                                value: geo.frame(in: .named("conversation-scroll")).maxY)
                        })
                        .frame(maxWidth: 680)
                        .padding(.horizontal, 22)
                        .padding(.vertical, 22)
                        .frame(maxWidth: .infinity)
                    }
                    .coordinateSpace(name: "conversation-scroll")
                    .onAppear {
                        // 进对话默认看到最新消息；只在进入时无条件滚到底部。
                        viewportHeight = outer.size.height
                        proxy.scrollTo("end-of-conversation", anchor: .bottom)
                    }
                    .onAppear { jumpIfNeeded(proxy: proxy) }
                    .onChange(of: store.jumpToMessageID) { _, _ in jumpIfNeeded(proxy: proxy) }
                    // ⌘↑ / ⌘↓ 跳到对话顶部 / 底部：顶部滚到第一条显示的消息，
                    // 底部直接滚到对话末尾；被筛选藏起来的消息滚不到，和全局
                    // 搜索跳转是同一个限制。
                    .onChange(of: store.scrollConversationTopRequest) { _, _ in
                        if let first = displayedMessages.first { proxy.scrollTo(first.id, anchor: .top) }
                    }
                    .onChange(of: store.scrollConversationBottomRequest) { _, _ in
                        proxy.scrollTo("end-of-conversation", anchor: .bottom)
                    }
                    // 导出当前对话快捷键（⌘⇧X Markdown、⌘⌥⇧Y PDF、
                    // ⌘⇧W HTML、⌘⇧V 纯文本、⌘⇧K JSON）：走现成的
                    // 导出保存面板，和对话头导出菜单同一份内容；
                    // 五档共用一个 onChange，不拉长修饰链（链太长
                    // 类型检查超时）。
                    .onChange(of: [store.exportConversationRequest,
                                   store.exportConversationPDFRequest,
                                   store.exportConversationHTMLRequest,
                                   store.exportConversationPlainTextRequest,
                                   store.exportConversationJSONRequest]) { old, new in
                        if new[0] != old[0] {
                            exportConversation(format: .markdown)
                        } else if new[1] != old[1] {
                            exportConversation(format: .pdf)
                        } else if new[2] != old[2] {
                            exportConversation(format: .html)
                        } else if new[3] != old[3] {
                            exportConversation(format: .plainText)
                        } else if new[4] != old[4] {
                            exportConversation(format: .json)
                        }
                    }
                    // ⌘⇧O 导出全部交接记录：走现成的交接
                    // 导出保存面板，和交接面板“导出全部交接
                    // 记录”同一份内容，面板藏着时也能导。
                    .onChange(of: store.exportHandoffRecordsRequest) { _, _ in
                        exportHandoffRecords()
                    }
                    // ⌘⌥⇧Q 引用最后一条 AI 回复：引用块插进输入框
                    // 光标处接着写，和点回复旁的引用按钮同一条路，
                    // 原文 id 也跟着记，发送后能点引用跳回去。
                    .onChange(of: store.quoteLastReplyRequest) { _, _ in
                        if let reply = store.lastAssistantReply {
                            insertQuote(reply.text, messageID: reply.id)
                        }
                    }
                    // 对话头操作快捷键（⌘⌥⇧F 只看收藏等）：菜单
                    // 经 store 发请求，这里分发到对话头按钮同一套
                    // 状态；五项共用一个 onChange，不拉长修饰链。
                    .onChange(of: store.conversationHeaderRequest) { _, request in
                        handleConversationHeaderAction(request.action)
                    }
                    // 输入框与会话操作快捷键（⌘⌥⇧B 添加附件等）：
                    // 菜单经 store 发请求，这里分发到输入框按钮
                    // 同一套动作；几项共用一个 onChange。
                    .onChange(of: store.composerRequest) { _, request in
                        handleComposerAction(request.action)
                    }
                    // 最后一条消息操作快捷键（⌘⌥Q 引用口令等）：
                    // 菜单经 store 发请求，这里分发到消息旁按钮
                    // 同一套动作；几项共用一个 onChange。
                    .onChange(of: store.lastMessageRequest) { _, request in
                        handleLastMessageAction(request.action)
                    }
                    .onChange(of: outer.size.height) { _, height in viewportHeight = height }
                    .onPreferenceChange(ScrollEndKey.self) { maxY in
                        isNearBottom = ConversationScroll.isNearBottom(
                            endMaxY: Double(maxY), viewportHeight: Double(viewportHeight))
                    }
                    .onChange(of: historyKey) { _, _ in
                        if isNearBottom { proxy.scrollTo("end-of-conversation", anchor: .bottom) }
                    }
                    .onChange(of: messages.count) { _, _ in
                        if isNearBottom { proxy.scrollTo("end-of-conversation", anchor: .bottom) }
                    }
                    .onChange(of: store.isRunning(role.id)) { _, running in
                        if running, isNearBottom { proxy.scrollTo("end-of-conversation", anchor: .bottom) }
                    }
                    if !isNearBottom {
                        Button { proxy.scrollTo("end-of-conversation", anchor: .bottom) } label: {
                            Label("回到最新", systemImage: "arrow.down.to.line")
                                .font(.system(size: 12, weight: .medium))
                        }
                        .buttonStyle(.bordered)
                        .background(RelayPalette.pane, in: Capsule())
                        .padding(.bottom, 12)
                        .help("回到最新消息")
                        .accessibilityLabel("回到最新消息")
                    }
                }
                .overlay(alignment: .top) {
                    if searching { searchBar(proxy: proxy) }
                }
            }
        }
    }

    /// 对话头操作快捷键的分发：和点对话头按钮同一套状态，
    /// 只是入口换成菜单快捷键；action 为 nil 时什么都不做。
    private func handleConversationHeaderAction(_ action: ConversationHeaderAction?) {
        switch action {
        case .starredOnly:
            showingStarredOnly.toggle()
        case .speakerFilter:
            speakerFilter = speakerFilter.next
        case .expandLongMessages:
            expandAllLongMessages.toggle()
        case .collapseOldDays:
            toggleCollapseOldDays()
        case .copyConversation:
            copyConversation()
        case nil:
            break
        }
    }

    /// 输入框与会话操作快捷键的分发：和点输入框旁的按钮
    /// 同一套动作，只是入口换成菜单快捷键；action 为 nil
    /// 时什么都不做。正在发送附件时不重复弹面板，和回形针
    /// 按钮禁用同一口径。
    private func handleComposerAction(_ action: ComposerAction?) {
        switch action {
        case .addAttachment:
            if !sendingAttachments { chooseAttachments() }
        case .composerPreview:
            if !sendingAttachments {
                showingComposerPreview.toggle()
                // 回到编辑时把键盘焦点交回输入框接着打字，
                // 不用再按一次 ⌘L 或摸鼠标点回去。
                if !showingComposerPreview { focusRequest += 1 }
            }
        case .clearDraftAttachments:
            if !sendingAttachments { store.clearAttachments(for: role.id) }
        case .clearDraft:
            if !sendingAttachments {
                // 清空草稿文本：引用条和已发口令回忆下标
                // 一起清掉，免得引用 id 还跟着下一句走；
                // 焦点交回输入框接着敲。草稿附件不动。
                prompt = ""
                quotedMessageID = nil
                historyIndex = nil
                focusRequest += 1
            }
        case .refreshSession:
            if !refreshing, !store.isRunning(role.id) { historyReload += 1 }
        case nil:
            break
        }
    }

    /// 最后一条消息操作快捷键的分发：和点消息旁的按钮同一套
    /// 动作，只是入口换成菜单快捷键；action 为 nil 时什么
    /// 都不做。引用口令插的是显示口径正文，和点那条消息的
    /// 引用按钮同一口径，原文 id 也跟着记。
    private func handleLastMessageAction(_ action: LastMessageAction?) {
        switch action {
        case .quoteLastPrompt:
            if let prompt = store.lastOwnPrompt {
                insertQuote(messageText(prompt), messageID: prompt.id)
            }
        case .saveLastReply:
            if let reply = store.lastAssistantReply {
                saveLastReplyFile(messageText(reply))
            }
        case .editLastPrompt:
            // 填回显示口径正文、光标停末尾、焦点交回输入框，
            // 和右键“编辑后重新发送”同一条路；覆盖现有草稿。
            if let promptMessage = store.lastOwnPrompt,
               (promptMessage.attachments ?? []).isEmpty {
                let text = messageText(promptMessage)
                prompt = text
                cursor = NSRange(location: text.utf16.count, length: 0)
                focusRequest += 1
            }
        case nil:
            break
        }
    }

    /// 一键折起 / 展开全部旧日子：对话头按钮和 ⌘⌥⇧D 共用；
    /// 已经全折起来时全展开，否则把今天以外的天全折起来。
    private func toggleCollapseOldDays() {
        if allOldDaysCollapsed {
            collapsedDays.subtract(oldDayDates)
        } else {
            collapsedDays.formUnion(DayCollapse.collapseAll(oldDayDates))
        }
    }

    /// 全局搜索跳过来时滚到那条消息：目标在当前显示的消息里才滚，
    /// 滚完把目标清掉，免得下次切分支又滚一次；被发言人筛选或只看收藏
    /// 藏起来的消息滚不到，先放着，等筛选放开再说。
    private func jumpIfNeeded(proxy: ScrollViewProxy) {
        guard let id = store.jumpToMessageID, displayedMessages.contains(where: { $0.id == id }) else { return }
        scrollToMessage(id, proxy: proxy)
        store.jumpToMessageID = nil
        // 滚到的那条就是要看的，给它三秒淡色底：长对话里滚过去还得再找一遍，
        // 高亮一下就知道停在哪条上；⌘F 的当前匹配是另一套高亮，不冲突。
        jumpHighlightID = id
    }

    /// 对话内搜索条（Grokbot 的满胶囊形态）：敲字即筛，上下键在匹配之间跳，
    /// 不匹配的消息变淡，Esc 或叉号关闭并恢复原样。
    private func searchBar(proxy: ScrollViewProxy) -> some View {
        let found = searchMatches
        return HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(RelayPalette.muted)
                .accessibilityHidden(true)
            TextField("搜索对话与附件名…", text: $searchText)
                .textFieldStyle(.plain)
                .font(.system(size: 13))
                .focused($searchFocused)
                .onSubmit { jumpToMatch(proxy: proxy, direction: 1) }
                .onExitCommand { searching = false }
                .onChange(of: searchText) { _, newValue in
                    matchIndex = 0
                    // 跳转和计数同一口径：只在屏幕上显示的消息里找，
                    // 带上区分大小写、全词、只看有附件、只看已中止
                    // 四个选项；以前这里搜全部消息又不带选项，计数
                    // 说第一条在这、却滚到另一条被筛掉的消息上。
                    let found = ConversationSearch.matches(
                        in: displayedMessages, query: newValue, text: searchableMessageText,
                        options: ConversationSearch.Options(caseSensitive: searchCaseSensitive,
                                                            wholeWord: searchWholeWord,
                                                            attachmentsOnly: searchAttachmentsOnly,
                                                            cancelledOnly: searchCancelledOnly))
                    if let first = found.first { scrollToMessage(first.id, proxy: proxy) }
                }
            if !searchText.trimmed.isEmpty {
                Text(found.isEmpty ? "无匹配" : "\(matchIndex + 1) / \(found.count)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(RelayPalette.muted)
                    .monospacedDigit()
                // 清空：全局搜索框和 ⌘K 都有，搜完想换个词不用一个个删，
                // 点一下回到全部消息；searchText 的 onChange 已有 matchIndex
                // 归零和滚到第一条的逻辑，清空后自动跟着走。
                Button { searchText = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(RelayPalette.muted)
                }
                .buttonStyle(.plain)
                .help("清空搜索")
                // 搜索选项（VS Code / Xcode 的搜索选项思路）：搜代码标识符时
                // “Card” 和 “card” 是两个东西，“卡” 不该命中 “卡片”；两个
                // 开关都关着时和以前的行为一致。切选项后匹配变了，从第一条重数。
                Button { searchCaseSensitive.toggle() } label: {
                    Text("Aa")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(searchCaseSensitive ? RelayPalette.paper : RelayPalette.muted)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(searchCaseSensitive ? RelayPalette.ink : Color.clear, in: Capsule())
                }
                .buttonStyle(.plain)
                .help("区分大小写")
                .accessibilityLabel("区分大小写")
                Button { searchWholeWord.toggle() } label: {
                    Text("全词")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(searchWholeWord ? RelayPalette.paper : RelayPalette.muted)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(searchWholeWord ? RelayPalette.ink : Color.clear, in: Capsule())
                }
                .buttonStyle(.plain)
                .help("全词匹配：只找独立成词的命中")
                .accessibilityLabel("全词匹配")
                // 只看有附件（Slack 搜索按内容类型筛的思路，和
                // 全局搜索、收藏一览只看有附件同一条线）：记得
                // 某句话是跟着截图或文件一起发的时，只在带了
                // 附件的消息里找，匹配计数跟着走。
                Button { searchAttachmentsOnly.toggle() } label: {
                    HStack(spacing: 3) {
                        Image(systemName: "paperclip")
                            .font(.system(size: 9, weight: .semibold))
                        Text("附件")
                    }
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(searchAttachmentsOnly ? RelayPalette.paper : RelayPalette.muted)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(searchAttachmentsOnly ? RelayPalette.ink : Color.clear, in: Capsule())
                }
                .buttonStyle(.plain)
                .help("只在带了附件的消息里找")
                .accessibilityLabel("只看有附件的消息")
                // 只看已中止药丸：一轮跑一半中止后只留了半截回复，
                // 复盘时只在中止过的消息里找，和区分大小写、全词、
                // 只看有附件叠加，计数、跳转、高亮都跟着走；开关
                // 状态写在药丸上。
                Button { searchCancelledOnly.toggle() } label: {
                    HStack(spacing: 3) {
                        Image(systemName: "stop.circle")
                            .font(.system(size: 9, weight: .semibold))
                        Text("已中止")
                    }
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(searchCancelledOnly ? RelayPalette.paper : RelayPalette.muted)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(searchCancelledOnly ? RelayPalette.ink : Color.clear, in: Capsule())
                }
                .buttonStyle(.plain)
                .help("只在中止过的消息里找")
                .accessibilityLabel("只看已中止的消息")
                // 一键清除搜索选项（Linear 清除筛选的思路，和待处理
                // 总览、全局搜索、⌘K 一键清除筛选同一条线）：四个选项
                // 叠着开时想回到全看，点一下全关，不用一个一个点回去；
                // 搜索词不动。切选项的 onChange 会把匹配下标归零并滚到
                // 新的第一条，清除后自动跟着走。
                if ConversationSearch.Options(caseSensitive: searchCaseSensitive,
                                              wholeWord: searchWholeWord,
                                              attachmentsOnly: searchAttachmentsOnly,
                                              cancelledOnly: searchCancelledOnly).hasActiveOption {
                    Button("清除选项") {
                        searchCaseSensitive = false
                        searchWholeWord = false
                        searchAttachmentsOnly = false
                        searchCancelledOnly = false
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(RelayPalette.accent)
                    .help("清除全部搜索选项，搜索词不动")
                    .accessibilityLabel("清除搜索选项")
                }
                Button { jumpToMatch(proxy: proxy, direction: -1) } label: {
                    Label("上一个匹配", systemImage: "chevron.up").labelStyle(.iconOnly)
                }
                .buttonStyle(.plain)
                .disabled(found.isEmpty)
                .keyboardShortcut("g", modifiers: [.command, .shift])
                .help("上一个匹配 (⇧⌘G)")
                Button { jumpToMatch(proxy: proxy, direction: 1) } label: {
                    Label("下一个匹配", systemImage: "chevron.down").labelStyle(.iconOnly)
                }
                .buttonStyle(.plain)
                .disabled(found.isEmpty)
                .keyboardShortcut("g", modifiers: .command)
                .help("下一个匹配 (⌘G)")
            }
            Button { searching = false } label: {
                Label("关闭搜索", systemImage: "xmark").labelStyle(.iconOnly)
            }
            .buttonStyle(.plain)
            .help("关闭搜索 (Esc)")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(RelayPalette.pane, in: Capsule())
        .overlay { Capsule().strokeBorder(RelayPalette.line).allowsHitTesting(false) }
        .padding(.horizontal, 18)
        .padding(.top, 10)
        .onAppear { searchFocused = true }
        // 切搜索选项后匹配变了，从第一条重数并滚到新的第一条，
        // 和改搜索词是同一条路；以前只归零不滚动，计数变了
        // 画面还停在旧匹配上。
        .onChange(of: searchCaseSensitive) { _, _ in
            matchIndex = 0
            if let first = searchMatches.first { scrollToMessage(first.id, proxy: proxy) }
        }
        .onChange(of: searchWholeWord) { _, _ in
            matchIndex = 0
            if let first = searchMatches.first { scrollToMessage(first.id, proxy: proxy) }
        }
        .onChange(of: searchAttachmentsOnly) { _, _ in
            matchIndex = 0
            if let first = searchMatches.first { scrollToMessage(first.id, proxy: proxy) }
        }
        .onChange(of: searchCancelledOnly) { _, _ in
            matchIndex = 0
            if let first = searchMatches.first { scrollToMessage(first.id, proxy: proxy) }
        }
    }

    private func jumpToMatch(proxy: ScrollViewProxy, direction: Int) {
        let found = searchMatches
        guard !found.isEmpty else { return }
        matchIndex = direction > 0
            ? ConversationSearch.nextIndex(current: matchIndex, count: found.count)
            : ConversationSearch.previousIndex(current: matchIndex, count: found.count)
        scrollToMessage(found[matchIndex].id, proxy: proxy)
    }

    /// “N 条未读”分隔线（Slack / Telegram 的思路）：点开分支时第一条没看过的
    /// 消息上面画一条线，写几条未读，从哪开始是新的、不用猜。
    private func unreadDivider(count: Int) -> some View {
        HStack(spacing: 8) {
            Rectangle().fill(RelayPalette.line).frame(height: 1)
            Text("\(count) 条未读")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(RelayPalette.paper)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(RelayPalette.ink, in: Capsule())
            Rectangle().fill(RelayPalette.line).frame(height: 1)
        }
        .accessibilityLabel("\(count) 条未读消息，从这里开始是新的")
    }

    /// 日期分隔线（Slack / Telegram 的思路）：同一天只有一条药丸，
    /// 今天和昨天写中文，翻长对话时知道这句话是哪天的。
    /// 按天折叠（Notion / GitHub 的折叠分区思路）：长对话按天切开后，旧的
    /// 几天点一下分隔线就能折起来，只留日期和条数，翻历史不用一路滚过
    /// 几十条消息；今天不能折叠，正在进行的对话不能藏起来。
    @ViewBuilder
    private func daySeparator(_ group: MessageDays.Day) -> some View {
        let collapsed = collapsedDays.contains(group.date)
        let isToday = Calendar.current.isDate(group.date, inSameDayAs: Date())
        let label = collapsed ? "\(group.label) · \(group.messages.count) 条消息已折叠" : group.label
        let content = HStack(spacing: 8) {
            Rectangle().fill(RelayPalette.line).frame(height: 1)
            HStack(spacing: 4) {
                if !isToday {
                    Image(systemName: collapsed ? "chevron.right" : "chevron.down")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(RelayPalette.muted)
                        .accessibilityHidden(true)
                }
                Text(label)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(RelayPalette.muted)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(RelayPalette.pane, in: Capsule())
            Rectangle().fill(RelayPalette.line).frame(height: 1)
        }
        .padding(.vertical, 4)
        // 右键复制日期（Slack 日期分隔线的思路）：分隔线只写今天、昨天
        // 或月日，汇报里写这句话是哪天说的时右键直接抄完整年月日，
        // 不用对着日历换算。折叠按钮和今天的分隔线同一口径。
        .contextMenu {
            Button("复制日期") { _ = copyMessageText(MessageDays.fullLabel(for: group.date)) }
        }
        if isToday {
            content
        } else {
            Button { collapsedDays = DayCollapse.toggle(collapsedDays, day: group.date) } label: { content }
                .buttonStyle(.plain)
                .help(collapsed ? "展开\(group.label)的消息" : "折叠\(group.label)的消息")
                .accessibilityLabel(collapsed ? "展开\(group.label)，共 \(group.messages.count) 条消息" : "折叠\(group.label)")
        }
    }

    /// 滚到某条消息：那天折起来了先展开，行要等下一轮渲染才出来，这轮
    /// 滚不到地方；晚一拍再滚，做法和输入框聚焦的 DispatchQueue.main.async 同款。
    private func scrollToMessage(_ id: UUID, proxy: ScrollViewProxy) {
        let wasCollapsed = DayCollapse.day(of: id, in: displayedMessages)
            .map { collapsedDays.contains($0) } == true
        collapsedDays = DayCollapse.expandDay(of: id, in: displayedMessages, collapsed: collapsedDays)
        if wasCollapsed {
            DispatchQueue.main.async { proxy.scrollTo(id, anchor: .top) }
        } else {
            proxy.scrollTo(id, anchor: .top)
        }
    }

    /// 把当前对话导出成文件：Markdown、纯文本、JSON、HTML、PDF 五种格式，
    /// 选哪种都是一份完整的对话，附件只列名字，思路附在回复后。
    private enum ExportFormat { case markdown, plainText, json, html, pdf }

    private func exportConversation(format: ExportFormat = .markdown) {
        let payload: Data
        let fileExtension: String
        let contentType: UTType
        switch format {
        case .markdown:
            payload = Data(ConversationExport.markdown(projectName: project.name, role: role,
                                                       messages: messages, displayText: messageText,
                                                       cards: project.cards,
                                                       roleName: { project.role($0)?.name ?? "" }).utf8)
            fileExtension = "md"
            contentType = UTType(filenameExtension: "md") ?? .plainText
        case .plainText:
            payload = Data(ConversationExport.plainText(projectName: project.name, role: role,
                                                        messages: messages, displayText: messageText,
                                                        cards: project.cards,
                                                        roleName: { project.role($0)?.name ?? "" }).utf8)
            fileExtension = "txt"
            contentType = .plainText
        case .json:
            payload = Data(ConversationExport.json(projectName: project.name, role: role,
                                                   messages: messages, displayText: messageText,
                                                   cards: project.cards,
                                                   roleName: { project.role($0)?.name ?? "" }).utf8)
            fileExtension = "json"
            contentType = .json
        case .html:
            payload = Data(ConversationExport.html(projectName: project.name, role: role,
                                                   messages: messages, displayText: messageText,
                                                   cards: project.cards,
                                                   roleName: { project.role($0)?.name ?? "" }).utf8)
            fileExtension = "html"
            contentType = UTType(filenameExtension: "html") ?? .plainText
        case .pdf:
            // PDF 和上面三档共用同一份 Markdown 正文：标题、正文、时间、
            // 收藏标记和交接卡都在里面，版式由 ConversationPDF 定。
            let text = ConversationExport.markdown(projectName: project.name, role: role,
                                                   messages: messages, displayText: messageText,
                                                   cards: project.cards,
                                                   roleName: { project.role($0)?.name ?? "" })
            guard let pdf = ConversationPDF.data(markdown: text, title: "\(project.name) — \(role.name)") else {
                store.errorMessage = "导出 PDF 失败：对话内容为空。"
                return
            }
            payload = pdf
            fileExtension = "pdf"
            contentType = .pdf
        }
        let panel = NSSavePanel()
        panel.nameFieldStringValue = ConversationExport.filename(base: "\(project.name)-\(role.name)",
                                                                fileExtension: fileExtension)
        panel.allowedContentTypes = [contentType]
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try payload.write(to: url, options: .atomic)
        } catch {
            store.errorMessage = "导出失败：\(error.localizedDescription)"
        }
    }

    /// 只导出当前筛选的消息：和只导出收藏同一份路子，只是消息先按屏幕上
    /// 的筛选（发言人 / 只看收藏）筛过一遍；交接卡不跟进去，筛出来的
    /// 内容本身就是要发给别人看的那几条。
    private func exportFiltered() {
        let filtered = displayedMessages
        guard !filtered.isEmpty else { return }
        let text = ConversationExport.markdown(projectName: project.name, role: role,
                                               messages: filtered, displayText: messageText,
                                               cards: [],
                                               roleName: { project.role($0)?.name ?? "" })
        let panel = NSSavePanel()
        panel.nameFieldStringValue = ConversationExport.filename(base: "\(project.name)-\(role.name)-筛选",
                                                                fileExtension: "md")
        panel.allowedContentTypes = [UTType(filenameExtension: "md") ?? .plainText]
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try text.write(to: url, atomically: true, encoding: .utf8)
        } catch {
            store.errorMessage = "导出失败：\(error.localizedDescription)"
        }
    }

    /// 只导出收藏的消息：和整段导出同一份 Markdown（带时间与思路），
    /// 只是消息先按星标筛过一遍；交接卡不跟进去，收藏的要点本身就是内容。
    private func exportStarred() {
        let starred = ConversationExport.starredMessages(in: messages)
        guard !starred.isEmpty else { return }
        let text = ConversationExport.markdown(projectName: project.name, role: role,
                                               messages: starred, displayText: messageText,
                                               cards: [],
                                               roleName: { project.role($0)?.name ?? "" })
        let panel = NSSavePanel()
        panel.nameFieldStringValue = ConversationExport.filename(base: "\(project.name)-\(role.name)-收藏",
                                                                fileExtension: "md")
        panel.allowedContentTypes = [UTType(filenameExtension: "md") ?? .plainText]
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try text.write(to: url, atomically: true, encoding: .utf8)
        } catch {
            store.errorMessage = "导出失败：\(error.localizedDescription)"
        }
    }

    /// 导出全部交接记录：和交接面板“导出全部交接记录”同一份内容
    /// （待处理最老优先在前、记录最新优先在后），只是不用先打开
    /// 面板；⌘⇧O 触发，面板藏着时也能导。
    private func exportHandoffRecords() {
        let cards = project.awaitingCards() + project.historyCards()
        guard !cards.isEmpty else { return }
        let text = CardExport.markdown(projectName: project.name, cards: cards,
                                       roleName: { project.role($0)?.name })
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "\(project.name)-交接记录.md"
        panel.allowedContentTypes = [UTType(filenameExtension: "md") ?? .plainText]
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try text.write(to: url, atomically: true, encoding: .utf8)
        } catch {
            store.errorMessage = "导出失败：\(error.localizedDescription)"
        }
    }

    /// 把当前对话全文复制到剪贴板：和导出 Markdown 是同一份内容（带时间、
    /// 收藏标记、思路与交接卡），只是不走保存面板，贴到别处核对更快。
    private func copyConversation() {
        let text = ConversationExport.markdown(projectName: project.name, role: role,
                                               messages: messages, displayText: messageText,
                                               cards: project.cards,
                                               roleName: { project.role($0)?.name ?? "" })
        copiedConversation = copyMessageText(text)
        guard copiedConversation else { return }
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(2))
            copiedConversation = false
        }
    }

    private func userMessage(_ message: RelayMessage) -> some View {
        let text = messageText(message)
        // 存为常用口令时要存的正文：开头的引用块先剥掉，只剩引用块时为空。
        let templateBody = PromptTemplates.bodyForSaving(from: text)
        return VStack(alignment: .leading, spacing: 7) {
            // 引用原文（Slack / ChatGPT 的引用回复思路）：这条消息是回哪句
            // 的，点一下跳回原文那条，三秒高亮标出来；原文被筛选藏起来或
            // 清空对话删掉了就跳不过去，不显示，免得点一下没反应。
            if let quoteID = message.quoteID,
               let quoted = displayedMessages.first(where: { $0.id == quoteID }) {
                Button { store.jumpToMessage(quoteID, in: role.id) } label: {
                    Label("引用原文「\(MessageQuote.stripLabel(messageText(quoted)))」",
                          systemImage: "arrow.uturn.left")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(RelayPalette.paper.opacity(0.85))
                        .lineLimit(1)
                }
                .buttonStyle(.borderless)
                .help("跳到引用的那条原文")
                .accessibilityLabel("跳到引用的原文")
                // 右键复制引用原文（Slack 引用复制的思路）：芯片上只露
                // 首行，想把原文整段贴到别处不用先跳过去再找那条复制。
                .contextMenu {
                    Button("复制引用原文") { _ = copyMessageText(messageText(quoted)) }
                }
            }
            if !text.isEmpty {
                FoldableMessage(source: text, inverted: true, forceExpanded: expandAllLongMessages)
            }
            SentAttachmentStrip(attachments: message.attachments ?? [], store: store)
            HStack(spacing: 10) {
                Button { store.toggleStarred(messageID: message.id, for: role.id) } label: {
                    Label(message.starred ? "取消收藏" : "收藏消息",
                          systemImage: message.starred ? "star.fill" : "star")
                        .labelStyle(.iconOnly)
                        .font(.system(size: 11, weight: .medium))
                        .frame(width: 22, height: 22, alignment: .center)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.borderless)
                .foregroundStyle(message.starred ? RelayPalette.accent : RelayPalette.paper.opacity(0.75))
                .help(message.starred ? "取消收藏这条消息" : "收藏这条消息")
                .accessibilityLabel(message.starred ? "取消收藏这条消息" : "收藏这条消息")
                Button("引用") { insertQuote(messageText(message), messageID: message.id) }
                    .buttonStyle(.borderless)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(RelayPalette.paper.opacity(0.75))
                    .help("把这条消息引用到输入框")
                    .accessibilityLabel("引用这条消息")
                // 上一轮失败时最后一条是用户消息，AI 回复旁的“重新生成”够不到，
                // 在这里也放一个：用同一条口令再跑一次，不重复写用户消息。
                if message.id == messages.last?.id && store.canRetry(for: role.id) {
                    Button("重新生成") { store.retryLastTurn(for: role.id) }
                        .buttonStyle(.borderless)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(RelayPalette.paper.opacity(0.75))
                        .help("上一轮没有返回回复，用同一条口令再生成一次")
                        .accessibilityLabel("重新生成回复")
                }
                Spacer(minLength: 0)
                // 消息时刻：几点发的写在操作行末尾，翻对话时不用猜时间。
                Text(RelayTime.clockString(from: message.created))
                    .font(.system(size: 10))
                    .foregroundStyle(RelayPalette.paper.opacity(0.6))
                    .help(RelayTime.fullString(from: message.created))
                    .accessibilityLabel("发送于 \(RelayTime.clockString(from: message.created))")
            }
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 10)
        .background(RelayPalette.ink, in: RoundedRectangle(cornerRadius: 17))
        .frame(maxWidth: 470, alignment: .trailing)
        .frame(maxWidth: .infinity, alignment: .trailing)
        // 右键菜单（Slack / Telegram 的思路）：悬停按钮要摸到才出现，触控板用户
        // 右键一点就能复制、引用、收藏，不用先把鼠标挪到操作行上。
        .contextMenu {
            Button("复制文本") { _ = copyMessageText(text) }
            // 保存口令为文件（和 AI 回复“保存回复为文件”同一条线）：
            // 长口令想留一份到项目文档里时，右键直接存成 Markdown，
            // 不用先复制再新建文件粘贴；存的是显示口径的正文。
            Button("保存口令为文件…") { savePrompt(text) }
            Button("引用这条消息") { insertQuote(messageText(message), messageID: message.id) }
            // 编辑后重新发送（Slack / ChatGPT 的改口令思路）：口令里有个错别字
            // 或想换个说法，不用整条重敲，原文填回输入框改几个字就能发；
            // 只对纯文本消息开这个口，带附件的消息改了文字附件就丢了，先不给。
            if (message.attachments ?? []).isEmpty {
                Button("编辑后重新发送") {
                    prompt = text
                    cursor = NSRange(location: text.utf16.count, length: 0)
                    focusRequest += 1
                }
            }
            // 存为常用口令（Raycast Snippets 的思路）：这句口令以后还要
            // 反复发时，右键直接存成模板，标题先用正文首行，在模板管理
            // 里还能改；已经存过的同一句不再给，免得攒出重复模板。
            if !templateBody.isEmpty,
               !PromptTemplates.alreadySaved(body: templateBody, in: store.data.promptTemplates) {
                Button("存为常用口令") {
                    store.saveTemplate(PromptTemplate(
                        title: PromptTemplates.suggestedTitle(from: templateBody),
                        body: templateBody))
                }
            }
            Button(message.starred ? "取消收藏" : "收藏消息") {
                store.toggleStarred(messageID: message.id, for: role.id)
            }
            // 复制发送时刻（Slack 复制消息时间的思路）：汇报里写这句
            // 口令是哪天几点发的时右键直接抄完整日期时间，和时刻悬停
            // 显示同一口径，不用对着悬停浮层敲。
            Button("复制发送时刻") { _ = copyMessageText(RelayTime.fullString(from: message.created)) }
        }
    }

    private func handoffMessage(_ message: RelayMessage, cardIDs: [UUID]) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            FoldableMessage(source: message.text, forceExpanded: expandAllLongMessages)
            SentAttachmentStrip(attachments: message.attachments ?? [], store: store)
            ForEach(cardIDs, id: \.self) { id in
                if let card = project.cards.first(where: { $0.id == id }),
                   let target = project.role(card.target) {
                    Button { openCard(id) } label: {
                        Label("@\(target.name) · \(card.status.title)", systemImage: "arrow.up.right")
                            .font(.system(size: 11, weight: .medium))
                    }
                    .buttonStyle(.borderless)
                    .foregroundStyle(RelayPalette.accent)
                }
            }
            HStack(spacing: 10) {
                Button { store.toggleStarred(messageID: message.id, for: role.id) } label: {
                    Label(message.starred ? "取消收藏" : "收藏消息",
                          systemImage: message.starred ? "star.fill" : "star")
                        .labelStyle(.iconOnly)
                        .font(.system(size: 11, weight: .medium))
                        .frame(width: 22, height: 22, alignment: .center)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.borderless)
                .foregroundStyle(message.starred ? RelayPalette.accent : RelayPalette.muted)
                .help(message.starred ? "取消收藏这条消息" : "收藏这条消息")
                .accessibilityLabel(message.starred ? "取消收藏这条消息" : "收藏这条消息")
                Button("引用") { insertQuote(messageText(message), messageID: message.id) }
                    .buttonStyle(.borderless)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(RelayPalette.accent)
                    .help("把这条交接消息引用到输入框")
                    .accessibilityLabel("引用这条消息")
                Spacer(minLength: 0)
                // 消息时刻：几点发的写在操作行末尾，翻对话时不用猜时间。
                Text(RelayTime.clockString(from: message.created))
                    .font(.system(size: 10))
                    .foregroundStyle(RelayPalette.muted)
                    .help(RelayTime.fullString(from: message.created))
                    .accessibilityLabel("发送于 \(RelayTime.clockString(from: message.created))")
            }
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 10)
        .background(RelayPalette.accentWash, in: RoundedRectangle(cornerRadius: 17))
        .frame(maxWidth: 470, alignment: .trailing)
        .frame(maxWidth: .infinity, alignment: .trailing)
        // 右键菜单：同用户消息，复制、引用、收藏都在右键里，不用先摸悬停按钮。
        .contextMenu {
            Button("复制文本") { _ = copyMessageText(messageText(message)) }
            Button("引用这条消息") { insertQuote(messageText(message), messageID: message.id) }
            Button(message.starred ? "取消收藏" : "收藏消息") {
                store.toggleStarred(messageID: message.id, for: role.id)
            }
            // 复制发送时刻：同用户消息，完整日期时间和时刻悬停同一口径。
            Button("复制发送时刻") { _ = copyMessageText(RelayTime.fullString(from: message.created)) }
        }
    }

    private var conversationIntro: some View {
        VStack(spacing: 12) {
            RelayRoleAvatar(kind: role.kind, size: 88, reactsToHover: !role.archived)
                .padding(.bottom, 3)
            Text(role.sessionID == nil ? "与\(role.name)开始对话" : "会话暂无可显示消息")
                .font(.system(size: 29, weight: .semibold))
                .tracking(-0.8)
                .accessibilityAddTraits(.isHeader)
            if role.sessionID == nil && role.provider != .compatible && !role.archived {
                Text("连接已有会话，或直接发出第一条消息。")
                    .font(.system(size: 13))
                    .foregroundStyle(RelayPalette.muted)
                Button("绑定已有会话", action: settings)
                    .relayAction()
                    .padding(.top, 3)
            }
            // 快捷开场（Slack / ChatGPT 的新手引导）：新分支第一句话不知道从哪写起，
            // 点一下建议就填进输入框，改几个字就能发；只是填文本，发送前仍由用户确认。
            if !role.archived {
                VStack(spacing: 8) {
                    ForEach(ConversationStarters.suggestions(for: role.kind), id: \.self) { suggestion in
                        Button {
                            prompt = suggestion
                            cursor = NSRange(location: suggestion.utf16.count, length: 0)
                            focusRequest += 1
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "sparkles")
                                    .font(.system(size: 11, weight: .medium))
                                    .accessibilityHidden(true)
                                Text(suggestion)
                                    .lineLimit(2)
                                    .multilineTextAlignment(.leading)
                            }
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(RelayPalette.ink)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .frame(maxWidth: 460, alignment: .leading)
                            .background(RelayPalette.pane, in: Capsule())
                            .overlay { Capsule().strokeBorder(RelayPalette.line).allowsHitTesting(false) }
                        }
                        .buttonStyle(.plain)
                        .help("点一下把这句填进输入框，改几个字就能发")
                        .accessibilityLabel("试试：\(suggestion)")
                        // 右键复制开场白（ChatGPT 建议复制的思路）：
                        // 这句想贴到别的分支或文档里，不用先填进输入框
                        // 再全选复制，右键直接抄走原文。
                        .contextMenu {
                            Button("复制开场白") { _ = copyMessageText(suggestion) }
                        }
                    }
                }
                .padding(.top, 10)
            }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 46)
    }

    private var composer: some View {
        let handoff = ConversationMentions.handoff(in: prompt, recipients: mentionRecipients)
        let preparesCards = !handoff.targetIDs.isEmpty
        // 任何角色的 @提及都由当前 AI 先理解再生成待确认卡。
        let aiMediatedHandoff = preparesCards
        return VStack(alignment: .leading, spacing: 5) {
            if let slash = activeSlash, !sendingAttachments, !showingComposerPreview {
                slashSuggestions(slash.commands, range: slash.range)
                    .padding([.horizontal, .top], 10)
            }
            if let query = activeMention, !sendingAttachments, !showingComposerPreview {
                mentionSuggestions(query)
                    .padding([.horizontal, .top], 10)
            }
            // @ 提及接收方提示：口令一长就容易忘了 @ 的是谁，发送按钮只写
            // “让 AI 生成交接”，没写给谁；这里把接收方列出来，发送前看一眼，
            // 不用等 AI 建了卡才发现提错了人。
            if preparesCards, let summary = ConversationMentions.targetSummary(
                for: prompt, in: project, excluding: role.id) {
                HStack(spacing: 5) {
                    Image(systemName: "at")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(RelayPalette.accent)
                        .accessibilityHidden(true)
                    Text(summary)
                        .font(.system(size: 12))
                        .foregroundStyle(RelayPalette.muted)
                        .lineLimit(1)
                }
                .padding(.horizontal, 11)
                .padding(.top, 9)
                .accessibilityLabel(summary)
            }
            // 模型不可用时输入框直接拦住（和侧边栏警告同一条判断）：侧边栏
            // 写了警告，输入框里还能照常发、点了才弹错，等于没拦住；这里
            // 写明原因、发送按钮一起禁用，点“分支设置…”直接去修。
            if let reason = ModelAvailability.sendBlockedReason(for: role, catalog: store.modelCatalog) {
                HStack(spacing: 5) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(RelayPalette.warning)
                        .accessibilityHidden(true)
                    Text("发不出去：\(reason)，先在分支设置里修好。")
                        .font(.system(size: 12))
                        .foregroundStyle(RelayPalette.warning)
                        .lineLimit(1)
                    Spacer(minLength: 4)
                    Button("分支设置…", action: settings)
                        .buttonStyle(.borderless)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(RelayPalette.accent)
                        .help("打开分支设置，重新选择模型")
                        .accessibilityLabel("打开分支设置")
                }
                .padding(.horizontal, 11)
                .padding(.top, 9)
            }
            if !attachmentDrafts.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    DraftAttachmentStrip(drafts: attachmentDrafts,
                                         remove: { store.removeAttachment($0, from: role.id) },
                                         removeAll: { store.clearAttachments(for: role.id) })
                        .disabled(sendingAttachments)
                    // 草稿附件总计：贴了几张、共多大、离 40 MB 上限还有多远，
                    // 快到上限用警告色，别等到发送时才报超了。
                    Text(AttachmentSize.draftSummary(count: attachmentDrafts.count,
                                                     totalBytes: draftAttachmentTotalBytes))
                        .font(.system(size: 11))
                        .foregroundStyle(AttachmentSize.isNearLimit(totalBytes: draftAttachmentTotalBytes)
                                         ? RelayPalette.warning : RelayPalette.muted)
                }
                .padding(.horizontal, 11)
                .padding(.top, 9)
            }
            if !queued.isEmpty {
                queuedStrip
                    .padding(.horizontal, 11)
                    .padding(.top, 9)
            }
            if quotedMessage != nil {
                quoteStrip
            }
            ZStack(alignment: .topLeading) {
                if showingComposerPreview {
                    // 预览（GitHub 评论框的预览思路）：只读渲染，点“编辑”或
                    // 预览按钮回到输入框；空输入框没东西可看，直接显示占位文案。
                    if prompt.trimmed.isEmpty {
                        Text("发给\(role.name)…")
                            .font(.system(size: 14))
                            .foregroundStyle(RelayPalette.muted)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    } else {
                        ScrollView {
                            MarkdownMessageView(source: prompt)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .frame(height: composerHeight)
                    }
                } else {
                    if prompt.isEmpty {
                        Text("发给\(role.name)…")
                            .font(.system(size: 14))
                            .foregroundStyle(RelayPalette.muted)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                    ComposerTextView(
                        text: $prompt, selection: $cursor, placeholder: "发给\(role.name)",
                        focusRequest: focusRequest, onCommand: handleCommand, onSubmit: sendPrompt,
                        acceptsEdits: !sendingAttachments, onFiles: addFiles, onImage: addImage,
                        onDragTarget: { editorDragTarget = $0 },
                        onHeight: { composerHeight = $0 },
                        enterSends: store.enterSends
                    )
                    .frame(height: composerHeight)
                }
            }
            .padding(.horizontal, 13)
            .padding(.top, 11)
            HStack(spacing: 8) {
                Button(action: chooseAttachments) {
                    Label("添加附件", systemImage: "paperclip").labelStyle(.iconOnly)
                }
                .relayAction()
                .disabled(sendingAttachments || attachmentDrafts.count >= AttachmentDraft.maximumCount)
                .help("添加文件，也可以拖入文件或用 ⌘V 粘贴截图")
                Button(action: beginMention) {
                    Label("提及会话", systemImage: "at").labelStyle(.iconOnly)
                }
                .relayAction()
                .disabled(mentionRecipients.isEmpty || sendingAttachments)
                .help("提及当前项目的会话")
                Menu {
                    ForEach(store.data.promptTemplates) { template in
                        Button(template.title) { insertTemplate(template) }
                    }
                    if !store.data.promptTemplates.isEmpty { Divider() }
                    Button("管理口令模板…") { store.showTemplates = true }
                } label: {
                    Label("口令模板", systemImage: "text.badge.plus").labelStyle(.iconOnly)
                }
                .relayAction()
                .disabled(sendingAttachments)
                .help("插入一条常用口令模板")
                if role.kind == .requirement {
                    Button("子需求交接", action: prepareHandoff)
                        .buttonStyle(.borderless)
                        .disabled(store.isRunning(role.id))
                }
                Spacer(minLength: 2)
                if attachmentLoads > 0 {
                    ProgressView()
                        .controlSize(.small)
                        .accessibilityLabel("正在添加附件")
                        .help("正在读取附件")
                }
                // Markdown 预览开关（GitHub 评论框的预览思路）：口令里的代码块
                // 和列表发出前看一眼渲染效果；预览时只读，发送按钮照常能用。
                Button { showingComposerPreview.toggle() } label: {
                    Label(showingComposerPreview ? "编辑" : "预览",
                          systemImage: showingComposerPreview ? "pencil" : "eye")
                        .font(.system(size: 12, weight: .medium))
                }
                .buttonStyle(.borderless)
                .foregroundStyle(showingComposerPreview ? RelayPalette.accent : RelayPalette.muted)
                .disabled(sendingAttachments)
                .help(showingComposerPreview ? "回到编辑输入框" : "预览口令的 Markdown 渲染效果")
                .accessibilityLabel(showingComposerPreview ? "回到编辑" : "预览 Markdown")
                quickModelMenu
                Button(action: sendPrompt) {
                    Label(store.isRunning(role.id) ? "排队发送" : (preparesCards ? "让 AI 生成交接" : "发送"),
                          systemImage: preparesCards ? "arrow.up.right" : "arrow.up")
                        .fixedSize()
                }
                .relayAction(prominent: true)
                .disabled(attachmentLoads > 0 || (attachmentDrafts.isEmpty
                    && prompt.trimmed.isEmpty)
                    || ModelAvailability.sendBlockedReason(for: role, catalog: store.modelCatalog) != nil)
                .help(store.isRunning(role.id)
                    ? "当前轮次结束后自动发送，不用等在原地（\(queueKeyHint)）"
                    : (aiMediatedHandoff
                        ? "让当前 AI 理解请求后生成待确认交接，仍需你审核卡内容、确认后才发送（\(sendKeyHint)）"
                        : "发送消息（\(sendKeyHint)）"))
            }
            .padding([.horizontal, .bottom], 10)
        }
        .relayGlass(in: RoundedRectangle(cornerRadius: 21))
        .overlay {
            let isDropTarget = editorDragTarget || composerDragTarget
            RoundedRectangle(cornerRadius: 21)
                .strokeBorder(isDropTarget ? RelayPalette.accent : RelayPalette.line, lineWidth: isDropTarget ? 2 : 1)
                .allowsHitTesting(false)
        }
        .onDrop(of: [.fileURL], isTargeted: $composerDragTarget, perform: acceptFiles)
        .frame(maxWidth: 680)
        .padding(.horizontal, 18)
        .padding(.bottom, 18)
        .onAppear { focusRequest += 1 }
        .onChange(of: store.focusComposerRequest) { _, _ in focusRequest += 1 }
        .onChange(of: prompt) { _, _ in resetSuggestions() }
        .onChange(of: cursor) { _, _ in resetSuggestions() }
    }

    private var quickModelMenu: some View {
        let choices = store.modelCatalog.choices(for: role.provider)
        let current = role.modelSelection
        return Menu {
            ForEach(choices) { choice in
                Button {
                    store.switchModel(choice.selection, for: role.id)
                } label: {
                    if choice.selection == current {
                        Label(choice.title, systemImage: "checkmark")
                    } else {
                        Text(choice.title)
                    }
                }
            }
            if !choices.isEmpty { Divider() }
            // 没有可用模型：菜单里只剩“下一个模型”和“分支设置…”，不写
            // 一句会以为是菜单没加载出来；写明了就知道要去模型配置里启用。
            if choices.isEmpty {
                Text("没有可用模型")
                    .foregroundStyle(RelayPalette.muted)
            }
            // 下一个模型（Raycast 循环切换的思路）：不用在列表里一个个找，
            // 点一下就换到下一个，绕一圈回到开头。
            Button("下一个模型") { store.cycleModel() }
            Button("分支设置…", action: settings)
        } label: {
            HStack(spacing: 5) {
                Text(role.model.isEmpty ? (role.provider == .compatible ? "选择模型" : role.provider.title) : role.model)
                    .lineLimit(1)
                    .truncationMode(.middle)
                Image(systemName: "chevron.down").font(.system(size: 8, weight: .semibold))
            }
            .font(.system(size: 12, weight: .medium))
            .padding(.horizontal, 7)
            .padding(.vertical, 4)
            .frame(maxWidth: 146)
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .fixedSize(horizontal: true, vertical: false)
        .disabled(store.isRunning(role.id))
        .help("切换当前分支的模型")
        .accessibilityLabel("切换模型")
        .accessibilityValue(role.model.isEmpty ? "提供方默认" : role.model)
    }

    private var mentionRecipients: [RelayRole] {
        ConversationMentions.eligible(in: project, excluding: role.id)
    }

    private var activeMention: ConversationMentions.Query? {
        guard !hideSuggestions,
              let query = ConversationMentions.query(in: prompt, at: cursor, recipients: mentionRecipients),
              !query.recipients.isEmpty else { return nil }
        return query
    }

    /// 光标前的 `/xxx` 对应的指令列表；斜杠不在行首或空白后、或斜杠后带空白时不唤出。
    /// 常用口令模板也一起进建议，敲 `/` 加标题里的词就能选，不用摸鼠标点模板菜单。
    private var activeSlash: (range: NSRange, commands: [SlashCommand])? {
        guard !hideSlash,
              let found = SlashCommands.query(in: prompt, at: cursor) else { return nil }
        let commands = SlashCommands.matching(found.query, templates: store.data.promptTemplates)
        return commands.isEmpty ? nil : (found.range, commands)
    }

    private func slashSuggestions(_ commands: [SlashCommand], range: NSRange) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text("快捷指令与常用口令：选一个把模板填进输入框")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(RelayPalette.muted)
                .padding(.horizontal, 7)
                .padding(.top, 3)
            ForEach(Array(commands.enumerated()), id: \.element.id) { index, command in
                Button { chooseSlash(command, range: range) } label: {
                    HStack(spacing: 7) {
                        Text(command.name)
                            .font(.system(size: 12, weight: .semibold))
                        Text(command.hint)
                            .font(.system(size: 11))
                            .foregroundStyle(RelayPalette.muted)
                            .lineLimit(1)
                        Spacer()
                    }
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .contentShape(Rectangle())
                }
                .buttonStyle(RelayRowStyle(selected: index == slashIndex))
                // 鼠标悬停的行和键盘选中的行是同一行：只用鼠标点没问题，但
                // 悬停后按回车会选中键盘记住的另一行；悬停就同步下标，
                // 回车选的就是鼠标下面那一行。
                .onHover { if $0 { slashIndex = index } }
                .accessibilityLabel(command.name + "，" + command.hint)
                // 右键复制模板正文（Raycast Snippets 复制片段的思路，
                // 和口令模板右键复制正文同一条线）：这条模板想贴到
                // 别处，不用先填进输入框再全选复制。
                .contextMenu {
                    Button("复制模板正文") { _ = copyMessageText(command.template) }
                }
            }
        }
        .padding(5)
        .background(RelayPalette.pane, in: RoundedRectangle(cornerRadius: 11))
    }

    private func chooseSlash(_ command: SlashCommand, range: NSRange) {
        guard let selection = Range(range, in: prompt) else { return }
        replaceInput(selection, with: command.template)
        hideSlash = true
    }

    /// 输入框的命令键：先分给斜杠指令和 @提及，最后分给上箭头找回口令。
    private func handleCommand(_ command: Selector) -> Bool {
        if handleSlashCommand(command) { return true }
        if mentionCommand(command) { return true }
        return historyCommand(command)
    }

    /// 输入框为空时 ↑ 找回上一条发过的口令，↓ 回到更新的或清空。
    /// 只在输入框为空时拦截，多行文本里的 ↑↓ 仍是正常移动光标。
    private func historyCommand(_ command: Selector) -> Bool {
        switch command {
        case #selector(NSResponder.moveUp(_:)):
            guard prompt.trimmed.isEmpty, !sentHistory.isEmpty else { return false }
            let index = historyIndex.map { max($0 - 1, 0) } ?? (sentHistory.count - 1)
            historyIndex = index
            prompt = sentHistory[index]
            cursor = NSRange(location: prompt.utf16.count, length: 0)
            focusRequest += 1
        case #selector(NSResponder.moveDown(_:)):
            guard let index = historyIndex else { return false }
            if index + 1 < sentHistory.count {
                historyIndex = index + 1
                prompt = sentHistory[index + 1]
            } else {
                historyIndex = nil
                prompt = ""
            }
            cursor = NSRange(location: prompt.utf16.count, length: 0)
            focusRequest += 1
        default: return false
        }
        return true
    }

    private func handleSlashCommand(_ command: Selector) -> Bool {
        guard let slash = activeSlash else { return false }
        let total = slash.commands.count
        switch command {
        case #selector(NSResponder.moveDown(_:)):
            slashIndex = (slashIndex + 1) % total
        case #selector(NSResponder.moveUp(_:)):
            slashIndex = (slashIndex + total - 1) % total
        case #selector(NSResponder.insertNewline(_:)), #selector(NSResponder.insertTab(_:)):
            chooseSlash(slash.commands[min(slashIndex, total - 1)], range: slash.range)
        case #selector(NSResponder.cancelOperation(_:)):
            hideSlash = true
        default: return false
        }
        return true
    }

    private func mentionSuggestions(_ query: ConversationMentions.Query) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text("提及会话后，由当前 AI 理解请求再生成待确认交接")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(RelayPalette.muted)
                .padding(.horizontal, 8)
                .padding(.top, 5)
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 2) {
                        ForEach(Array(query.recipients.enumerated()), id: \.element.id) { index, target in
                            Button { chooseMention(target, range: query.range) } label: {
                                HStack(spacing: 7) {
                                    RelayRoleAvatar(kind: target.kind, size: 22)
                                    VStack(alignment: .leading, spacing: 1) {
                                        Text(target.name).lineLimit(1)
                                        // 分支备注（⌘K 快速切换行同款）：名字相似的分支靠
                                        // 备注分清，提及之前就知道提的是哪个；没写备注时不占地方。
                                        if !target.note.trimmed.isEmpty {
                                            Text(target.note)
                                                .font(.system(size: 10))
                                                .foregroundStyle(RelayPalette.muted)
                                                .lineLimit(1)
                                        }
                                    }
                                    Spacer()
                                    // 正在执行（⌘K 快速切换行同款）：提过去的口令要排队等
                                    // 它跑完这一轮，不先说明白，点了才发现要等。
                                    if store.isRunning(target.id) {
                                        HStack(spacing: 4) {
                                            Circle()
                                                .fill(RelayPalette.accent)
                                                .frame(width: 6, height: 6)
                                                .accessibilityHidden(true)
                                            Text("执行中")
                                                .font(.system(size: 11))
                                                .foregroundStyle(RelayPalette.accent)
                                        }
                                    }
                                    // 待确认数（⌘K 快速切换行同款）：提过去之前就知道这个
                                    // 分支有没有卡等着审，有卡先审卡再提新口令，不用提过去
                                    // 才发现前面还有没审的；没有时不占地方。
                                    let pending = project.pendingCardCount(for: target.id)
                                    if pending > 0 {
                                        Text("\(pending) 待确认")
                                            .font(.system(size: 11, weight: .medium))
                                            .foregroundStyle(RelayPalette.accent)
                                    }
                                    // 提供方和模型写在行尾：同名分支、或一个分支换过模型时，
                                    // 只看名字分不清提及的是哪个，行尾一眼看到底。
                                    Text("\(target.provider.title) · \(target.model.isEmpty ? "默认模型" : target.model)")
                                        .font(.system(size: 11))
                                        .foregroundStyle(RelayPalette.muted)
                                        .lineLimit(1)
                                }
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(RelayRowStyle(selected: index == mentionIndex))
                            // 鼠标悬停的行和键盘选中的行是同一行：悬停后按回车
                            // 会选中键盘记住的另一行，提错人；悬停就同步下标，
                            // 回车选的就是鼠标下面那一行。
                            .onHover { if $0 { mentionIndex = index } }
                            .accessibilityLabel("提及\(target.name)")
                            // 右键复制分支名和备注（Finder / VS Code 复制
                            // 名称的思路，和侧边栏分支右键同一条线）：
                            // 提及之前想把分支名写进汇报，不用切过去抄；
                            // 没写备注不给复制备注。
                            .contextMenu {
                                Button("复制分支名") { _ = copyMessageText(target.name) }
                                if !target.note.trimmed.isEmpty {
                                    Button("复制分支备注") { _ = copyMessageText(target.note.trimmed) }
                                }
                            }
                            .id(index)
                        }
                    }
                }
                .frame(height: mentionSuggestionsHeight(for: query.recipients))
                .onChange(of: mentionIndex) { _, index in
                    proxy.scrollTo(index)
                }
            }
        }
        .padding(5)
        .background(RelayPalette.pane, in: RoundedRectangle(cornerRadius: 11))
    }

    /// 提及建议弹窗高度：有备注的行高一行，没备注的矮一行，最多露 5 行。
    private func mentionSuggestionsHeight(for recipients: [RelayRole]) -> CGFloat {
        CGFloat(Array(recipients.prefix(5)).reduce(0) { $0 + ($1.note.trimmed.isEmpty ? 30 : 44) })
    }

    private func mentionCommand(_ command: Selector) -> Bool {
        guard let query = activeMention else { return false }
        let total = query.recipients.count
        switch command {
        case #selector(NSResponder.moveDown(_:)):
            mentionIndex = (mentionIndex + 1) % total
        case #selector(NSResponder.moveUp(_:)):
            mentionIndex = (mentionIndex + total - 1) % total
        case #selector(NSResponder.insertNewline(_:)), #selector(NSResponder.insertTab(_:)):
            chooseMention(query.recipients[min(mentionIndex, total - 1)], range: query.range)
        case #selector(NSResponder.cancelOperation(_:)):
            hideSuggestions = true
        default: return false
        }
        return true
    }

    private func resetSuggestions() {
        hideSuggestions = false
        mentionIndex = 0
        hideSlash = false
        slashIndex = 0
    }

    private func beginMention() {
        let selection = cursor ?? NSRange(location: prompt.utf16.count, length: 0)
        guard let range = Range(selection, in: prompt) else { return }
        let prefix = prompt[..<range.lowerBound].last.map { $0.isWhitespace ? "" : " " } ?? ""
        replaceInput(range, with: prefix + "@")
    }

    private func chooseMention(_ target: RelayRole, range: NSRange) {
        guard let selection = Range(range, in: prompt) else { return }
        let suffix = prompt[selection.upperBound...].first?.isWhitespace == true ? "" : " "
        replaceInput(selection, with: "@" + target.name + suffix)
        if suffix.isEmpty, let cursor { self.cursor = NSRange(location: cursor.location + 1, length: 0) }
    }

    private func replaceInput(_ range: Range<String.Index>, with text: String) {
        let location = NSRange(range, in: prompt).location + text.utf16.count
        prompt.replaceSubrange(range, with: text)
        cursor = NSRange(location: location, length: 0)
        focusRequest += 1
    }

    /// 点一下模板就把口令填进输入框光标处（Raycast / Slack 的 Snippets 思路）：
    /// 只是填文本，真正发送前仍由用户确认。
    private func insertTemplate(_ template: PromptTemplate) {
        let result = PromptTemplates.insert(template.body, into: prompt, at: cursor)
        prompt = result.text
        cursor = result.cursor
        focusRequest += 1
    }

    /// 把一条消息引用进输入框（ChatGPT / Slack 的引用回复）：引用块插到光标处，
    /// 后面空一行接着写；引用文本过长时由 MessageQuote 截断，空文本不插入。
    /// 同时记下原文 id：发送时存到新消息上，之后点“引用原文”跳回去；只记
    /// 同一对话里的消息，清空对话或切分支后找不到了就不带。
    private func insertQuote(_ text: String, messageID: UUID? = nil) {
        let quote = MessageQuote.quote(text)
        guard !quote.isEmpty else { return }
        quotedMessageID = messageID
        let location = min(cursor?.location ?? prompt.utf16.count, prompt.utf16.count)
        let range = Range(NSRange(location: location, length: 0), in: prompt) ?? prompt.endIndex..<prompt.endIndex
        replaceInput(range, with: quote + "\n\n")
    }

    /// 输入框上方的引用条：正在引用哪句写在上面，点叉取消引用；只在原文
    /// 还在当前对话里时显示，找不到了就不占地方、发送时也不带引用 id。
    private var quoteStrip: some View {
        HStack(spacing: 6) {
            Image(systemName: "text.quote")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(RelayPalette.accent)
                .accessibilityHidden(true)
            if let quoted = quotedMessage {
                Text("正在引用「\(MessageQuote.stripLabel(messageText(quoted)))」")
                    .font(.system(size: 12))
                    .foregroundStyle(RelayPalette.muted)
                    .lineLimit(1)
                    // 右键复制引用原文（Slack 引用复制的思路，和消息上
                    // 的引用芯片同一条线）：条上只露首行，原文整段想
                    // 贴到别处不用取消引用再回去找那条复制。
                    .contextMenu {
                        Button("复制引用原文") { _ = copyMessageText(messageText(quoted)) }
                    }
            }
            Spacer(minLength: 4)
            Button { quotedMessageID = nil } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 12))
                    .foregroundStyle(RelayPalette.muted)
            }
            .buttonStyle(.plain)
            .help("取消引用")
            .accessibilityLabel("取消引用")
        }
        .padding(.horizontal, 11)
        .padding(.top, 9)
    }

    private var attachmentDrafts: [AttachmentDraft] { store.attachmentDrafts[role.id] ?? [] }

    /// 草稿附件合计大小：输入框下面写总计，离 40 MB 上限还有多远一眼看到。
    private var draftAttachmentTotalBytes: Int { attachmentDrafts.reduce(0) { $0 + $1.data.count } }

    /// 本分支排队等着发的消息：执行中发出去的都先攒在这里，本轮结束自动接着发。
    private var queued: [QueuedMessage] { store.queuedMessages[role.id] ?? [] }

    /// 排队条（ChatGPT / Slack 的排队提示）：执行中发出去的消息不会凭空消失，
    /// 在输入框上方看得见、撤得掉；排队的顺序就是发送的顺序。
    private var queuedStrip: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: "tray.full")
                    .font(.system(size: 11, weight: .medium))
                    .accessibilityHidden(true)
                Text("排队中 · \(queued.count) 条，本轮结束后自动发送")
                Spacer()
                if queued.count > 1 {
                    Button("清空") { store.clearQueue(for: role.id) }
                        .buttonStyle(.plain)
                        .help("撤回全部排队的消息")
                }
            }
            .font(.system(size: 11, weight: .medium))
            .foregroundStyle(RelayPalette.muted)
            // 标题右键复制全部排队文本（Slack / Telegram 排队消息的思路，
            // 和单条复制文本同一条线）：攒的几句口令想先贴到别处核对
            // 不用逐条抄；全是纯附件消息时没文本，不给这一项。
            .contextMenu {
                if !SendQueue.text(of: queued).isEmpty {
                    Button("复制全部排队文本") { _ = copyMessageText(SendQueue.text(of: queued)) }
                }
            }
            ForEach(Array(queued.enumerated()), id: \.offset) { index, item in
                HStack(spacing: 6) {
                    Text(item.text.isEmpty ? "附件消息" : item.text)
                        .lineLimit(1)
                        .font(.system(size: 12))
                    Spacer()
                    // 调序（Slack / Telegram 排队消息调序的思路）：最要紧的
                    // 那句排在最后时挪到前面先发，不用撤回重发；只有一条
                    // 时不显示，头尾挪不动的那边禁用。
                    if queued.count > 1 {
                        Button { store.moveQueuedMessage(at: index, by: -1, for: role.id) } label: {
                            Label("上移", systemImage: "chevron.up").labelStyle(.iconOnly)
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(RelayPalette.muted)
                        .disabled(index == 0)
                        .help("把这条排队的消息往前挪一位，先发它")
                        .accessibilityLabel("上移排队消息")
                        Button { store.moveQueuedMessage(at: index, by: 1, for: role.id) } label: {
                            Label("下移", systemImage: "chevron.down").labelStyle(.iconOnly)
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(RelayPalette.muted)
                        .disabled(index == queued.count - 1)
                        .help("把这条排队的消息往后挪一位")
                        .accessibilityLabel("下移排队消息")
                    }
                    // 填回输入框改（Slack / Telegram 排队消息可编辑的思路）：
                    // 排队时发现写错了，填回去改几个字再发，不用撤回重敲；
                    // 带附件、@ 交接目标或引用的填回去会丢东西，只给撤回。
                    if SendQueue.editableText(of: item) != nil {
                        Button("编辑") {
                            if let text = store.takeQueuedMessageForEditing(at: index, for: role.id) {
                                prompt = text
                                cursor = NSRange(location: text.utf16.count, length: 0)
                                focusRequest += 1
                            }
                        }
                        .buttonStyle(.plain)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(RelayPalette.muted)
                        .help("把这条排队的消息填回输入框改，改完重新发送")
                    }
                    Button { store.removeQueuedMessage(at: index, for: role.id) } label: {
                        Label("撤回这条", systemImage: "xmark").labelStyle(.iconOnly)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(RelayPalette.muted)
                    .help("撤回这条排队的消息")
                }
                // 右键复制排队文本（Slack / Telegram 排队消息的思路）：
                // 排着的这句想先贴到别处核对或存下来，不用填回输入框
                // 再全选复制；纯附件消息没文本，不给这一项。
                .contextMenu {
                    if !item.text.isEmpty {
                        Button("复制文本") { _ = copyMessageText(item.text) }
                    }
                }
            }
        }
        .padding(8)
        .background(RelayPalette.pane, in: RoundedRectangle(cornerRadius: 11))
    }

    private func chooseAttachments() {
        let panel = NSOpenPanel()
        panel.message = "选择要发送给「\(role.name)」的文件"
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = false
        guard panel.runModal() == .OK else { return }
        addFiles(panel.urls)
    }

    private func acceptFiles(_ providers: [NSItemProvider]) -> Bool {
        guard !sendingAttachments, !providers.isEmpty else { return false }
        let accepted = providers.prefix(AttachmentDraft.maximumCount)
        attachmentLoads += accepted.count
        for provider in accepted {
            _ = provider.loadObject(ofClass: URL.self) { url, _ in
                Task { @MainActor in
                    attachmentLoads -= 1
                    if let url, url.isFileURL {
                        addFiles([url])
                    } else {
                        store.errorMessage = "无法读取拖入的文件。"
                    }
                }
            }
        }
        if providers.count > accepted.count { store.errorMessage = "每条消息最多添加 8 个附件。" }
        return true
    }

    private func addFiles(_ urls: [URL]) {
        guard !sendingAttachments else { return }
        // 拖文件夹进来时先展开成里面的文件：只取顶层文件，子文件夹不递归；
        // 文件夹里一个文件都没有时直说，不静默吞掉。
        let expanded = AttachmentDraft.expandingFolders(urls)
        guard !expanded.isEmpty else {
            if !urls.isEmpty { store.errorMessage = "拖入的文件夹里没有文件。" }
            return
        }
        let available = AttachmentDraft.maximumCount - attachmentDrafts.count
        let selected = expanded.prefix(available)
        if selected.count < expanded.count { store.errorMessage = "每条消息最多添加 8 个附件。" }
        guard !selected.isEmpty else { return }

        attachmentLoads += 1
        Task {
            defer { attachmentLoads -= 1 }
            var failures: [String] = []
            for url in selected {
                do {
                    let draft = try await Task.detached(priority: .userInitiated) { try AttachmentDraft(file: url) }.value
                    try store.addAttachment(to: role.id) { draft }
                } catch {
                    failures.append(error.localizedDescription)
                }
            }
            if !failures.isEmpty { store.errorMessage = failures.joined(separator: "\n") }
            if store.selectedRoleID == role.id { focusRequest += 1 }
        }
    }

    private func addImage(_ data: Data, type: UTType) {
        guard !sendingAttachments else { return }
        let name = "剪贴板图片." + (type.preferredFilenameExtension ?? "png")
        do { try store.addAttachment(to: role.id) { try AttachmentDraft(name: name, data: data) } }
        catch { store.errorMessage = error.localizedDescription }
    }

    private func sendPrompt() {
        guard !sendingAttachments, attachmentLoads == 0,
              ModelAvailability.sendBlockedReason(for: role, catalog: store.modelCatalog) == nil else { return }
        let text = prompt
        let quoteID = quotedMessage?.id
        if attachmentDrafts.isEmpty {
            if store.send(prompt, from: role.id, quoteID: quoteID) { recordSentPrompt(text); clearPrompt() }
        } else {
            sendingAttachments = true
            if !store.send(prompt, from: role.id, quoteID: quoteID, onDelivery: { success in
                sendingAttachments = false
                if success { recordSentPrompt(text); clearPrompt() }
            }) { sendingAttachments = false }
        }
    }

    /// 发出去的口令记进本分支的历史（最多 50 条），只记发成功的；
    /// 输入框为空时按 ↑ 就从这里找回。记完顺手存盘，切分支、
    /// 重启应用回来历史还在。
    private func recordSentPrompt(_ text: String) {
        let next = SentPromptHistory.appending(text, to: sentHistory)
        guard next != sentHistory else { return }
        sentHistory = next
        SentPromptHistory.save(sentHistory, for: role.id)
        historyIndex = nil
    }

    private func clearPrompt() {
        prompt = ""
        cursor = NSRange(location: 0, length: 0)
        quotedMessageID = nil
    }

    private func prepareHandoff() {
        prompt = "请整理本分支已确认的需求，生成一张发给主业务的子需求合并任务卡。写入子 PRD 路径、关键决策、验收条件与需核对的事项。"
        cursor = NSRange(location: prompt.utf16.count, length: 0)
        focusRequest += 1
    }

    private func messageText(_ message: RelayMessage) -> String {
        ConversationExport.displayText(for: message, from: role, in: project)
    }

    /// 保存口令为文件：默认文件名取口令第一行，写盘失败静默忽略，
    /// 和 AI 回复“保存回复为文件”同一口径。
    private func savePrompt(_ text: String) {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = MessageCopy.promptFilename(prompt: text)
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        try? text.write(to: url, atomically: true, encoding: .utf8)
    }

    /// 保存最后一条 AI 回复为文件：默认文件名取回复第一行，
    /// 存的是显示口径正文，和右键“保存回复为文件”同一份；
    /// 写盘失败静默忽略，和保存口令同一口径。
    private func saveLastReplyFile(_ text: String) {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = MessageCopy.replyFilename(reply: text)
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        try? text.write(to: url, atomically: true, encoding: .utf8)
    }

    private func loadHistory() async {
        guard role.sessionID != nil, role.provider != .compatible else {
            remote = []
            loadedConversation = nil
            historyError = nil
            refreshing = false
            return
        }
        guard !store.isRunning(role.id) else { return }
        refreshing = true
        historyError = nil
        // 取消时提前 return 也要把 refreshing 复位：以前复位只在函数末尾，
        // .task(id:) 取消旧任务会走提前 return 的分支，转圈就一直卡在“读取会话历史”。
        defer { refreshing = false }
        do {
            let history = try await store.history(for: role)
            guard !Task.isCancelled else { return }
            remote = history
            loadedConversation = conversationIdentity
        } catch {
            guard !Task.isCancelled else { return }
            historyError = error.localizedDescription
        }
    }
}

/// 长消息折叠（Slack / ChatGPT 的长消息收起思路）：超过 1200 字的消息默认只看开头，
/// 点“展开全文”再看完整内容；展开后可以再收起。展开状态按消息记，滚动时不丢。
private struct FoldableMessage: View {
    let source: String
    var inverted = false
    /// 全部展开时由父视图传 true：长消息一次全展开，逐条的“展开全文”按钮
    /// 先藏起来，免得点一下收起又被全局展开盖回去、看起来像没反应。
    var forceExpanded = false
    @State private var expanded = false

    var body: some View {
        // 全局展开优先于本条的收起状态；收回全局展开后，本条之前展开过的仍展开。
        let showingFull = expanded || forceExpanded
        VStack(alignment: .leading, spacing: 6) {
            MarkdownMessageView(source: showingFull || !MessageFold.needsFold(source)
                                ? source : MessageFold.preview(source), inverted: inverted)
                .equatable()
            if !forceExpanded, MessageFold.needsFold(source) {
                Button(expanded ? "收起" : "展开全文（共 \(source.count) 字）") { expanded.toggle() }
                    .buttonStyle(.borderless)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(inverted ? RelayPalette.paper.opacity(0.75) : RelayPalette.accent)
                    .help(expanded ? "只看开头" : "查看完整消息")
                    .accessibilityLabel(expanded ? "收起长消息" : "展开全文")
            }
        }
    }
}

// AI 回复：复制按钮只在鼠标移到本条回复上或本条回复获得键盘焦点时显示，思路与工具调用可折叠查看。
// 聚焦本条回复后按 ⌘C 复制整条回复（选中了文本时仍按系统行为复制选中部分）。
// 最后一条 AI 回复旁有“重新生成”：用同一条口令再跑一次，不重复写用户消息。
struct AssistantMessage: View {
    let role: RelayRole
    let message: RelayMessage
    let reply: String
    var retry: (() -> Void)? = nil
    // 引用这条回复进输入框（ChatGPT / Slack 的引用回复）：由 ConversationView 插到光标处，
    // 同时把这条回复的 id 传回去，发送时存到新消息上，之后点“引用原文”跳回来。
    var quote: ((String, UUID) -> Void)? = nil
    // 收藏这条回复（Slack / ChatGPT 的星标）：已收藏的回复星标一直显示，没收藏的只在悬停或聚焦时显示。
    var starred: Bool = false
    var toggleStar: (() -> Void)? = nil
    // 上一轮用时（Linear / GitHub Actions 的耗时思路）：只有最后一条 AI 回复才传，
    // 写在名字旁边，下次同样口令等多久心里有数。
    var turnDuration: TimeInterval? = nil
    // 全部展开长消息时由父视图传 true，和 FoldableMessage 的 forceExpanded 同一条线。
    var forceExpanded = false
    @State private var hovering = false
    @FocusState private var focused: Bool
    @State private var keyboardCopied = false
    @State private var activityCopied = false

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            RelayRoleAvatar(kind: role.kind, size: 31)
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 6) {
                    Text(role.name)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(RelayPalette.muted)
                    // 回答模型：分支中途换过模型时，翻旧回复才知道那句是谁答的；
                    // 旧数据和原生历史合并进来的消息没有模型记录时不显示，不编造。
                    if let model = message.model, !model.isEmpty {
                        Text(model)
                            .font(.system(size: 11))
                            .foregroundStyle(RelayPalette.muted)
                            .accessibilityLabel("由 \\(model) 回答")
                    }
                    // 回复时刻：几点回的写在名字旁边，翻对话时不用猜时间。
                    Text(RelayTime.clockString(from: message.created))
                        .font(.system(size: 11))
                        .foregroundStyle(RelayPalette.muted)
                        .help(RelayTime.fullString(from: message.created))
                        .accessibilityLabel("发送于 \(RelayTime.clockString(from: message.created))")
                    // 上一轮用时：这条回复跑了多久写在时刻后面。
                    if let turnDuration {
                        Text("用时 \(RelayTime.durationString(seconds: Int(turnDuration)))")
                            .font(.system(size: 11))
                            .foregroundStyle(RelayPalette.muted)
                            .accessibilityLabel("本轮用时 \(RelayTime.durationString(seconds: Int(turnDuration)))")
                    }
                }
                FoldableMessage(source: reply, forceExpanded: forceExpanded)
                if let activity = message.activity, !activity.isEmpty {
                    // 思路与工具调用复制（GitHub Actions 的日志复制思路）：复盘或写
                    // 文档时，AI 这轮查了什么、跑了什么命令，直接整段带走，不用逐行选。
                    HStack(alignment: .top, spacing: 6) {
                        DisclosureGroup("思路与工具调用（\(activity.count)）") {
                            VStack(alignment: .leading, spacing: 3) {
                                ForEach(activity, id: \.self) { step in
                                    Text(step)
                                        .font(.system(size: 11))
                                        .foregroundStyle(RelayPalette.muted)
                                }
                            }
                        }
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(RelayPalette.muted)
                        Button { activityCopied = copyMessageText(activity.joined(separator: "\n")) } label: {
                            Text(activityCopied ? "已复制" : "复制")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(activityCopied ? RelayPalette.sent : RelayPalette.muted)
                        }
                        .buttonStyle(.borderless)
                        .help("把思路与工具调用整段复制到剪贴板")
                        .accessibilityLabel(activityCopied ? "已复制思路与工具调用" : "复制思路与工具调用")
                    }
                }
                HStack(spacing: 6) {
                    // 已中止：这句是按 ⌘. 或“停止”停下来的半截回复，不是 AI
                    // 自己说完的；不标一下，事后翻到这句会以为它说完了。
                    // “重新生成”还在最后一条回复旁，停了能接着再跑一次。
                    if message.cancelled {
                        Label("已中止", systemImage: "stop.circle")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(RelayPalette.warning)
                            .help("这条回复是中止后留下的半截内容")
                            .accessibilityLabel("这条回复已中止")
                    }
                    CopyReplyButton(source: reply, visible: hovering || focused)
                    if hovering || focused || starred, let toggleStar {
                        Button(action: toggleStar) {
                            Label(starred ? "取消收藏" : "收藏消息",
                                  systemImage: starred ? "star.fill" : "star")
                                .labelStyle(.iconOnly)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(starred ? RelayPalette.accent : RelayPalette.muted)
                                .frame(width: 24, height: 24, alignment: .center)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.borderless)
                        .help(starred ? "取消收藏这条回复" : "收藏这条回复")
                        .accessibilityLabel(starred ? "取消收藏这条回复" : "收藏这条回复")
                    }
                    if hovering || focused, let quote {
                        Button { quote(reply, message.id) } label: {
                            Label("引用回复", systemImage: "text.quote")
                                .labelStyle(.iconOnly)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(RelayPalette.muted)
                                .frame(width: 24, height: 24, alignment: .center)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.borderless)
                        .help("把这条回复引用到输入框")
                        .accessibilityLabel("引用这条回复")
                    }
                    if let retry {
                        Button("重新生成", action: retry)
                            .buttonStyle(.borderless)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(RelayPalette.muted)
                            .help("用同一条口令再生成一次回复")
                            .accessibilityLabel("重新生成回复")
                    }
                    if keyboardCopied {
                        Text("已复制")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(RelayPalette.sent)
                    }
                }
            }
            .padding(.top, 2)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .onHover { hovering = $0 }
        .focusable()
        .focused($focused)
        // 右键菜单（Slack / Telegram 的思路）：复制、引用、收藏都在右键里，
        // 触控板用户不用先把鼠标挪到悬停才出现的按钮上；复制分 Markdown 原文和纯文本。
        .contextMenu {
            Button("复制 Markdown 原文") { _ = copyMessageText(reply) }
            Button("复制纯文本") { _ = copyMessageText(MessageCopy.plainText(from: reply)) }
            // 保存回复为文件：整段方案想留一份到项目文档里时，不用先
            // 复制再新建文件粘贴；存的是 Markdown 原文，和复制原文同一份。
            Button("保存回复为文件…") { saveReply() }
            if let quote {
                Button("引用回复") { quote(reply, message.id) }
            }
            if let toggleStar {
                Button(starred ? "取消收藏" : "收藏消息", action: toggleStar)
            }
            // 复制发送时刻：同用户消息，完整日期时间和时刻悬停同一口径。
            Button("复制发送时刻") { _ = copyMessageText(RelayTime.fullString(from: message.created)) }
            // 复制模型名（VS Code 复制模型标识的思路，和侧边栏右键
            // 复制模型名同一条线）：汇报里写这句是谁答的时右键直接抄，
            // 没记模型的老回复不给这一项。
            if let model = ConversationExport.modelLabel(for: message) {
                Button("复制模型名") { _ = copyMessageText(model) }
            }
        }
        .onKeyPress(phases: .down) { press in
            guard press.key == KeyEquivalent("c"), press.modifiers.contains(.command) else { return .ignored }
            keyboardCopied = copyMessageText(reply)
            return .handled
        }
        .task(id: keyboardCopied) {
            guard keyboardCopied, (try? await Task.sleep(for: .seconds(2))) != nil, !Task.isCancelled else { return }
            keyboardCopied = false
        }
        .task(id: activityCopied) {
            guard activityCopied, (try? await Task.sleep(for: .seconds(2))) != nil, !Task.isCancelled else { return }
            activityCopied = false
        }
        .help("聚焦本条回复后按 ⌘C 复制整条回复")
    }

    /// 保存回复为文件：默认文件名取回复第一行，写盘失败静默忽略，
    /// 和代码块“保存为文件”同一口径。
    private func saveReply() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = MessageCopy.replyFilename(reply: reply)
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        try? reply.write(to: url, atomically: true, encoding: .utf8)
    }
}

struct CardRoute: View {
    let source: String
    let target: String

    var body: some View {
        HStack(spacing: 6) {
            Text(source).lineLimit(1)
            Image(systemName: "arrow.right")
                .font(.system(size: 9, weight: .semibold))
                .foregroundStyle(RelayPalette.accent)
                .accessibilityHidden(true)
            Text(target).lineLimit(1)
        }
        .font(.system(size: 11, weight: .medium))
        .foregroundStyle(RelayPalette.muted)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(source)发给\(target)")
    }
}

struct StatusText: View {
    let status: CardStatus

    var body: some View {
        Label(status.title, systemImage: icon)
            .font(.system(size: 10, weight: .semibold))
            .foregroundStyle(color)
            .lineLimit(1)
    }

    private var icon: String {
        switch status {
        case .pending: "circle.dashed"
        case .sending: "hourglass"
        case .sent, .returned: "checkmark.circle"
        case .uncertain, .failed: "exclamationmark.circle"
        case .cancelled: "minus.circle"
        }
    }

    private var color: Color {
        switch status {
        case .pending: RelayPalette.accent
        case .sending, .cancelled: RelayPalette.muted
        case .returned, .sent: RelayPalette.sent
        case .failed, .uncertain: RelayPalette.warning
        }
    }
}

private struct HandoffPane: View {
    let store: RelayStore
    let project: RelayProject
    let openCard: (UUID) -> Void
    let newCard: () -> Void
    let canCreate: Bool
    // 页签状态在 store 里（⌘⌥H 菜单快捷键也要切）：分段
    // 选择绑同一份，菜单切和点分段选择看到的是同一页。
    private var showingHistory: Bool { store.showHandoffHistory }
    @State private var confirmingClearFinished = false
    // 待处理卡片的筛选（Linear 的 F 过滤）：状态药丸 + 接收分支 + 来源分支 + 关键字，
    // 卡多的时候不用一眼一眼翻。状态、分组、排序记进 UserDefaults（Linear
    // 视图状态的思路），重启后接着上次的口径；接收/来源是本项目的分支
    // id、关键字是临时找卡用的，都不记。
    @State private var filterStatus: CardFilterStatus = HandoffPanePreferences.load().status
    @State private var filterTarget: UUID?
    @State private var filterSource: UUID?
    // 按卡片类型筛（Linear 按议题类型过滤的思路）：待处理里派单、回传、
    // 子需求合并混在一起，只想先审回传时不用一张一张认图标；和接收/
    // 来源一样是本项目的临时口径，不记进偏好。
    @State private var filterKind: CardKind?
    // 按时间范围筛（Slack / GitHub 搜索时间筛选的思路，和全局
    // 搜索、收藏一览、附件一览同一条线）：记录页攒了几个月的
    // 卡，只想看这周的交接时收窄到最近；和状态、分组、排序
    // 一起记进偏好，下次打开接着上次的口径。
    @State private var filterRange: GlobalSearch.TimeRange = HandoffPanePreferences.load().range
    // 只看有备注（Linear 只看带评论议题的思路）：备注里写着为
    // 什么先不确认、要等谁，审卡前先把留过话的几张挑出来看；
    // 和接收/来源一样是本项目的临时口径，不记进偏好。
    @State private var filterNotedOnly = false
    // 只看有附件（Slack 搜索按内容类型筛的思路，和全局搜索、
    // 收藏一览只看有附件同一条线）：口令跟着截图或文件一起
    // 派的卡，审之前先挑出来对着图看；临时口径，不记进偏好。
    @State private var filterAttachmentsOnly = false
    // 只看验收未完成（Linear / GitHub 任务清单只看未完成项的
    // 思路）：审卡前先把验收还没勾完的卡挑出来，没写验收
    // 条件的卡不算；临时口径，不记进偏好。
    @State private var filterUncheckedAcceptanceOnly = false
    @State private var filterQuery = ""
    // 交接卡分组（Linear 的分组视图）：待处理卡多时按接收分支或按状态分段列出，
    // 找某个分支或某类状态的卡不用在整列里扫；分组在筛选之后做，只分筛出来的卡。
    @State private var grouping: CardGroupingMode = HandoffPanePreferences.load().grouping
    // 交接卡排序（Linear 的排序菜单）：待处理默认最老优先、先来先办；
    // 想先看最新来的卡时切到最新优先，排序在筛选之后做。
    @State private var sortOrder: CardSortOrder = HandoffPanePreferences.load().sortOrder
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var awaiting: [RelayCard] {
        project.awaitingCards()
    }

    private var history: [RelayCard] {
        project.historyCards()
    }

    /// 已回传和已撤销的卡：只剩记录价值，清理时只清这两类，
    /// 等待回传的已送达卡还要等结果，不动。
    private var finishedCount: Int {
        project.cards.count { [.returned, .cancelled].contains($0.status) }
    }

    private var filtering: Bool {
        filterStatus != .all || filterTarget != nil || filterSource != nil
            || filterKind != nil || filterRange != .all || filterNotedOnly
            || filterAttachmentsOnly || filterUncheckedAcceptanceOnly
            || !filterQuery.trimmed.isEmpty
    }

    /// 面板现在列出来的卡：筛选和排序都算完的那一份，列表和导出
    /// 当前筛选共用，导出去的和屏幕上看到的一致。
    private var visibleCards: [RelayCard] {
        CardFilter.visible(cards: showingHistory ? history : awaiting,
                           status: filterStatus, target: filterTarget,
                           source: filterSource, kind: filterKind,
                           query: filterQuery, range: filterRange,
                           notedOnly: filterNotedOnly,
                           attachmentsOnly: filterAttachmentsOnly,
                           uncheckedAcceptanceOnly: filterUncheckedAcceptanceOnly,
                           sortOrder: sortOrder,
                           roleName: { project.role($0)?.name })
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("交接")
                    .font(.system(size: 21, weight: .semibold))
                    .tracking(-0.5)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                // 导出交接记录（Linear / GitHub 的导出思路）：待处理和记录都能
                // 导成 Markdown，汇报或归档时直接贴过去。
                Menu {
                    Button("导出待处理交接") { exportCards(awaiting, filename: "\(project.name)-待处理交接.md") }
                    Button("导出全部交接记录") {
                        exportCards(awaiting + history, filename: "\(project.name)-交接记录.md")
                    }
                    // 导出当前筛选（和待处理总览、收藏一览导出筛出来的同一条
                    // 线）：筛了状态、类型或关键字时，只导屏幕上这几张，
                    // 不用整份导出来再删；没筛选时不显示。
                    if filtering {
                        Button("导出当前筛选（\(visibleCards.count) 张）") {
                            exportCards(visibleCards, filename: "\(project.name)-筛选交接.md")
                        }
                        .disabled(visibleCards.isEmpty)
                    }
                    Divider()
                    // 复制当前列出的（和待处理总览、收藏一览复制当前
                    // 筛选同一条线）：审卡清单贴进周报只要剪贴板，
                    // 不用先走保存面板存文件再打开抄；复制的就是
                    // 屏幕上这几张，筛选和排序都算数，没卡时禁用。
                    Button("复制当前列出的（\(visibleCards.count) 张）为 Markdown") {
                        copyCards(visibleCards)
                    }
                    .disabled(visibleCards.isEmpty)
                } label: {
                    Label("导出交接记录", systemImage: "square.and.arrow.up").labelStyle(.iconOnly)
                }
                .relayAction()
                .help("把交接卡导出或复制成 Markdown")
                .accessibilityLabel("导出交接记录")
                Button(action: newCard) {
                    Label("建卡", systemImage: "plus")
                }
                .relayAction()
                .disabled(!canCreate)
            }
            .padding(.horizontal, 18)
            .frame(height: 72)

            RelaySegmentedControl(
                first: RelaySegment(title: "待处理", count: awaiting.count),
                second: RelaySegment(title: "记录", count: history.count),
                showsSecond: Binding(
                    get: { store.showHandoffHistory },
                    set: { store.showHandoffHistory = $0 })
            )
            .padding(.horizontal, 16)

            // 清理已完成（Linear 清理已完成议题的思路）：已回传和已撤销
            // 的卡攒多了记录越来越长，在记录页一次清掉；等待回传的不动。
            if showingHistory && finishedCount > 0 {
                HStack(spacing: 6) {
                    Text("已完成 \(finishedCount) 张（已回传 / 已撤销）")
                        .font(.system(size: 11))
                        .foregroundStyle(RelayPalette.muted)
                    Spacer()
                    Button("清理已完成…") { confirmingClearFinished = true }
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(RelayPalette.accent)
                        .buttonStyle(.plain)
                        .help("删掉已回传和已撤销的交接卡")
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
            }

            overdueBanner
                .padding(.horizontal, 16)
                .padding(.top, 10)

            filterBar
                .padding(.horizontal, 16)
                .padding(.top, 10)

            let visible = visibleCards
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 9) {
                    if visible.isEmpty {
                        VStack(spacing: 7) {
                            Image(systemName: showingHistory ? "tray" : "checkmark.circle")
                                .font(.system(size: 22, weight: .light))
                                .accessibilityHidden(true)
                            Text(filtering ? "没有符合筛选的交接" : (showingHistory ? "暂无交接记录" : "暂无待处理交接"))
                                .font(.system(size: 12, weight: .medium))
                        }
                        .foregroundStyle(RelayPalette.muted)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 36)
                        .transition(reduceMotion ? .identity : .relayRise)
                    }
                    if grouping == .target {
                        ForEach(CardGrouping.groups(cards: visible)) { group in
                            VStack(alignment: .leading, spacing: 9) {
                                HStack(spacing: 6) {
                                    Text(project.role(group.target)?.name ?? "接收分支")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(RelayPalette.muted)
                                    Text("\(group.cards.count) 张")
                                        .font(.system(size: 11, weight: .medium))
                                        .foregroundStyle(RelayPalette.muted)
                                }
                                .padding(.horizontal, 4)
                                .padding(.top, 4)
                                ForEach(group.cards) { card in
                                    cardRow(card)
                                        .transition(reduceMotion ? .identity : .relayRise)
                                }
                            }
                        }
                    } else if grouping == .status {
                        ForEach(CardGrouping.groupsByStatus(cards: visible)) { group in
                            VStack(alignment: .leading, spacing: 9) {
                                HStack(spacing: 6) {
                                    Text(group.status.title)
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(RelayPalette.muted)
                                    Text("\(group.cards.count) 张")
                                        .font(.system(size: 11, weight: .medium))
                                        .foregroundStyle(RelayPalette.muted)
                                }
                                .padding(.horizontal, 4)
                                .padding(.top, 4)
                                ForEach(group.cards) { card in
                                    cardRow(card)
                                        .transition(reduceMotion ? .identity : .relayRise)
                                }
                            }
                        }
                    } else {
                        ForEach(visible) { card in
                            cardRow(card)
                                .transition(reduceMotion ? .identity : .relayRise)
                        }
                    }
                }
                .padding([.horizontal, .bottom], 16)
                .padding(.top, 12)
                .animation(reduceMotion ? nil : .easeOut(duration: 0.24), value: visible.map(\.id))
            }
        }
        .frame(maxHeight: .infinity, alignment: .topLeading)
        .background(RelayPalette.paper)
        // 状态、分组、排序一变就存盘（清除筛选把三项回默认时也一样存），
        // 下次打开面板接着这个口径。
        .onChange(of: filterStatus) { _, _ in savePreferences() }
        .onChange(of: grouping) { _, _ in savePreferences() }
        .onChange(of: sortOrder) { _, _ in savePreferences() }
        .onChange(of: filterRange) { _, _ in savePreferences() }
        .confirmationDialog("清理已完成的交接卡？", isPresented: $confirmingClearFinished) {
            Button("清理 \(finishedCount) 张", role: .destructive) {
                store.clearFinishedCards(in: project.id)
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("会删掉本项目 \(finishedCount) 张已回传和已撤销的交接卡，待处理和等待回传的不动。删了不能恢复，想留记录先导出全部交接记录。")
        }
    }

    private func savePreferences() {
        HandoffPanePreferences(status: filterStatus, grouping: grouping,
                               sortOrder: sortOrder, range: filterRange).save()
    }

    /// 把一叠交接卡复制成 Markdown：和导出同一份文本，只是进
    /// 剪贴板不走保存面板，贴进周报不用先存文件再打开抄。
    private func copyCards(_ cards: [RelayCard]) {
        let text = CardExport.markdown(projectName: project.name, cards: cards,
                                       roleName: { project.role($0)?.name })
        _ = copyMessageText(text)
    }

    /// 把一叠交接卡写成 Markdown 文件：状态、路由、口令、验收都在里面，
    /// 选哪种都是一份完整的记录；写文件失败走现有的错误提示。
    private func exportCards(_ cards: [RelayCard], filename: String) {
        let text = CardExport.markdown(projectName: project.name, cards: cards,
                                       roleName: { project.role($0)?.name })
        let panel = NSSavePanel()
        panel.nameFieldStringValue = filename
        panel.allowedContentTypes = [UTType(filenameExtension: "md") ?? .plainText]
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try text.write(to: url, atomically: true, encoding: .utf8)
        } catch {
            store.errorMessage = "导出失败：\(error.localizedDescription)"
        }
    }

    /// 超期提醒横幅（Linear / Todoist 的逾期提醒）：待确认里放超过一天的卡
    /// 很可能是被漏掉了，在列表顶部提醒一次，点一下只看待确认；记录页不显示。
    @ViewBuilder
    private var overdueBanner: some View {
        if !showingHistory, let summary = CardOverdue.summary(for: awaiting) {
            Button { filterStatus = .pending } label: {
                HStack(spacing: 7) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 11, weight: .semibold))
                        .accessibilityHidden(true)
                    Text(summary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    Spacer(minLength: 4)
                    Text("查看")
                }
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(RelayPalette.warning)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RelayPalette.warning.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)
            .help("待确认卡放超过一天了，点一下只看待确认")
            .accessibilityLabel("\(summary)，点一下只看待确认")
        }
    }

    /// 筛选条：状态药丸（选中是实心墨色药丸，Grokbot 的单色点缀思路）、
    /// 接收分支菜单、来源分支菜单、类型菜单、关键字搜索。只筛当前在看的待处理或记录，不跨页。
    /// 每个药丸上写该状态有几张卡，不用点进去才知道。
    private var filterBar: some View {
        let counts = CardFilter.counts(cards: showingHistory ? history : awaiting)
        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                ForEach(CardFilterStatus.allCases, id: \.self) { status in
                    Button { filterStatus = status } label: {
                        HStack(spacing: 4) {
                            Text(status.title)
                            if let count = counts[status], count > 0 {
                                Text("\(count)")
                                    .font(.system(size: 10, weight: .semibold))
                                    .monospacedDigit()
                                    .foregroundStyle(filterStatus == status
                                        ? RelayPalette.paper.opacity(0.75) : RelayPalette.muted)
                            }
                        }
                        .font(.system(size: 11, weight: .medium))
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(filterStatus == status ? RelayPalette.ink : RelayPalette.pane, in: Capsule())
                        .foregroundStyle(filterStatus == status ? RelayPalette.paper : RelayPalette.ink)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("只看\(status.title)的交接，共 \(counts[status] ?? 0) 张")
                }
                Spacer()
                Menu {
                    Button("全部接收方") { filterTarget = nil }
                    ForEach(project.roles, id: \.id) { role in
                        Button(role.name) { filterTarget = role.id }
                    }
                } label: {
                    HStack(spacing: 3) {
                        Text(filterTarget.flatMap { project.role($0)?.name } ?? "全部接收方")
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.system(size: 9, weight: .medium))
                    }
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(RelayPalette.muted)
                }
                .menuStyle(.borderlessButton)
                Menu {
                    Button("全部来源") { filterSource = nil }
                    ForEach(project.roles, id: \.id) { role in
                        Button(role.name) { filterSource = role.id }
                    }
                } label: {
                    HStack(spacing: 3) {
                        Text(filterSource.flatMap { project.role($0)?.name } ?? "全部来源")
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.system(size: 9, weight: .medium))
                    }
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(RelayPalette.muted)
                }
                .menuStyle(.borderlessButton)
                .help("只看某个分支发出的交接")
                Menu {
                    ForEach(CardGroupingMode.allCases) { mode in
                        Button { grouping = mode } label: {
                            if grouping == mode {
                                Label(mode.title, systemImage: "checkmark")
                            } else {
                                Text(mode.title)
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 3) {
                        Image(systemName: grouping == .none ? "rectangle.3.group" : "rectangle.3.group.fill")
                            .font(.system(size: 9, weight: .medium))
                        Text(grouping == .none ? "分组" : grouping.title)
                    }
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(grouping == .none ? RelayPalette.muted : RelayPalette.accent)
                }
                .menuStyle(.borderlessButton)
                .help("按接收分支或按状态分组显示交接卡")
                .accessibilityLabel("交接卡分组，当前\(grouping.title)")
                Menu {
                    ForEach(CardSortOrder.allCases) { order in
                        Button { sortOrder = order } label: {
                            if sortOrder == order {
                                Label(order.title, systemImage: "checkmark")
                            } else {
                                Text(order.title)
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 3) {
                        Image(systemName: "arrow.up.arrow.down")
                            .font(.system(size: 9, weight: .medium))
                        Text(sortOrder.title)
                    }
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(RelayPalette.muted)
                }
                .menuStyle(.borderlessButton)
                .help("待处理卡按创建时间排序：最老优先或最新优先")
                .accessibilityLabel("交接卡排序，当前\(sortOrder.title)")
                // 一键清除筛选：状态、接收方、来源、类型、关键字、分组、排序七处都
                // 动过之后，一个一个点回去太绕，点一下全回默认。
                if filtering || grouping != .none || sortOrder != .oldestFirst {
                    Button("清除筛选") {
                        filterStatus = .all
                        filterTarget = nil
                        filterSource = nil
                        filterKind = nil
                        filterRange = .all
                        filterNotedOnly = false
                        filterAttachmentsOnly = false
                        filterUncheckedAcceptanceOnly = false
                        filterQuery = ""
                        grouping = .none
                        sortOrder = .oldestFirst
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(RelayPalette.accent)
                    .help("清除全部筛选、分组和排序")
                    .accessibilityLabel("清除筛选")
                }
            }
            HStack(spacing: 8) {
                HStack(spacing: 6) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(RelayPalette.muted)
                        .accessibilityHidden(true)
                    TextField("按标题、口令、验收、备注或分支搜…", text: $filterQuery)
                        .textFieldStyle(.plain)
                        .font(.system(size: 12))
                    if !filterQuery.isEmpty {
                        Button { filterQuery = "" } label: {
                            Label("清空搜索", systemImage: "xmark.circle.fill").labelStyle(.iconOnly)
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(RelayPalette.muted)
                    }
                }
                .padding(.horizontal, 9)
                .padding(.vertical, 5)
                .background(RelayPalette.pane, in: Capsule())
                .overlay { Capsule().strokeBorder(RelayPalette.line).allowsHitTesting(false) }
                // 类型菜单：只看派单、回传或子需求合并，和状态药丸叠加筛。
                Menu {
                    Button {
                        filterKind = nil
                    } label: {
                        if filterKind == nil {
                            Label("全部类型", systemImage: "checkmark")
                        } else {
                            Text("全部类型")
                        }
                    }
                    ForEach(CardKind.allCases, id: \.self) { kind in
                        Button {
                            filterKind = kind
                        } label: {
                            if filterKind == kind {
                                Label(kind.title, systemImage: "checkmark")
                            } else {
                                Text(kind.title)
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 3) {
                        Text(filterKind?.title ?? "全部类型")
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.system(size: 9, weight: .medium))
                    }
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(filterKind == nil ? RelayPalette.muted : RelayPalette.accent)
                }
                .menuStyle(.borderlessButton)
                .fixedSize()
                .help("只看某一类交接卡：派单、回传或子需求合并")
                .accessibilityLabel("交接卡类型，当前\(filterKind?.title ?? "全部类型")")
                // 时间范围菜单：只看今天、最近 7 天或最近 30 天建的
                // 卡，和状态、类型、关键字叠加筛，导出导的也是筛
                // 出来的这几张；口径记下来下次接着用。
                Menu {
                    ForEach(GlobalSearch.TimeRange.allCases) { option in
                        Button {
                            filterRange = option
                        } label: {
                            if filterRange == option {
                                Label(option.title, systemImage: "checkmark")
                            } else {
                                Text(option.title)
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 3) {
                        Text(filterRange.title)
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.system(size: 9, weight: .medium))
                    }
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(filterRange == .all ? RelayPalette.muted : RelayPalette.accent)
                }
                .menuStyle(.borderlessButton)
                .fixedSize()
                .help("只看某个时间范围内建的交接卡")
                .accessibilityLabel("交接卡时间范围，当前\(filterRange.title)")
                // 只看有备注药丸：备注里写着为什么先不确认、要等
                // 谁，审卡前先把留过话的几张挑出来看，和状态、
                // 类型、时间、关键字叠加筛，导出跟着走；开关状态
                // 写在药丸上，忘了开过也看得出来。
                Button { filterNotedOnly.toggle() } label: {
                    Text("只看有备注")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(filterNotedOnly ? RelayPalette.paper : RelayPalette.muted)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(filterNotedOnly ? RelayPalette.ink : Color.clear, in: Capsule())
                        .overlay { Capsule().strokeBorder(RelayPalette.line).allowsHitTesting(false) }
                }
                .buttonStyle(.plain)
                .fixedSize()
                .help("只看写了备注的交接卡")
                .accessibilityLabel("只看有备注的交接卡")
                // 只看有附件药丸：口令跟着截图或文件一起派的卡，
                // 审之前先挑出来对着图看，和状态、类型、时间、
                // 备注、关键字叠加筛，导出跟着走；开关状态写在
                // 药丸上，忘了开过也看得出来。
                Button { filterAttachmentsOnly.toggle() } label: {
                    HStack(spacing: 3) {
                        Image(systemName: "paperclip")
                            .font(.system(size: 9, weight: .semibold))
                        Text("只看有附件")
                    }
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(filterAttachmentsOnly ? RelayPalette.paper : RelayPalette.muted)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(filterAttachmentsOnly ? RelayPalette.ink : Color.clear, in: Capsule())
                    .overlay { Capsule().strokeBorder(RelayPalette.line).allowsHitTesting(false) }
                }
                .buttonStyle(.plain)
                .fixedSize()
                .help("只看带了附件的交接卡")
                .accessibilityLabel("只看有附件的交接卡")
                // 只看验收未完成药丸：审卡前先把验收还没勾完的卡
                // 挑出来，没写验收条件的卡不算，和状态、类型、
                // 时间、备注、附件、关键字叠加筛，导出跟着走；
                // 开关状态写在药丸上，忘了开过也看得出来。
                Button { filterUncheckedAcceptanceOnly.toggle() } label: {
                    Text("验收未完")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(filterUncheckedAcceptanceOnly ? RelayPalette.paper : RelayPalette.muted)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(filterUncheckedAcceptanceOnly ? RelayPalette.ink : Color.clear, in: Capsule())
                        .overlay { Capsule().strokeBorder(RelayPalette.line).allowsHitTesting(false) }
                }
                .buttonStyle(.plain)
                .fixedSize()
                .help("只看验收清单还没勾完的交接卡")
                .accessibilityLabel("只看验收未完成的交接卡")
            }
        }
    }

    private func cardRow(_ card: RelayCard) -> some View {
        let needsApproval = card.status == .pending
        return Button { openCard(card.id) } label: {
            VStack(alignment: .leading, spacing: 9) {
                HStack(spacing: 6) {
                    Label(card.kind.title, systemImage: symbol(for: card.kind))
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(RelayPalette.muted)
                    Spacer(minLength: 0)
                    StatusText(status: card.status)
                }
                Text(card.title)
                    .font(.system(size: 14, weight: .semibold))
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, alignment: .leading)
                // 口令首行直接露在列表里：不用点开卡片就能判断这张卡讲什么、急不急。
                Text(card.brief)
                    .font(.system(size: 12))
                    .foregroundStyle(RelayPalette.muted)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                CardRoute(
                    source: project.role(card.source)?.name ?? "来源分支",
                    target: project.role(card.target)?.name ?? "接收分支"
                )
                Text(RelayTime.agoString(from: card.created))
                    .font(.system(size: 10))
                    // 待确认卡放超过一天：用警告色提醒，别让它在待处理里悄悄过期。
                    .foregroundStyle(card.status == .pending && card.created < Date().addingTimeInterval(-86400)
                        ? RelayPalette.warning : RelayPalette.muted)
                    .accessibilityLabel("创建于 \(RelayTime.agoString(from: card.created))")
                if needsApproval {
                    Label("审核口令", systemImage: "arrow.up.right")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(RelayPalette.accent)
                        .padding(.top, 2)
                }
                // 有备注的卡在列表里露个标记：不用点开也知道这张卡留过话，
                // 先不确认的原因写在里面，审的时候先看备注。
                if !card.note.trimmed.isEmpty {
                    Label("有备注", systemImage: "note.text")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(RelayPalette.muted)
                }
            }
            .multilineTextAlignment(.leading)
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(needsApproval ? RelayPalette.accentWash.opacity(0.6) : RelayPalette.pane,
                        in: RoundedRectangle(cornerRadius: 18))
        }
        .buttonStyle(RelayRowStyle())
        .overlay {
            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(needsApproval ? RelayPalette.accent.opacity(0.25) : RelayPalette.line)
                .allowsHitTesting(false)
        }
        .accessibilityElement(children: .combine)
        .help(needsApproval ? "查看口令并确认发送" : "查看交接详情")
        // 右键快捷处理（Linear 的列表里直接处理思路）：卡的标题和口令首行
        // 都露在列表里，常规的复查卡不用点开详情也能定；想细看口令全文、
        // 验收和备注时再点开详情。确认仍由用户亲手点，审核后才发送不变。
        .contextMenu {
            if card.status == .pending {
                Button("确认发送") { store.confirmCard(card.id) }
                    .disabled(store.isRunning(card.target))
                // 确认并打开接收分支：和详情页同款，确认完直接盯着目标分支跑。
                // 用卡的状态判断确认成没成：成功时状态已从待确认变成执行中，
                // 失败时还是待确认，就不跳过去；右键菜单里没有错误提示位，
                // 不拿 errorMessage 判断，免得旧的报错拦住这次跳转。
                Button("确认并打开接收分支") {
                    store.confirmCard(card.id)
                    if store.project?.cards.first(where: { $0.id == card.id })?.status != .pending {
                        store.selectRole(card.target)
                    }
                }
                .disabled(store.isRunning(card.target))
                Button("撤销") { store.cancelCard(card.id) }
            } else if card.status == .failed || card.status == .uncertain {
                Button("撤销") { store.cancelCard(card.id) }
            } else if card.status == .cancelled {
                Button("恢复为待确认") { store.restoreCard(card.id) }
            }
            // 复制为新卡：同类任务反复派时右键直接复制一张待确认卡，
            // 不用点开详情；只给任务卡，和详情页同一条线。
            if card.kind == .task {
                Button("复制为新卡") { _ = store.duplicateCard(card.id, in: project.id) }
            }
            // 复制标题（Linear / GitHub 复制议题标题的思路，和卡片
            // 详情同一条线）：汇报里列这张卡时右键直接抄标题，
            // 不用点开详情再拖选。
            Button("复制标题") { _ = copyMessageText(card.title) }
            // 复制创建时间（Slack 复制消息时间的思路）：行里只显示
            // 相对时间，汇报里写这张卡什么时候派的右键直接抄完整时刻。
            Button("复制创建时间") { _ = copyMessageText(RelayTime.fullString(from: card.created)) }
            // 复制备注：备注是审卡人自己写的话，贴回对话里说明为什么
            // 先不确认时右键直接抄；没写备注不给这一项。
            if !card.note.trimmed.isEmpty {
                Button("复制备注") { _ = copyMessageText(card.note.trimmed) }
            }
            // 复制验收条件（GitHub 任务清单的思路，和卡片详情复制全部
            // 同一条线）：审卡前想把验收贴回对话核对，不用点开详情；
            // 勾没勾一起带上，没写验收不给这一项。
            if !card.acceptance.trimmed.isEmpty {
                Button("复制验收条件") {
                    _ = copyMessageText(AcceptanceChecklist.text(
                        acceptance: card.acceptance,
                        checked: Set(card.checkedAcceptance)))
                }
            }
            Button("复制口令") {
                _ = copyMessageText(RelayProtocol.delivery(
                    card, project: project,
                    nickname: project.role(card.target)?.name ?? "接收分支"))
            }
            // 复制整张卡：标题、状态、路由、口令、验收一起进剪贴板，
            // 贴到别处核对不用点开详情再抄，和卡片详情同一条线。
            Button("复制整张卡") {
                _ = copyMessageText(CardExport.cardMarkdown(
                    card: card,
                    sourceName: project.role(card.source)?.name ?? "来源分支",
                    targetName: project.role(card.target)?.name ?? "接收分支"))
            }
        }
    }

    private func symbol(for kind: CardKind) -> String {
        switch kind {
        case .task: "arrow.up.right"
        case .result: "arrow.turn.down.left"
        case .requirements: "arrow.triangle.branch"
        }
    }
}

private extension AnyTransition {
    static var relayRise: Self {
        .asymmetric(insertion: .offset(y: 16).combined(with: .opacity), removal: .opacity)
    }
}
