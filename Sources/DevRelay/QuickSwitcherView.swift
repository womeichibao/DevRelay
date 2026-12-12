import SwiftUI

/// ⌘K 快速切换（ChatGPT / Linear / Raycast 的命令面板思路）：输入几个字，
//  在全部项目的对话分支里找，按回车或点一下就跳过去，不用在侧边栏翻。
//  未归档的在前、归档的沉底；每行带待确认数和未读数，免得跳过去才发现
//  有卡等着审、有新消息没看。
struct QuickSwitcherSheet: View {
    let store: RelayStore
    @State private var query = ""
    @State private var selection: UUID?
    // 只看未读：好几个分支都有新消息时只列有未读的，一个一个清
    // 过去；临时口径，关掉面板再打开回到全部，和 ⌘⇧U 同一条线。
    @State private var unreadOnly = false
    // 只看待确认：好几个分支都有卡等着审时只列有待确认的，逐支
    // 清过去；临时口径，关掉面板再打开回到全部，和只看未读同一条线。
    @State private var pendingOnly = false
    // 只看执行中：好几个项目同时在跑时只列正在执行的，跳过去看
    // 进度或停掉；临时口径，关掉面板再打开回到全部，和只看未读
    // 同一条线。
    @State private var runningOnly = false
    // 只看草稿：好几个分支都留着没发完的半句话时只列有草稿的，
    // 逐支回去写完发掉；临时口径，关掉面板再打开回到全部，
    // 和只看未读同一条线。
    @State private var draftOnly = false
    // 只看置顶：项目和分支攒多了，只想在天天用的几支之间跳时
    // 只列置顶的；临时口径，关掉面板再打开回到全部，和只看
    // 未读同一条线。
    @State private var pinnedOnly = false
    // 只看已归档：归档的分支平时沉底，想找回旧需求那支翻
    // 记录时只列已归档的；临时口径，关掉面板再打开回到
    // 全部，和只看未读同一条线。
    @State private var archivedOnly = false
    // 各分支没发出去的草稿：行里标出来，跳过去之前就知道哪句还留着
    // 半截，和侧边栏分支行的草稿标记同一条线。打开面板时读一次。
    @State private var drafts: [UUID: String] = ComposerDrafts.load()
    // 最近分支的 id 列表：打开面板时读一次，单条移除后靠它刷新画面。
    @State private var recentIDs: [UUID] = RecentRoles.load()
    @Environment(\.dismiss) private var dismiss

    private var items: [QuickSwitchItem] {
        store.data.projects.flatMap { project in
            project.roles.map { role in
                QuickSwitchItem(
                    id: role.id, name: role.name, project: project.name, projectID: project.id,
                    model: role.model.isEmpty ? role.provider.title : role.model,
                    pending: project.pendingCardCount(for: role.id), archived: role.archived,
                    running: store.isRunning(role.id), note: role.note,
                    projectNote: project.note, unread: role.unreadCount,
                    draft: ComposerDrafts.hasDraft(for: role.id, in: drafts),
                    lastMessageAt: role.messages.last?.created, pinned: role.pinned
                )
            }
        }
    }

    private var filtered: [QuickSwitchItem] {
        QuickSwitch.filter(items, query: query, unreadOnly: unreadOnly,
                           pendingOnly: pendingOnly, runningOnly: runningOnly,
                           draftOnly: draftOnly, pinnedOnly: pinnedOnly,
                           archivedOnly: archivedOnly)
    }

    /// 是否有只看开关开着：开着才给“清除筛选”入口，和待处理
    /// 总览同一口径；查询词有自己的清空按钮，不算在这里。
    private var filtering: Bool {
        QuickSwitch.hasActiveOnlyFilter(unreadOnly: unreadOnly,
                                        pendingOnly: pendingOnly,
                                        runningOnly: runningOnly,
                                        draftOnly: draftOnly,
                                        pinnedOnly: pinnedOnly,
                                        archivedOnly: archivedOnly)
    }

    /// 一键清除筛选：六个只看开关全关，查询词不动；选中行
    /// 跟着 onChange 回到第一行。
    private func clearFilters() {
        unreadOnly = false
        pendingOnly = false
        runningOnly = false
        draftOnly = false
        pinnedOnly = false
        archivedOnly = false
    }

    /// 最近用过的分支（Raycast / Linear 的最近使用思路）：没敲字时放面板顶部，
    /// 刚点过的直接点一下就跳过去，不用再敲字找。只看未读、只看
    /// 待确认、只看执行中、只看草稿、只看置顶或只看已归档开着时最近里也按同一口径筛，和下面的
    /// 列表一致。
    private var recent: [QuickSwitchItem] {
        guard query.trimmed.isEmpty else { return [] }
        var recents = RecentRoles.recentItems(items, ids: recentIDs)
        if unreadOnly { recents = recents.filter { $0.unread > 0 } }
        if pendingOnly { recents = recents.filter { $0.pending > 0 } }
        if runningOnly { recents = recents.filter { $0.running } }
        if draftOnly { recents = recents.filter { $0.draft } }
        if pinnedOnly { recents = recents.filter { $0.pinned } }
        if archivedOnly { recents = recents.filter { $0.archived } }
        return recents
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "command")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(RelayPalette.muted)
                    .accessibilityHidden(true)
                TextField("搜索分支、项目、模型或备注…", text: $query)
                    .textFieldStyle(.plain)
                    .font(.system(size: 14))
                    .onSubmit { jump(to: selection ?? filtered.first?.id) }
                    .onExitCommand { dismiss() }
                if !query.isEmpty {
                    Button { query = "" } label: {
                        Label("清空搜索", systemImage: "xmark.circle.fill").labelStyle(.iconOnly)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(RelayPalette.muted)
                }
                // 一键清除筛选（Linear 清除筛选的思路，和待处理
                // 总览同一条线）：六个只看开关叠着开，清完一轮
                // 想回到全部时点一下全关，不用一个一个点回去；
                // 查询词不动，它有自己的清空按钮。放搜索行是
                // 因为底部六个药丸加提示文案已经排满了。
                if filtering {
                    Button("清除筛选") { clearFilters() }
                        .buttonStyle(.plain)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(RelayPalette.accent)
                        .fixedSize()
                        .help("关掉全部只看开关，查询词不动")
                        .accessibilityLabel("清除筛选")
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            Divider()
            if !recent.isEmpty {
                VStack(alignment: .leading, spacing: 2) {
                    Text("最近")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(RelayPalette.muted)
                        .padding(.horizontal, 14)
                        .padding(.top, 10)
                    ForEach(recent) { item in
                        Button { jump(to: item.id) } label: {
                            switcherRow(item)
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, 6)
                        // 单条移除（Raycast 最近列表可删单条的思路）：一次性的
                        // 分支占着最近位置时右键拿掉，不影响分支本身。
                        .contextMenu {
                            Button("从最近中移除") {
                                recentIDs = RecentRoles.removing(recentIDs, id: item.id)
                                RecentRoles.save(recentIDs)
                            }
                        }
                    }
                }
                Divider()
            }
            if filtered.isEmpty {
                Text(query.trimmed.isEmpty && archivedOnly ? "没有已归档的分支" : query.trimmed.isEmpty && pinnedOnly ? "没有置顶的分支" : query.trimmed.isEmpty && draftOnly ? "没有留着草稿的分支" : query.trimmed.isEmpty && runningOnly ? "没有正在执行的分支" : query.trimmed.isEmpty && pendingOnly ? "没有待确认的分支" : unreadOnly && query.trimmed.isEmpty ? "没有未读的分支" : "没有匹配的分支")
                    .font(.system(size: 13))
                    .foregroundStyle(RelayPalette.muted)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 26)
            } else {
                // 按项目分段（Raycast / Linear 的命令面板按来源分组思路）：
                // 多个项目时分支不再按名字混排，扫一眼段名就知道这行是哪个
                // 项目的；键盘上下键走的还是 filtered 的顺序，和屏幕上
                // 看到的分段顺序一致。
                List(selection: $selection) {
                    ForEach(QuickSwitch.grouped(filtered), id: \.projectID) { group in
                        Section(group.project) {
                            ForEach(group.items) { item in
                                Button { jump(to: item.id) } label: {
                                    switcherRow(item)
                                }
                                .buttonStyle(.plain)
                                .tag(item.id)
                                // 右键复制分支名（Finder / VS Code 复制
                                // 名称的思路，和侧边栏右键复制分支名同
                                // 一条线）：在 ⌘K 里搜到分支、只想抄名字
                                // 去写文档时，不用先跳过去再右键侧边栏；
                                // 有备注时连备注也能一起抄。
                                .contextMenu {
                                    Button("复制分支名") { _ = copyMessageText(item.name) }
                                    if !item.note.trimmed.isEmpty {
                                        Button("复制分支备注") { _ = copyMessageText(item.note.trimmed) }
                                    }
                                }
                            }
                        }
                    }
                }
                .listStyle(.plain)
                .frame(height: 320)
            }
            Divider()
            HStack(spacing: 6) {
                Text("↑↓ 移动 · 回车 跳转 · Esc 关闭")
                    .font(.system(size: 11))
                    .foregroundStyle(RelayPalette.muted)
                Spacer()
                // 只看已归档（Slack 已归档频道 / Linear 已归档
                // 议题的思路）：归档的分支平时沉底，想找回旧
                // 需求那支翻记录时只列已归档的；开关状态写在
                // 药丸上，和只看置顶、只看草稿、只看执行中、
                // 只看待确认、只看未读可以叠加。
                Button { archivedOnly.toggle() } label: {
                    Text("只看已归档")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(archivedOnly ? RelayPalette.paper : RelayPalette.muted)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(archivedOnly ? RelayPalette.ink : Color.clear, in: Capsule())
                        .overlay { Capsule().strokeBorder(RelayPalette.line).allowsHitTesting(false) }
                }
                .buttonStyle(.plain)
                .help("只列已归档的分支")
                .accessibilityLabel("只看已归档的分支")
                // 只看置顶（Slack 星标频道 / Linear 收藏的思路）：
                // 项目和分支攒多了，只想在天天用的几支之间跳时只
                // 列置顶的；开关状态写在药丸上，和只看草稿、只看
                // 执行中、只看待确认、只看未读可以叠加。
                Button { pinnedOnly.toggle() } label: {
                    Text("只看置顶")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(pinnedOnly ? RelayPalette.paper : RelayPalette.muted)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(pinnedOnly ? RelayPalette.ink : Color.clear, in: Capsule())
                        .overlay { Capsule().strokeBorder(RelayPalette.line).allowsHitTesting(false) }
                }
                .buttonStyle(.plain)
                .help("只列置顶的分支")
                .accessibilityLabel("只看置顶的分支")
                // 只看草稿（Slack 草稿汇总的思路）：好几个分支都留着
                // 没发完的半句话时只列有草稿的，逐支回去写完发掉；
                // 开关状态写在药丸上，和只看执行中、只看待确认、
                // 只看未读可以叠加。
                Button { draftOnly.toggle() } label: {
                    Text("只看草稿")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(draftOnly ? RelayPalette.paper : RelayPalette.muted)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(draftOnly ? RelayPalette.ink : Color.clear, in: Capsule())
                        .overlay { Capsule().strokeBorder(RelayPalette.line).allowsHitTesting(false) }
                }
                .buttonStyle(.plain)
                .help("只列留着未发送草稿的分支")
                .accessibilityLabel("只看有草稿的分支")
                // 只看执行中（Linear / Slack 只看进行中的思路）：好几个
                // 项目同时在跑时只列正在执行的，跳过去看进度或停掉；
                // 开关状态写在药丸上，和只看待确认、只看未读可以叠加。
                Button { runningOnly.toggle() } label: {
                    Text("只看执行中")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(runningOnly ? RelayPalette.paper : RelayPalette.muted)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(runningOnly ? RelayPalette.ink : Color.clear, in: Capsule())
                        .overlay { Capsule().strokeBorder(RelayPalette.line).allowsHitTesting(false) }
                }
                .buttonStyle(.plain)
                .help("只列正在执行的分支")
                .accessibilityLabel("只看执行中的分支")
                // 只看待确认（Linear 收件箱只看待办的思路）：好几个
                // 分支都有卡等着审时只列有待确认的，逐支清过去；
                // 开关状态写在药丸上，和只看未读可以叠加。
                Button { pendingOnly.toggle() } label: {
                    Text("只看待确认")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(pendingOnly ? RelayPalette.paper : RelayPalette.muted)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(pendingOnly ? RelayPalette.ink : Color.clear, in: Capsule())
                        .overlay { Capsule().strokeBorder(RelayPalette.line).allowsHitTesting(false) }
                }
                .buttonStyle(.plain)
                .help("只列有待确认卡的分支")
                .accessibilityLabel("只看待确认的分支")
                // 只看未读（Slack 未读汇总的思路）：好几个分支都有
                // 新消息时只列有未读的，一个一个清过去；开关状态
                // 写在药丸上，忘了开过也看得出来。
                Button { unreadOnly.toggle() } label: {
                    Text("只看未读")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(unreadOnly ? RelayPalette.paper : RelayPalette.muted)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(unreadOnly ? RelayPalette.ink : Color.clear, in: Capsule())
                        .overlay { Capsule().strokeBorder(RelayPalette.line).allowsHitTesting(false) }
                }
                .buttonStyle(.plain)
                .help("只列有未读消息的分支")
                .accessibilityLabel("只看未读的分支")
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
        }
        .frame(width: 460)
        .onAppear { selection = filtered.first?.id }
        // 筛选一变选中回到第一行，旧选中别指到筛掉的行。
        .onChange(of: unreadOnly) { _, _ in selection = filtered.first?.id }
        .onChange(of: pendingOnly) { _, _ in selection = filtered.first?.id }
        .onChange(of: runningOnly) { _, _ in selection = filtered.first?.id }
        .onChange(of: draftOnly) { _, _ in selection = filtered.first?.id }
        .onChange(of: pinnedOnly) { _, _ in selection = filtered.first?.id }
        .onChange(of: archivedOnly) { _, _ in selection = filtered.first?.id }
        .onChange(of: query) { _, _ in selection = filtered.first?.id }
        .onKeyPress(phases: .down) { press in
            guard !filtered.isEmpty else { return .ignored }
            switch press.key {
            case .downArrow:
                moveSelection(by: 1)
                return .handled
            case .upArrow:
                moveSelection(by: -1)
                return .handled
            case .return:
                jump(to: selection ?? filtered.first?.id)
                return .handled
            default:
                return .ignored
            }
        }
    }

    private func switcherRow(_ item: QuickSwitchItem) -> some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(.system(size: 13, weight: .medium))
                Text("\(item.project) · \(item.model)")
                    .font(.system(size: 11))
                    .foregroundStyle(RelayPalette.muted)
                // 分支备注：名字相似的分支靠备注分清，不用跳过去才发现走错了；
                // 没写备注时不占地方。
                if !item.note.trimmed.isEmpty {
                    Text(item.note)
                        .font(.system(size: 11))
                        .foregroundStyle(RelayPalette.muted)
                        .lineLimit(1)
                }
            }
            Spacer()
            // 最后一条消息的时间（侧边栏分支行空闲时同款）：同名分支
            // 好几个时靠最近动过没有分清哪个是活的；正在执行的已经有
            // “执行中”，不再叠时间，没消息的分支不显示。
            if !item.running, let lastMessageAt = item.lastMessageAt {
                Text(RelayTime.agoString(from: lastMessageAt))
                    .font(.system(size: 11))
                    .foregroundStyle(RelayPalette.muted)
            }
            if item.running {
                HStack(spacing: 4) {
                    Circle()
                        .fill(RelayPalette.accent)
                        .frame(width: 6, height: 6)
                        .accessibilityHidden(true)
                    Text("执行中")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(RelayPalette.accent)
                }
                .accessibilityLabel("正在执行")
            }
            if item.pending > 0 {
                Text("\(item.pending) 张待确认")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(RelayPalette.accent)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2)
                    .background(RelayPalette.accentWash, in: Capsule())
            }
            // 未读消息数（侧边栏分支行同款）：跳过去之前就知道这个分支有
            // 新消息没看；待确认用暖橙角标，未读用灰字，不混在一起。
            if item.unread > 0 {
                Text("\(item.unread) 条未读")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(RelayPalette.muted)
            }
            // 未发送的草稿（侧边栏分支行同款）：切走的分支里还留着半句话，
            // 跳过去之前就知道，不用点进去才发现。
            if item.draft {
                HStack(spacing: 4) {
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
            if item.archived {
                Text("已归档")
                    .font(.system(size: 11))
                    .foregroundStyle(RelayPalette.muted)
            }
        }
        .padding(.vertical, 3)
        .contentShape(Rectangle())
    }

    private func moveSelection(by delta: Int) {
        guard let current = selection, let index = filtered.firstIndex(where: { $0.id == current }) else {
            selection = filtered.first?.id
            return
        }
        let next = min(max(index + delta, 0), filtered.count - 1)
        selection = filtered[next].id
    }

    private func jump(to id: UUID?) {
        guard let item = filtered.first(where: { $0.id == id }) else { return }
        store.selectProject(item.projectID)
        store.selectRole(item.id)
        dismiss()
    }
}
