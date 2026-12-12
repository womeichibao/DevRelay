import AppKit
import SwiftUI
import UniformTypeIdentifiers

struct DialogFrame<Content: View, Actions: View>: View {
    let title: String
    let symbol: String
    let width: CGFloat
    @ViewBuilder let content: () -> Content
    @ViewBuilder let actions: () -> Actions

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 14) {
                Image(systemName: symbol)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(RelayPalette.accent)
                    .frame(width: 43, height: 43)
                    .relayGlass(in: RoundedRectangle(cornerRadius: 14))
                    .accessibilityHidden(true)
                Text(title)
                    .font(.system(size: 25, weight: .semibold))
                    .tracking(-0.65)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 19)
            .background {
                LinearGradient(
                    colors: [RelayPalette.accent.opacity(0.10), .clear],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
            Rectangle()
                .fill(RelayPalette.line)
                .frame(height: 1)
            content()
            Rectangle()
                .fill(RelayPalette.line)
                .frame(height: 1)
            HStack(spacing: 9, content: actions)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.horizontal, 24)
                .padding(.vertical, 14)
                .background(RelayPalette.paper.opacity(0.48))
        }
        .frame(width: width)
        .foregroundStyle(RelayPalette.ink)
        .background(RelayPalette.pane)
        .tint(RelayPalette.accent)
    }
}

extension View {
    func relayInput() -> some View {
        modifier(RelayInputChrome())
    }
}

private struct RelayInputChrome: ViewModifier {
    @FocusState private var focused: Bool

    func body(content: Content) -> some View {
        content
            .textFieldStyle(.plain)
            .font(.system(size: 13))
            .focused($focused)
            .padding(.horizontal, 11)
            .padding(.vertical, 9)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RelayPalette.paper.opacity(0.62), in: RoundedRectangle(cornerRadius: 9))
            .overlay {
                RoundedRectangle(cornerRadius: 9)
                    .strokeBorder(focused ? RelayPalette.accent : RelayPalette.line)
                    .allowsHitTesting(false)
            }
    }
}

struct FormLabel: View {
    let title: String

    init(_ title: String) { self.title = title }

    var body: some View {
        Text(title)
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(RelayPalette.muted)
            .accessibilityAddTraits(.isHeader)
    }
}

struct ProjectSettingsSheet: View {
    let store: RelayStore
    let project: RelayProject?

    @Environment(\.dismiss) private var dismiss
    @State private var name: String
    @State private var directory: String
    @State private var note: String
    @State private var choosingFolder = false
    @State private var error: String?
    // 复制工作目录后的“已复制”提示：两秒后恢复，和复制提示词同一口径。
    @State private var copiedDirectory = false
    @State private var directoryCopyCount = 0
    // 删除项目前的二次确认（Linear 的删除项目思路）：删了就没了，
    // 点下去先弹确认框，不直接删。
    @State private var confirmDelete = false

    init(store: RelayStore, project: RelayProject? = nil) {
        self.store = store
        self.project = project
        _name = State(initialValue: project?.name ?? "")
        _directory = State(initialValue: project?.directory ?? "")
        _note = State(initialValue: project?.note ?? "")
    }

    /// 项目里有没有分支正在执行：正在执行时不能删项目，先等它跑完。
    private var projectIsRunning: Bool {
        guard let project else { return false }
        let live = store.data.projects.first { $0.id == project.id }
        return (live?.roles ?? []).contains { store.isRunning($0.id) }
    }

    var body: some View {
        DialogFrame(title: project == nil ? "添加项目" : "项目设置", symbol: "folder", width: 490) {
            VStack(alignment: .leading, spacing: 14) {
                FormLabel("工作目录")
                HStack {
                    TextField("输入目录路径或选择文件夹", text: $directory)
                        .relayInput()
                        .accessibilityLabel("工作目录")
                    Button("选择…") { choosingFolder = true }
                        .relayAction()
                    // 复制工作目录（Finder 复制路径的思路，和项目菜单、
                    // 分支设置复制工作目录同一条线）：路径想贴到终端或
                    // 汇报里，不用在输入框里全选；复制的是展开 ~ 后的
                    // 完整路径，和保存时存的同一口径，目录为空时禁用。
                    Button(copiedDirectory ? "已复制" : "复制路径") {
                        copiedDirectory = copyMessageText(
                            (directory.trimmed as NSString).expandingTildeInPath)
                        if copiedDirectory { directoryCopyCount += 1 }
                    }
                    .relayAction()
                    .disabled(directory.trimmed.isEmpty)
                    .help("复制这个项目的工作目录完整路径")
                    .accessibilityLabel(copiedDirectory ? "已复制工作目录" : "复制工作目录")
                    .task(id: directoryCopyCount) {
                        guard copiedDirectory, (try? await Task.sleep(for: .seconds(2))) != nil,
                              !Task.isCancelled else { return }
                        copiedDirectory = false
                    }
                }
                if project != nil {
                    Text("项目中的会话共用此目录。更换后，可在分支设置绑定新目录下的已有会话。")
                        .font(.caption)
                        .foregroundStyle(RelayPalette.muted)
                }
                // 目录即时校验（VS Code 工作区文件夹丢失先警告的思路）：
                // 手敲路径敲错一个字、目录被移动或删掉，以前保存时不吭声，
                // 发送轮次时适配器才报错；输入框下面先写明，不拦保存，
                // 目录之后建回来也能用。
                if !directory.trimmed.isEmpty,
                   !ProjectDirectory.exists((directory.trimmed as NSString).expandingTildeInPath) {
                    Text("这个目录不存在，保存后发送轮次时会报错。")
                        .font(.caption)
                        .foregroundStyle(RelayPalette.warning)
                }

                FormLabel("项目名称")
                TextField("留空时使用目录名称", text: $name)
                    .relayInput()
                    .accessibilityLabel("项目名称")
                FormLabel("项目备注")
                TextField("一句话说明这个项目是干嘛的", text: $note)
                    .relayInput()
                    .accessibilityLabel("项目备注")
                if let project {
                    // 项目概览：这个项目攒了多少分支、消息和交接卡，
                    // 几张还等着审，设置里看一眼；新建项目时不显示。
                    VStack(alignment: .leading, spacing: 7) {
                        FormLabel("项目概览")
                        Text(ProjectOverview.summary(for: project))
                            .font(.system(size: 12))
                            .foregroundStyle(RelayPalette.muted)
                            // 右键复制概览（Linear / GitHub 统计行复制的
                            // 思路）：汇报里写这个项目几个分支、多少卡
                            // 等着审，右键直接抄不用逐项数。
                            .contextMenu {
                                Button("复制项目概览") {
                                    _ = copyMessageText(ProjectOverview.summary(for: project))
                                }
                            }
                    }
                }
                if project != nil {
                    // 危险操作（Slack / Linear 的设置页危险区思路）：删项目不可逆，
                    // 集中放在底部，点之前先二次确认。新建项目时不显示。
                    VStack(alignment: .leading, spacing: 7) {
                        FormLabel("危险操作")
                        Button("删除项目…", role: .destructive) { confirmDelete = true }
                            .buttonStyle(.borderless)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(RelayPalette.warning)
                            .disabled(projectIsRunning)
                            .help(projectIsRunning ? "项目里有分支正在执行，等它结束再删" : "删除这个项目，分支、对话和交接记录一起删掉")
                            .accessibilityLabel("删除项目")
                    }
                }
                if let error { Text(error).font(.caption).foregroundStyle(RelayPalette.warning) }
            }
            .padding(24)
        } actions: {
            Button("取消") { dismiss() }.relayAction().keyboardShortcut(.cancelAction)
            Button(project == nil ? "添加" : "保存") {
                let fullDirectory = (directory.trimmed as NSString).expandingTildeInPath
                if let project {
                    _ = store.saveProject(project.id, name: name, directory: fullDirectory, note: note)
                } else {
                    store.addProject(name: name, directory: fullDirectory, note: note)
                }
                if let storeError = store.errorMessage {
                    error = storeError
                    store.errorMessage = nil
                } else {
                    dismiss()
                }
            }
            .relayAction(prominent: true)
            .keyboardShortcut(.defaultAction)
            .disabled(directory.trimmed.isEmpty)
        }
        .fileImporter(isPresented: $choosingFolder, allowedContentTypes: [.folder]) { result in
            do {
                let url = try result.get()
                directory = url.path
                if name.trimmed.isEmpty { name = url.lastPathComponent }
            } catch {
                self.error = error.localizedDescription
            }
        }
        .confirmationDialog("删除这个项目？", isPresented: $confirmDelete) {
            Button("删除项目", role: .destructive) {
                guard let project else { return }
                if store.deleteProject(project.id) {
                    dismiss()
                } else {
                    error = store.errorMessage ?? "无法删除项目。"
                    store.errorMessage = nil
                }
            }
            Button("取消", role: .cancel) {}
        } message: {
            if let project {
                Text(ProjectDelete.message(for: project))
            } else {
                Text("会删除这个项目的全部分支、对话和交接记录。")
            }
        }
    }
}

struct CreateRoleSheet: View {
    let store: RelayStore

    @Environment(\.dismiss) private var dismiss
    @State private var kind: RoleKind = .requirement
    @State private var name = ""
    @State private var error: String?

    var body: some View {
        DialogFrame(title: "新建对话分支", symbol: "arrow.triangle.branch", width: 455) {
            VStack(alignment: .leading, spacing: 14) {
                Picker("角色", selection: $kind) {
                    ForEach(RoleKind.allCases.filter { $0 != .business }) { kind in
                        Label(kind.title, systemImage: kind.symbol).tag(kind)
                    }
                }
                VStack(alignment: .leading, spacing: 6) {
                    FormLabel("分支名称")
                    TextField(kind == .requirement ? "例如：会员到期提醒" : kind.title, text: $name)
                        .relayInput()
                        .accessibilityLabel("分支名称")
                }
                if kind == .requirement {
                    Text("子需求可把合并口令交接给主业务，完成后归档对话。")
                        .font(.system(size: 12))
                        .foregroundStyle(RelayPalette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let error { Text(error).font(.caption).foregroundStyle(RelayPalette.warning) }
            }
            .padding(24)
        } actions: {
            Button("取消") { dismiss() }.relayAction().keyboardShortcut(.cancelAction)
            Button("创建") {
                let resolvedName = name.trimmed.isEmpty ? kind.title : name.trimmed
                store.addRole(kind: kind, name: resolvedName)
                if let storeError = store.errorMessage {
                    error = storeError
                    store.errorMessage = nil
                } else {
                    dismiss()
                }
            }
            .relayAction(prominent: true)
            .keyboardShortcut(.defaultAction)
            .disabled(kind == .requirement && name.trimmed.isEmpty)
        }
    }
}

struct RoleSettingsSheet: View {
    let store: RelayStore
    let project: RelayProject
    @State private var role: RelayRole

    @Environment(\.dismiss) private var dismiss
    @State private var showSessions = false
    @State private var showModelSettings = false
    @State private var error: String?
    // 删除分支前的二次确认（Slack / Linear 的删除确认思路）：删了就没了，
    // 按钮点下去先弹确认框，不直接删。
    @State private var confirmDelete = false
    // 清空对话前的二次确认（Slack / Telegram 的清空记录思路）：当前对话
    // 消息删了就没了，归档的旧会话记录不受影响。
    @State private var confirmClear = false
    // 清空轮次记录前的二次确认：耗时统计和最近 10 轮的记录清了就没了，
    // 之后跑的新轮次照常记。
    @State private var confirmClearTurns = false
    // 复制配置后的“已复制”提示：两秒后恢复，避免一直停在已复制上。
    @State private var copiedConfig = false
    @State private var configCopyCount = 0
    // 复制会话 ID 后的“已复制”提示：和复制配置同一口径，两秒后恢复。
    @State private var copiedSessionID = false
    @State private var sessionIDCopyCount = 0
    // 复制角色提示词后的“已复制”提示：和复制配置同一口径，两秒后恢复。
    @State private var copiedPrompt = false
    @State private var promptCopyCount = 0
    // 测试当前分支模型的状态：模型配置里的测试用第一个已启用的模型，
    // 分支设置里要测的是这个分支自己选的模型。
    @State private var testingModelID: UUID?
    @State private var testNotice: String?

    init(store: RelayStore, project: RelayProject, role: RelayRole) {
        self.store = store
        self.project = project
        _role = State(initialValue: role)
    }

    var body: some View {
        DialogFrame(title: "分支设置", symbol: "slider.horizontal.3", width: 600) {
            ScrollView {
                VStack(alignment: .leading, spacing: 17) {
                    VStack(alignment: .leading, spacing: 7) {
                        FormLabel("分支名称")
                        TextField("名称", text: $role.name)
                            .relayInput()
                            .accessibilityLabel("分支名称")
                    }

                    VStack(alignment: .leading, spacing: 7) {
                        FormLabel("分支备注（可选）")
                        TextField("一句话说明这个分支负责什么，侧边栏直接显示", text: $role.note)
                            .relayInput()
                            .accessibilityLabel("分支备注")
                    }

                    // 复制配置（VS Code 复制设置的思路）：同一个分支的配置要
                    // 在别的项目里再建一条时，不用一个个字段对着抄，点一下
                    // 整段进剪贴板，贴过去对照着建；同项目内复制分支走侧边栏右键。
                    HStack(spacing: 16) {
                        Button(copiedConfig ? "已复制配置" : "复制配置") {
                            copiedConfig = copyMessageText(RoleConfigText.summary(for: role))
                            if copiedConfig { configCopyCount += 1 }
                        }
                        .buttonStyle(.borderless)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(copiedConfig ? RelayPalette.sent : RelayPalette.accent)
                        .help("复制这个分支的角色、提供方、模型、备注和提示词")
                        .accessibilityLabel(copiedConfig ? "已复制配置" : "复制配置")
                        .task(id: configCopyCount) {
                            guard copiedConfig, (try? await Task.sleep(for: .seconds(2))) != nil,
                                  !Task.isCancelled else { return }
                            copiedConfig = false
                        }
                        // 导出配置到文件：复制是贴到别处对照着建，导出是留一份文件
                        // 发给别人或归档，内容和复制的是同一份。
                        Button("导出配置…") { exportConfig() }
                            .buttonStyle(.borderless)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(RelayPalette.accent)
                            .help("把这个分支的配置导出成文本文件")
                            .accessibilityLabel("导出配置")
                    }

                    VStack(alignment: .leading, spacing: 7) {
                        FormLabel("项目工作目录")
                        Text(project.directory)
                            .font(.system(size: 12, design: .monospaced))
                            .textSelection(.enabled)
                            // 右键复制工作目录（Finder 复制路径的思路，和
                            // 项目菜单复制工作目录同一条线）：去终端里
                            // cd 过去不用对着长路径拖选。
                            .contextMenu {
                                Button("复制工作目录") { _ = copyMessageText(project.directory) }
                            }
                    }

                    // 对话概览：这个分支攒了多少条消息、多少个附件、几条
                    // 收藏，设置里看一眼；清空对话或删分支前不用等确认框
                    // 才知道有多少东西。读的是打开设置那一刻的数。
                    VStack(alignment: .leading, spacing: 7) {
                        FormLabel("对话概览")
                        Text(RoleOverview.summary(for: role))
                            .font(.system(size: 12))
                            .foregroundStyle(RelayPalette.muted)
                            // 右键复制概览（Linear / GitHub 统计行复制的
                            // 思路，和项目概览同一条线）：汇报里写这一支
                            // 攒了多少消息、附件和收藏，右键直接抄。
                            .contextMenu {
                                Button("复制对话概览") {
                                    _ = copyMessageText(RoleOverview.summary(for: role))
                                }
                            }
                    }

                    // 轮次耗时统计（Linear / GitHub Actions 的运行耗时思路）：本分支
                    // 跑了几轮、平均多久、最长多久，分支设置里看一眼；没跑过轮次时不显示。
                    // 统计存在分支记录里，打开设置时读的是进设置那一刻的数。
                    if let summary = role.turnStats?.summary {
                        VStack(alignment: .leading, spacing: 7) {
                            FormLabel("轮次耗时")
                            Text(summary)
                                .font(.system(size: 12))
                                .foregroundStyle(RelayPalette.muted)
                                // 右键复制耗时统计（GitHub Actions 运行
                                // 耗时复制的思路，和最近轮次复制全部同一
                                // 条线）：汇报里写跑了几轮、平均多久，
                                // 右键直接抄不用逐项敲。
                                .contextMenu {
                                    Button("复制轮次耗时") {
                                        _ = copyMessageText(summary)
                                    }
                                }
                        }
                    }

                    // 最近轮次（GitHub Actions 的运行记录思路）：耗时统计只说几轮、
                    // 平均多久，看不出上一轮什么时候跑的、跑成还是跑挂了；最近 10 轮
                    // 列在这里，时间、用时和结果一眼看到；没跑过轮次时不显示。
                    // 和耗时统计一样，打开设置时读的是进设置那一刻的数。
                    if !role.recentTurns.isEmpty {
                        VStack(alignment: .leading, spacing: 7) {
                            HStack(spacing: 8) {
                                FormLabel("最近轮次")
                                Spacer(minLength: 4)
                                // 复制全部（GitHub Actions 运行列表复制的思路，
                                // 和诊断日志复制全部同一条线）：最近几轮整份
                                // 贴进汇报不用逐条右键抄，顺序和下面列的一样。
                                Button("复制全部") {
                                    _ = copyMessageText(TurnLog.text(role.recentTurns))
                                }
                                .buttonStyle(.borderless)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(RelayPalette.accent)
                                .help("复制全部最近轮次记录，一行一条")
                                .accessibilityLabel("复制全部最近轮次")
                            }
                            // 结果汇总：逐行看 10 条才知道最近稳不稳，
                            // 先一行说清成功、失败、已中止各几轮。
                            if let summary = TurnLog.summary(of: role.recentTurns) {
                                Text(summary)
                                    .font(.system(size: 12))
                                    .foregroundStyle(RelayPalette.muted)
                                    // 右键复制结果汇总（GitHub Actions 运行
                                    // 汇总复制的思路，和轮次耗时复制同一条
                                    // 线）：成功、失败、已中止各几轮贴进
                                    // 汇报不用逐行数。
                                    .contextMenu {
                                        Button("复制结果汇总") {
                                            _ = copyMessageText(summary)
                                        }
                                    }
                            }
                            ForEach(Array(role.recentTurns.reversed().enumerated()), id: \.offset) { _, record in
                                VStack(alignment: .leading, spacing: 2) {
                                    HStack(spacing: 8) {
                                        Text(RelayTime.clockString(from: record.started))
                                            .font(.system(size: 12, design: .monospaced))
                                        Text("用时 \(RelayTime.durationString(seconds: Int(record.duration)))")
                                            .font(.system(size: 12))
                                            .foregroundStyle(RelayPalette.muted)
                                        // 回答那轮的模型：分支中途换过模型时，翻最近轮次
                                        // 才知道那轮是谁答的；旧数据没有时不显示。
                                        if let model = record.model, !model.trimmed.isEmpty {
                                            Text(model)
                                                .font(.system(size: 11))
                                                .foregroundStyle(.secondary)
                                                .lineLimit(1)
                                        }
                                        Spacer()
                                        Text(record.outcome.title)
                                            .font(.system(size: 12, weight: .medium))
                                            .foregroundStyle(record.outcome == .success
                                                ? RelayPalette.sent : RelayPalette.warning)
                                    }
                                    // 失败的原因写在行下面：只写“失败”两个字，事后翻记录
                                    // 不知道是断网、密钥错还是服务端报错；成功和中止不写。
                                    if let reason = record.error, !reason.trimmed.isEmpty {
                                        Text(reason)
                                            .font(.system(size: 11))
                                            .foregroundStyle(RelayPalette.muted)
                                            .lineLimit(2)
                                    }
                                }
                                // 右键复制这一条（GitHub Actions 运行行复制的思路，和
                                // 诊断日志单行复制同一条线）：这一轮什么时候跑的、
                                // 用了多久、谁答的、成没成，贴进汇报不用逐项敲。
                                .contextMenu {
                                    Button("复制这一条") {
                                        _ = copyMessageText(TurnLog.line(record))
                                    }
                                }
                            }
                        }
                    }

                    // 清空轮次记录：统计攒久了全是旧数据，换了模型、换了做法后
                    // 想从干净的基线重新算；清掉的记录不会再回来，之后跑的
                    // 新轮次照常记。没跑过轮次时不显示。
                    if role.turnStats != nil || !role.recentTurns.isEmpty {
                        Button("清除轮次记录…") { confirmClearTurns = true }
                            .buttonStyle(.borderless)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(RelayPalette.warning)
                            .help("清空这个分支的轮次耗时统计和最近轮次记录")
                            .accessibilityLabel("清除轮次记录")
                    }

                    Picker("会话提供方", selection: $role.provider) {
                        ForEach(Provider.allCases) { provider in
                            Text(provider.title).tag(provider)
                        }
                    }
                    .onChange(of: role.provider) { _, _ in
                        role.sessionID = nil
                        role.modelConnectionID = nil
                        role.model = ""
                    }

                    if role.provider != .compatible {
                        sessionSettings
                    }
                    modelSettings

                    if role.provider == .codex && role.kind == .tester {
                        Toggle("允许测试写入工作目录", isOn: Binding(
                            get: { role.allowTestWorkspaceWrites ?? false },
                            set: { role.allowTestWorkspaceWrites = $0 }
                        ))
                        .toggleStyle(.switch)
                    }

                    VStack(alignment: .leading, spacing: 7) {
                        HStack {
                            FormLabel("角色提示词")
                            Spacer()
                            // 复制提示词（VS Code 复制设置的思路，和复制
                            // 配置同一条线）：只想把这一支的提示词贴到
                            // 别的分支或文档里时，不用在文本框里全选，
                            // 也不用复制整份配置再删其余字段；复制的是
                            // 输入框当前内容，没保存的改动也算数。
                            Button(copiedPrompt ? "已复制" : "复制提示词") {
                                copiedPrompt = copyMessageText(role.instructions)
                                if copiedPrompt { promptCopyCount += 1 }
                            }
                            .buttonStyle(.borderless)
                            .disabled(role.instructions.trimmed.isEmpty)
                            .help("复制这个分支当前的角色提示词")
                            .accessibilityLabel(copiedPrompt ? "已复制角色提示词" : "复制角色提示词")
                            .task(id: promptCopyCount) {
                                guard copiedPrompt, (try? await Task.sleep(for: .seconds(2))) != nil,
                                      !Task.isCancelled else { return }
                                copiedPrompt = false
                            }
                            Button("恢复默认") { role.instructions = role.kind.instructions }
                                .buttonStyle(.borderless)
                                .disabled(role.instructions == role.kind.instructions)
                        }
                        RelayTextArea(text: $role.instructions, title: "角色提示词", minimumHeight: 160)
                    }
                    // 危险操作（Slack / Linear 的设置页危险区思路）：删分支、清对话这种
                    // 不可逆的操作集中放在底部，平时不碍眼，点之前先二次确认。
                    VStack(alignment: .leading, spacing: 7) {
                        FormLabel("危险操作")
                        Button("清空对话…") { confirmClear = true }
                            .buttonStyle(.borderless)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(RelayPalette.warning)
                            .disabled(store.isRunning(role.id))
                            .help("清空这个分支的当前对话消息，归档的旧会话记录不受影响")
                            .accessibilityLabel("清空对话")
                        Button("删除分支…", role: .destructive) { confirmDelete = true }
                            .buttonStyle(.borderless)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(RelayPalette.warning)
                            .disabled(role.kind == .business || store.isRunning(role.id))
                            .help(role.kind == .business ? "主业务分支不能删除" : "删除这个分支，消息和未完成的交接一起处理掉")
                            .accessibilityLabel("删除分支")
                    }
                    if let error { Text(error).font(.caption).foregroundStyle(RelayPalette.warning) }
                }
                .padding(24)
            }
            .frame(maxHeight: 500)
        } actions: {
            Button("取消") { dismiss() }.relayAction().keyboardShortcut(.cancelAction)
            Button("保存") {
                if store.saveRole(role) {
                    dismiss()
                } else {
                    error = store.errorMessage ?? "无法保存分支设置。"
                    store.errorMessage = nil
                }
            }
            .relayAction(prominent: true)
            .keyboardShortcut(.defaultAction)
            .disabled(role.name.trimmed.isEmpty)
        }
        .sheet(isPresented: $showSessions) {
            SessionPickerSheet(store: store, role: role, onUnbind: { role.sessionID = nil }) { choice in
                role.sessionID = choice.id
            }
        }
        .sheet(isPresented: $showModelSettings) {
            ModelSettingsSheet(store: store, provider: role.provider)
        }
        .confirmationDialog("删除这个对话分支？", isPresented: $confirmDelete) {
            Button("删除分支", role: .destructive) {
                if store.deleteRole(role.id) {
                    dismiss()
                } else {
                    error = store.errorMessage ?? "无法删除分支。"
                    store.errorMessage = nil
                }
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("会删除「\(role.name)」的全部消息（共 \(role.messages.count) 条），并撤销它名下未完成的交接。已送达/已回传的记录会保留。")
        }
        .confirmationDialog("清空这个分支的对话？", isPresented: $confirmClear) {
            Button("清空对话", role: .destructive) {
                if store.clearMessages(for: role.id) {
                    dismiss()
                } else {
                    error = store.errorMessage ?? "无法清空对话。"
                    store.errorMessage = nil
                }
            }
            // 保留收藏并清空：星标的消息是对话里的要点，清空时留下来，
            // 不用先取消收藏再清、清完再重新找回来；没有收藏时不显示这个按钮。
            if role.messages.contains(where: \.starred) {
                Button("保留收藏并清空") {
                    if store.clearMessages(for: role.id, keepStarred: true) {
                        dismiss()
                    } else {
                        error = store.errorMessage ?? "无法清空对话。"
                        store.errorMessage = nil
                    }
                }
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text(ClearConversation.message(roleName: role.name,
                                           messageCount: role.messages.count,
                                           starredCount: role.messages.filter(\.starred).count))
        }
        .confirmationDialog("清空轮次耗时统计和最近轮次记录？", isPresented: $confirmClearTurns) {
            Button("清空记录", role: .destructive) {
                store.clearTurnHistory(for: role.id)
                role.turnStats = nil
                role.recentTurns = []
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("会清空「\(role.name)」的轮次耗时统计和最近 10 轮的记录，之后跑的新轮次照常记。")
        }
    }

    private var sessionSettings: some View {
        VStack(alignment: .leading, spacing: 7) {
            FormLabel("已有会话")
            HStack {
                TextField("会话 ID（留空会创建新会话）", text: Binding(
                    get: { role.sessionID ?? "" },
                    set: { role.sessionID = $0.trimmed.isEmpty ? nil : $0.trimmed }
                ))
                .fontDesign(.monospaced)
                .relayInput()
                .accessibilityLabel("会话 ID")
                // 复制会话 ID（VS Code 复制 ID 的思路）：去终端里按 ID
                // 恢复这个会话时，不用在文本框里全选再复制；没绑定时
                // 没东西可复制，按钮禁用。
                Button(copiedSessionID ? "已复制" : "复制 ID") {
                    copiedSessionID = copyMessageText(role.sessionID ?? "")
                    if copiedSessionID { sessionIDCopyCount += 1 }
                }
                .relayAction()
                .disabled(role.sessionID?.trimmed.isEmpty != false)
                .foregroundStyle(copiedSessionID ? RelayPalette.sent : RelayPalette.accent)
                .help("复制当前绑定的会话 ID")
                .accessibilityLabel(copiedSessionID ? "已复制会话 ID" : "复制会话 ID")
                .task(id: sessionIDCopyCount) {
                    guard copiedSessionID, (try? await Task.sleep(for: .seconds(2))) != nil,
                          !Task.isCancelled else { return }
                    copiedSessionID = false
                }
                Button("选择会话…") { showSessions = true }
                    .relayAction()
            }
        }
    }

    /// 导出配置到文件：和“复制配置”是同一份文本，存成文件发给别人或归档；
    /// 文件名里的非法字符已经换掉，写失败时在表单底部报错。
    private func exportConfig() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = RoleConfigText.filename(for: role)
        panel.allowedContentTypes = [.plainText]
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try RoleConfigText.summary(for: role).write(to: url, atomically: true, encoding: .utf8)
        } catch {
            self.error = "导出配置失败：\(error.localizedDescription)"
        }
    }

    private var modelSettings: some View {
        let choices = store.modelCatalog.choices(for: role.provider)
        let current = role.modelSelection
        return VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 10) {
                Picker("模型", selection: $role.modelSelection) {
                    if !choices.contains(where: { $0.selection == current }) {
                        Text(role.model.isEmpty ? "选择已启用的模型" : "\(role.model)（已停用）").tag(current)
                    }
                    ForEach(choices) { choice in
                        Text(choice.title).tag(choice.selection)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Button("模型配置…") { showModelSettings = true }.relayAction()
            }
            if choices.isEmpty {
                Text("在模型配置添加 API 接入，勾选要在分支使用的模型。")
                    .font(.caption)
                    .foregroundStyle(RelayPalette.muted)
            }
            // 测试当前分支的模型（VS Code / JetBrains 的 Test Connection 思路）：
            // 模型配置里的“测试连接”用第一个已启用的模型测，分支用的要是
            // 另一个模型，测通了也不代表这个分支能通；分支设置里直接测
            // 这个分支选的模型，测完写明模型名和用时。只对自配模型开放，
            // Codex / Claude 走本机登录，不走这条测试。
            if role.provider == .compatible, !role.model.trimmed.isEmpty,
               store.modelCatalog.connection(role.modelConnectionID) != nil {
                HStack(spacing: 10) {
                    Button("测试这个模型") { testingModelID = UUID() }
                        .relayAction()
                        .disabled(testingModelID != nil)
                        .help("用这个分支选的模型发一条 ping，确认聊天接口、密钥和模型都通")
                    if testingModelID != nil { ProgressView().controlSize(.small) }
                    if let testNotice {
                        Text(testNotice)
                            .font(.system(size: 12))
                            .foregroundStyle(RelayPalette.sent)
                    }
                }
            }
        }
        .task(id: testingModelID) { await testBranchModel() }
    }

    /// 分支设置里的模型测试：测这个分支自己选的模型，不是第一个已启用的；
    /// 密钥从钥匙串里按接入取，和模型配置里的测试同一条请求路径。
    private func testBranchModel() async {
        guard let task = testingModelID,
              let connection = store.modelCatalog.connection(role.modelConnectionID) else { return }
        let model = role.model
        error = nil
        testNotice = nil
        defer { if testingModelID == task { testingModelID = nil } }
        do {
            let result = try await CompatibleAdapter.testConnection(for: connection, model: model)
            guard !Task.isCancelled, testingModelID == task else { return }
            testNotice = ConnectionTest.summary(result)
        } catch {
            guard !Task.isCancelled, testingModelID == task else { return }
            self.error = error.localizedDescription
        }
    }
}

private struct SessionPickerSheet: View {
    let store: RelayStore
    let role: RelayRole
    // 解除绑定：绑错会话或这个会话在 CLI 里删了，留着绑定每次打开都报错；
    // 以前只能去分支设置里把会话 ID 文本框清空，藏得深，选会话的地方
    // 直接给个口子更顺手；点下去只是把 id 清掉，保存按钮照常负责落盘。
    let onUnbind: (() -> Void)?
    let onChoose: (SessionChoice) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var sessions: [SessionChoice] = []
    @State private var selected: String?
    @State private var loading = true
    @State private var error: String?
    // 按标题、目录或会话 id 筛：会话攒多了，敲几个字比一页页翻快。
    @State private var searchText = ""
    // 按时间范围筛：会话攒了几个月，只想绑这周动过的那个时
    // 收窄到最近；临时口径，不持久化，和搜索同一条线。
    @State private var timeRange: GlobalSearch.TimeRange = .all

    /// 筛出来的会话：空查询返回全部；筛完把选中的那一行清掉，免得
    /// 选中的会话不在列表里、“使用选中的会话”还亮着。按最后活动时间排，
    /// 最近动过的在上面，拿不到时间的沉底；当前绑定的置顶，第一眼
    /// 就确认现在绑的是哪个。
    private var filteredSessions: [SessionChoice] {
        SessionChoiceFilter.boundFirst(
            SessionChoiceFilter.sortedByRecency(
                SessionChoiceFilter.filter(
                    SessionChoiceFilter.filter(sessions, query: searchText),
                    range: timeRange)),
            boundID: role.sessionID)
    }

    var body: some View {
        DialogFrame(title: "选择\(role.provider.title)会话", symbol: "bubble.left.and.bubble.right", width: 560) {
            VStack(alignment: .leading, spacing: 8) {
                if loading {
                    ProgressView("读取会话…")
                        .controlSize(.small)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let error {
                    Text(error)
                        .font(.system(size: 13))
                        .foregroundStyle(RelayPalette.warning)
                        .textSelection(.enabled)
                        .multilineTextAlignment(.center)
                        .padding(22)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if sessions.isEmpty {
                    ContentUnavailableView("找不到会话", systemImage: "bubble.left.and.text.bubble.right",
                                           description: Text("这里只列出当前项目工作目录下的会话。"))
                } else {
                    HStack(spacing: 8) {
                        HStack(spacing: 5) {
                            TextField("按标题、目录或会话 id 搜索…", text: $searchText)
                                .textFieldStyle(.plain)
                                .font(.system(size: 13))
                                .onChange(of: searchText) { _, _ in selected = nil }
                            // 搜索框清空：和全局搜索、诊断日志同一条线，
                            // 搜完想换个词不用按住删除键一个个删。
                            if !searchText.isEmpty {
                                Button { searchText = "" } label: {
                                    Label("清空搜索", systemImage: "xmark.circle.fill").labelStyle(.iconOnly)
                                }
                                .buttonStyle(.plain)
                                .foregroundStyle(RelayPalette.muted)
                                .help("清空搜索")
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(RelayPalette.pane, in: Capsule())
                        .overlay { Capsule().strokeBorder(RelayPalette.line).allowsHitTesting(false) }
                        // 时间范围菜单：只看今天、最近 7 天或最近
                        // 30 天动过的会话，和搜索叠加筛；拿不到
                        // 时间的会话限了范围就不列。
                        Menu {
                            ForEach(GlobalSearch.TimeRange.allCases) { option in
                                Button {
                                    timeRange = option
                                    selected = nil
                                } label: {
                                    if timeRange == option {
                                        Label(option.title, systemImage: "checkmark")
                                    } else {
                                        Text(option.title)
                                    }
                                }
                            }
                        } label: {
                            HStack(spacing: 3) {
                                Text(timeRange.title)
                                Image(systemName: "chevron.up.chevron.down")
                                    .font(.system(size: 9, weight: .medium))
                            }
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(timeRange == .all ? RelayPalette.muted : RelayPalette.accent)
                        }
                        .menuStyle(.borderlessButton)
                        .fixedSize()
                        .help("只看某个时间范围内动过的会话")
                        .accessibilityLabel("会话时间范围，当前\(timeRange.title)")
                        // 一键清除筛选（Linear 清除筛选的思路，和待处理
                        // 总览、全局搜索、⌘K 同一条线）：时间范围限着时
                        // 点一下回全部时间，搜索词不动；选中的行一并清掉，
                        // 免得选中的会话不在列表里按钮还亮着。
                        if SessionChoiceFilter.hasActiveFilter(range: timeRange) {
                            Button("清除筛选") {
                                timeRange = .all
                                selected = nil
                            }
                            .buttonStyle(.plain)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(RelayPalette.accent)
                            .help("清除时间范围筛选，搜索词不动")
                            .accessibilityLabel("清除筛选")
                        }
                    }
                    if filteredSessions.isEmpty {
                        Text(searchText.trimmed.isEmpty && timeRange != .all ? "这个时间范围内没有会话" : "没有匹配「\(searchText)」的会话")
                            .font(.system(size: 12))
                            .foregroundStyle(RelayPalette.muted)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                    List(selection: $selected) {
                        ForEach(filteredSessions) { session in
                            HStack(spacing: 12) {
                                Image(systemName: "text.bubble")
                                    .font(.system(size: 13))
                                    .foregroundStyle(RelayPalette.muted)
                                    .accessibilityHidden(true)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(session.title.isEmpty ? session.id : session.title)
                                        .font(.system(size: 13, weight: .medium))
                                        .lineLimit(2)
                                    Text(session.directory.isEmpty ? session.id : session.directory)
                                        .font(.system(size: 11, design: .monospaced))
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                        .truncationMode(.middle)
                                    // 最后活动时间：标题相似的会话好几个时，先看最近动过哪个；
                                    // 拿不到时间时不显示，不编造。
                                    if let lastActive = session.lastActive {
                                        Text("最后活动：\(RelayTime.agoString(from: lastActive))")
                                            .font(.system(size: 11))
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                Spacer(minLength: 0)
                                // 当前绑定（VS Code 的已选标记思路）：重新绑会话时，
                                // 不标出来就分不清哪个已经绑在这个分支上了，误点
                                // 同一个等于白绑一次；已绑定的行尾写“当前绑定”。
                                if session.id == role.sessionID {
                                    Text("当前绑定")
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundStyle(RelayPalette.accent)
                                        .accessibilityLabel("当前绑定的会话")
                                }
                            }
                            .padding(.vertical, 5)
                            .tag(session.id)
                            // 双击直接使用（VS Code / Finder 双击打开的思路）：
                            // 认准了哪个会话时双击就绑上，不用先点选再去
                            // 点“使用选中的会话”；单击仍是选中。
                            .onTapGesture(count: 2) { choose(session) }
                            // 复制会话 ID（VS Code 复制会话标识的思路，
                            // 和侧边栏右键复制会话 ID 同一条线）：去终端
                            // 按 ID 恢复会话时，不用先绑上再去分支设置
                            // 抄，右键直接复制。
                            .contextMenu {
                                Button("复制会话 ID") { _ = copyMessageText(session.id) }
                                // 复制会话标题（Finder / VS Code 复制名称的思路，
                                // 和复制分支名同一条线）：汇报里写这次接的是哪个
                                // 会话时右键直接抄标题，不用对着行里的字敲；
                                // 标题为空时行里显示的是 ID，不再给这一项。
                                if !session.title.trimmed.isEmpty {
                                    Button("复制会话标题") { _ = copyMessageText(session.title.trimmed) }
                                }
                                // 复制工作目录（Finder 复制路径的思路，和项目菜单
                                // 复制工作目录同一条线）：这个会话是在哪个目录里
                                // 跑的，贴到终端或汇报里不用对着截断的行敲；
                                // 没记目录时行里显示的是 ID，不再给这一项。
                                if !session.directory.trimmed.isEmpty {
                                    Button("复制工作目录") {
                                        _ = copyMessageText(session.directory.trimmed)
                                    }
                                }
                            }
                        }
                    }
                    .scrollContentBackground(.hidden)
                    .padding(.horizontal, 8)
                }
            }
            }
            .frame(height: 320)
        } actions: {
            // 刷新会话列表（Finder / 邮件的刷新思路）：会话是在 CLI 里新建的，
            // 打开选择器之后才跑出来的，不关掉重开也能看到。
            Button("刷新") { Task { await loadSessions() } }
                .relayAction()
                .disabled(loading)
            // 解除绑定：当前绑着会话时才显示，没绑定时没东西可解；
            // 解完下次发送会创建新会话，旧会话在 CLI 里不受影响。
            if role.sessionID != nil {
                Button("解除绑定", role: .destructive) {
                    onUnbind?()
                    dismiss()
                }
                .relayAction()
            }
            Button("取消") { dismiss() }.relayAction().keyboardShortcut(.cancelAction)
            Button("使用选中的会话") {
                guard let session = sessions.first(where: { $0.id == selected }) else { return }
                choose(session)
            }
            .relayAction(prominent: true)
            .keyboardShortcut(.defaultAction)
            .disabled(selected == nil || loading)
        }
        .task { await loadSessions() }
    }

    /// 选定一个会话：点“使用选中的会话”和双击行走同一条路。
    private func choose(_ session: SessionChoice) {
        onChoose(session)
        dismiss()
    }

    private func loadSessions() async {
        loading = true
        selected = nil
        error = nil
        do {
            let choices = try await store.sessions(for: role)
            guard !Task.isCancelled else { return }
            sessions = choices
        } catch {
            guard !Task.isCancelled else { return }
            self.error = error.localizedDescription
        }
        if !Task.isCancelled { loading = false }
    }
}

struct CardDraftSheet: View {
    let store: RelayStore
    let project: RelayProject
    @State private var card: RelayCard

    @Environment(\.dismiss) private var dismiss
    @State private var error: String?

    init(store: RelayStore, project: RelayProject, card: RelayCard) {
        self.store = store
        self.project = project
        _card = State(initialValue: card)
    }

    var body: some View {
        DialogFrame(title: "新建\(card.kind.title)", symbol: "square.and.pencil", width: 620) {
            VStack(alignment: .leading, spacing: 10) {
                CardFields(project: project, card: $card)
                if let error { Text(error).font(.caption).foregroundStyle(RelayPalette.warning) }
            }
            .padding(24)
        } actions: {
            Button("取消") { dismiss() }.relayAction().keyboardShortcut(.cancelAction)
            Button("保存待确认") {
                store.saveCard(card)
                if let storeError = store.errorMessage {
                    error = storeError
                    store.errorMessage = nil
                } else {
                    dismiss()
                }
            }
            .relayAction(prominent: true)
            .keyboardShortcut(.defaultAction)
            .disabled(card.title.trimmed.isEmpty || card.brief.trimmed.isEmpty)
        }
    }
}

private struct CardFields: View {
    let project: RelayProject
    @Binding var card: RelayCard

    private var recipients: [RelayRole] {
        project.roles.filter { role in
            !role.archived && role.id != card.source && (card.kind != .requirements || role.kind == .business)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                CardRoute(
                    source: project.role(card.source)?.name ?? "来源分支",
                    target: project.role(card.target)?.name ?? "接收分支"
                )
                Spacer()
                if card.kind == .task {
                    Picker("接收分支", selection: $card.target) {
                        ForEach(recipients) { role in Text(role.name).tag(role.id) }
                    }
                    .fixedSize()
                }
            }
            VStack(alignment: .leading, spacing: 6) {
                FormLabel("标题")
                TextField("任务标题", text: $card.title)
                    .relayInput()
                    .accessibilityLabel("任务标题")
            }
            VStack(alignment: .leading, spacing: 6) {
                FormLabel("口令")
                RelayTextArea(text: $card.brief, title: "任务口令", minimumHeight: 125)
            }
            VStack(alignment: .leading, spacing: 6) {
                FormLabel("验收条件（可选）")
                RelayTextArea(text: $card.acceptance, title: "验收条件", minimumHeight: 55)
            }
            VStack(alignment: .leading, spacing: 6) {
                FormLabel("我的备注（可选）")
                RelayTextArea(text: $card.note, title: "为什么先不确认、要等谁、有什么顾虑", minimumHeight: 55)
            }
        }
    }
}

struct CardReviewSheet: View {
    let store: RelayStore
    let cardID: UUID
    // 逐张审卡（Linear 收件箱的思路）：待确认卡一多，审完一张直接跳下一张，
    // 不用关掉再点；没有下一张时审完就关掉。由 WorkspaceView 按待确认列表算好传进来。
    var nextPendingID: UUID? = nil
    // 上一张待确认：逐张审卡时想回看刚审过的那张，不用关掉详情
    // 再去列表里找；和下一张同一条线，由 WorkspaceView 算好传进来。
    var previousPendingID: UUID? = nil
    var pendingRemaining: Int = 0
    var advance: ((UUID) -> Void)? = nil

    @Environment(\.dismiss) private var dismiss
    @State private var editing: RelayCard?
    @State private var confirmation: ReviewConfirmation?
    @State private var error: String?
    // 复制口令后的“已复制”提示：两秒后恢复，避免一直停在已复制上。
    @State private var copiedPrompt = false
    @State private var promptCopyCount = 0
    // 复制整张卡后的“已复制”提示：和复制口令各记各的，免得两个按钮一起变。
    @State private var copiedCard = false
    @State private var cardCopyCount = 0
    // 复制未完成验收项后的“已复制”提示：和复制口令同一口径，两秒后恢复。
    @State private var copiedUnchecked = false
    @State private var uncheckedCopyCount = 0
    // 复制全部验收项后的“已复制”提示：和复制未完成各记各的。
    @State private var copiedAllItems = false
    @State private var allItemsCopyCount = 0

    private enum ReviewConfirmation {
        case cancel
        case recover(delivered: Bool)

        var title: String {
            switch self {
            case .cancel: "撤销这张卡片？"
            case .recover: "确认核对结果"
            }
        }

        var message: String {
            switch self {
            case .cancel: "撤销后会保留记录。"
            case .recover(delivered: true): "将这张卡记录为已送达。"
            case .recover(delivered: false): "请先在原会话中核对。重新发送需要再次审核。"
            }
        }
    }

    var body: some View {
        if let project = store.project, let card = project.cards.first(where: { $0.id == cardID }) {
            DialogFrame(
                title: editing == nil ? "\(card.kind.title)详情" : "编辑任务卡",
                symbol: editing == nil ? "arrow.up.right.square" : "square.and.pencil",
                width: 660
            ) {
                if let editing {
                    VStack(alignment: .leading, spacing: 10) {
                        CardFields(project: project, card: Binding(
                            get: { self.editing ?? editing },
                            set: { self.editing = $0 }
                        ))
                        if let error { Text(error).font(.caption).foregroundStyle(RelayPalette.warning) }
                    }
                    .padding(24)
                } else {
                    preview(card: card, in: project)
                }
            } actions: {
                buttons(card: card, in: project)
            }
            .confirmationDialog(
                confirmation?.title ?? "",
                isPresented: Binding(
                    get: { confirmation != nil },
                    set: { if !$0 { confirmation = nil } }
                ),
                presenting: confirmation
            ) { action in
                switch action {
                case .cancel:
                    Button("撤销卡片", role: .destructive) {
                        store.cancelCard(cardID)
                        advanceOrDismiss()
                    }
                case .recover(let delivered):
                    Button(delivered ? "记为已送达" : "移回待确认") {
                        store.resolveUncertainCard(cardID, delivered: delivered)
                    }
                }
                Button("返回", role: .cancel) {}
            } message: { action in
                Text(action.message)
            }
        } else {
            ContentUnavailableView("找不到这张卡片", systemImage: "tray")
                .frame(width: 520, height: 250)
        }
    }

    private func preview(card: RelayCard, in project: RelayProject) -> some View {
        let recipient = project.role(card.target)
        let targetName = recipient?.name ?? "接收分支"
        let needsReview = card.status == .failed || card.status == .uncertain
        let statusColor = switch card.status {
        case .cancelled: RelayPalette.muted
        case .failed, .uncertain: RelayPalette.warning
        case .sent, .returned: RelayPalette.sent
        case .pending, .sending: RelayPalette.accent
        }

        return VStack(alignment: .leading, spacing: 15) {
            HStack(alignment: .top, spacing: 14) {
                Text(card.title)
                    .font(.system(size: 21, weight: .semibold))
                    .tracking(-0.35)
                    .lineLimit(2)
                    .help(card.title)
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    // 复制标题（Linear / GitHub 复制议题标题的思路，和复制
                    // 口令、复制卡片同一条线）：汇报里只写这张卡叫什么时
                    // 右键直接抄，不用在标题上拖选；标题截断成两行时也
                    // 抄得到全文。
                    .contextMenu {
                        Button("复制标题") { _ = copyMessageText(card.title) }
                    }
                Label {
                    Text(card.status.title)
                        .font(.system(size: 11, weight: .semibold))
                } icon: {
                    Circle().fill(statusColor).frame(width: 5, height: 5)
                }
                .fixedSize()
                .foregroundStyle(statusColor)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(statusColor.opacity(0.12), in: Capsule())
            }

            HStack(spacing: 12) {
                routeEndpoint("来源", role: project.role(card.source), fallback: "来源分支")
                Image(systemName: "arrow.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(RelayPalette.accent)
                    .accessibilityHidden(true)
                routeEndpoint("接收", role: recipient, fallback: targetName)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .background(RelayPalette.slip.opacity(0.74), in: RoundedRectangle(cornerRadius: 12))
            .overlay { RoundedRectangle(cornerRadius: 12).strokeBorder(RelayPalette.line) }

            // 确认发送被禁用的原因：灰掉的按钮不说原因，等于让用户猜是卡坏了
            // 还是自己没权限；接收分支归档了发不出去、正在执行要等它结束。
            // 只有待确认卡才有确认按钮，别的状态不显示这行。
            if card.status == .pending {
                if project.role(card.target)?.archived == true {
                    HStack(spacing: 5) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(RelayPalette.warning)
                            .accessibilityHidden(true)
                        Text("接收分支已归档，无法发送；恢复分支后才能确认。")
                            .font(.system(size: 12))
                            .foregroundStyle(RelayPalette.warning)
                    }
                } else if store.isRunning(card.target) {
                    HStack(spacing: 5) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(RelayPalette.warning)
                            .accessibilityHidden(true)
                        Text("接收分支正在执行，等它结束再确认发送。")
                            .font(.system(size: 12))
                            .foregroundStyle(RelayPalette.warning)
                    }
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 7) {
                    Image(systemName: "text.alignleft")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(RelayPalette.accent)
                        .accessibilityHidden(true)
                    FormLabel("发送口令")
                    Spacer(minLength: 4)
                    // 复制口令（Linear / GitHub 的复制按钮思路）：口令要贴到别处核对时，
                    // 不用全选再复制，点一下就带走；已复制两秒后恢复。
                    Button(copiedPrompt ? "已复制" : "复制口令") {
                        copiedPrompt = copyMessageText(RelayProtocol.delivery(card, project: project, nickname: targetName))
                        if copiedPrompt { promptCopyCount += 1 }
                    }
                    .buttonStyle(.borderless)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(copiedPrompt ? RelayPalette.sent : RelayPalette.accent)
                    .help("复制这张卡的发送口令")
                    .accessibilityLabel(copiedPrompt ? "已复制口令" : "复制口令")
                    .task(id: promptCopyCount) {
                        guard copiedPrompt, (try? await Task.sleep(for: .seconds(2))) != nil,
                              !Task.isCancelled else { return }
                        copiedPrompt = false
                    }
                    // 复制整张卡（Linear / GitHub 的复制按钮思路）：标题、状态、
                    // 路由、口令、验收一起带走，贴到文档或 PR 描述里直接能用；
                    // 只复制口令时，标题和验收还得另外抄一遍。
                    Button(copiedCard ? "已复制" : "复制卡片") {
                        copiedCard = copyMessageText(CardExport.cardMarkdown(
                            card: card,
                            sourceName: project.role(card.source)?.name ?? "来源分支",
                            targetName: targetName))
                        if copiedCard { cardCopyCount += 1 }
                    }
                    .buttonStyle(.borderless)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(copiedCard ? RelayPalette.sent : RelayPalette.accent)
                    .help("复制这张卡的 Markdown（标题、状态、路由、口令、验收）")
                    .accessibilityLabel(copiedCard ? "已复制卡片" : "复制卡片")
                    .task(id: cardCopyCount) {
                        guard copiedCard, (try? await Task.sleep(for: .seconds(2))) != nil,
                              !Task.isCancelled else { return }
                        copiedCard = false
                    }
                    if recipient != nil {
                        Text(project.directory)
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundStyle(RelayPalette.muted)
                            .lineLimit(1)
                            .truncationMode(.middle)
                            .help(project.directory)
                    }
                }
                ScrollView {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(RelayProtocol.delivery(card, project: project, nickname: targetName))
                            .font(.system(size: 13))
                            .lineSpacing(4)
                        if let attachments = card.attachments, !attachments.isEmpty {
                            FormLabel("附件")
                            SentAttachmentStrip(attachments: attachments, store: store)
                        }
                        if let detail = card.detail {
                            Rectangle()
                                .fill(RelayPalette.line)
                                .frame(height: 1)
                                .padding(.top, 6)
                            FormLabel(needsReview ? "执行状态" : "会话回执")
                            Text(detail)
                                .font(.system(size: 13))
                                .lineSpacing(4)
                                .foregroundStyle(needsReview ? RelayPalette.warning : RelayPalette.muted)
                        }
                        if !card.note.trimmed.isEmpty {
                            Rectangle()
                                .fill(RelayPalette.line)
                                .frame(height: 1)
                                .padding(.top, 6)
                            FormLabel("我的备注")
                            Text(card.note)
                                .font(.system(size: 13))
                                .lineSpacing(4)
                                // 复制备注（Linear 复制议题备注的思路，和卡片行
                                // 右键复制备注同一条线）：详情里看到为什么先
                                // 不确认，右键直接抄走，不用拖选。
                                .contextMenu {
                                    Button("复制备注") {
                                        _ = copyMessageText(card.note.trimmed)
                                    }
                                }
                        }
                    }
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(15)
                }
                .frame(height: 240)
                .background(RelayPalette.paper.opacity(0.75), in: RoundedRectangle(cornerRadius: 12))
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(RelayPalette.line)
                        .allowsHitTesting(false)
                }
            }
            timeline(card: card)
            relatedCards(card: card, in: project)
            acceptanceChecklist(card: card)
            if let error { Text(error).font(.caption).foregroundStyle(RelayPalette.warning) }
        }
        .padding(24)
    }

    /// 关联卡片（Linear 关联议题的思路）：回传卡能跳回原任务卡，任务卡能跳到
    /// 回传卡，不用关掉详情、回列表里翻那条链；没有关联时这一行不显示。
    /// 每行带上对方卡的状态（Linear 关联议题行写状态的思路）：审这张卡
    /// 之前先知道原任务卡回传了没有、回传卡还待不待确认，不用点过去看。
    @ViewBuilder
    private func relatedCards(card: RelayCard, in project: RelayProject) -> some View {
        let related = CardLinks.related(for: card, in: project.cards)
        if related.original != nil || related.result != nil {
            VStack(alignment: .leading, spacing: 8) {
                FormLabel("关联卡片")
                if let original = related.original {
                    Button { advance?(original.id) } label: {
                        Label("查看原任务卡：\(original.title) · \(original.status.title)",
                              systemImage: "arrow.uturn.left")
                            .font(.system(size: 12, weight: .medium))
                    }
                    .buttonStyle(.borderless)
                    .foregroundStyle(RelayPalette.accent)
                    .accessibilityLabel("查看原任务卡：\(original.title)，\(original.status.title)")
                    // 右键复制标题（Linear 关联议题复制标题的思路，和
                    // 卡片行右键复制标题同一条线）：汇报里列原任务卡
                    // 不用跳过去再抄，标题截断也抄得到全文。
                    .contextMenu {
                        Button("复制标题") { _ = copyMessageText(original.title) }
                    }
                }
                if let result = related.result {
                    Button { advance?(result.id) } label: {
                        Label("查看回传卡：\(result.title) · \(result.status.title)",
                              systemImage: "arrow.uturn.right")
                            .font(.system(size: 12, weight: .medium))
                    }
                    .buttonStyle(.borderless)
                    .foregroundStyle(RelayPalette.accent)
                    .accessibilityLabel("查看回传卡：\(result.title)，\(result.status.title)")
                    // 右键复制标题（Linear 关联议题复制标题的思路，和
                    // 原任务卡行同一条线）：汇报里列回传卡不用跳过去
                    // 再抄，标题截断也抄得到全文。
                    .contextMenu {
                        Button("复制标题") { _ = copyMessageText(result.title) }
                    }
                }
            }
        }
    }

    /// 验收清单（Linear / GitHub 的任务清单思路）：验收条件按行拆成可勾选的项，
    /// 审卡时一项一项打勾，漏项一眼看到；没有验收条件时不显示。
    @ViewBuilder
    private func acceptanceChecklist(card: RelayCard) -> some View {
        let items = AcceptanceChecklist.items(from: card.acceptance, checked: Set(card.checkedAcceptance))
        if !items.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 7) {
                    FormLabel("验收清单")
                    Spacer()
                    Text("\(items.filter(\.checked).count)/\(items.count) 已完成")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(RelayPalette.muted)
                    // 复制未完成项：还有几项没过时贴回对话催改，不用逐行抄；
                    // 全勾上了没东西可复制，不给入口。
                    if items.contains(where: { !$0.checked }) {
                        Button(copiedUnchecked ? "已复制" : "复制未完成") {
                            copiedUnchecked = copyMessageText(
                                AcceptanceChecklist.uncheckedText(items: items))
                            if copiedUnchecked { uncheckedCopyCount += 1 }
                        }
                        .buttonStyle(.borderless)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(copiedUnchecked ? RelayPalette.sent : RelayPalette.accent)
                        .help("把没勾选的验收项复制成清单")
                        .accessibilityLabel(copiedUnchecked ? "已复制未完成验收项" : "复制未完成验收项")
                        .task(id: uncheckedCopyCount) {
                            guard copiedUnchecked, (try? await Task.sleep(for: .seconds(2))) != nil,
                                  !Task.isCancelled else { return }
                            copiedUnchecked = false
                        }
                    }
                    // 复制全部验收项：审完把整份验收结果贴到汇报里，勾没勾
                    // 都带上；和复制未完成并排，全勾上了也给。
                    Button(copiedAllItems ? "已复制" : "复制全部") {
                        copiedAllItems = copyMessageText(
                            AcceptanceChecklist.allText(items: items))
                        if copiedAllItems { allItemsCopyCount += 1 }
                    }
                    .buttonStyle(.borderless)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(copiedAllItems ? RelayPalette.sent : RelayPalette.accent)
                    .help("把全部验收项连同勾选状态复制成清单")
                    .accessibilityLabel(copiedAllItems ? "已复制全部验收项" : "复制全部验收项")
                    .task(id: allItemsCopyCount) {
                        guard copiedAllItems, (try? await Task.sleep(for: .seconds(2))) != nil,
                              !Task.isCancelled else { return }
                        copiedAllItems = false
                    }
                    // 全选 / 全不选（Linear / GitHub 的清单全选思路）：验收项一多，
                    // 交付明显通过时一项一项点太费事；全勾上了点一下全取消。
                    Button(AcceptanceChecklist.allChecked(Set(card.checkedAcceptance), count: items.count)
                        ? "全部取消" : "全部勾选") {
                        store.setAllAcceptanceItems(
                            cardID: card.id,
                            checked: !AcceptanceChecklist.allChecked(Set(card.checkedAcceptance), count: items.count))
                    }
                    .buttonStyle(.borderless)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(RelayPalette.accent)
                    .accessibilityLabel(AcceptanceChecklist.allChecked(Set(card.checkedAcceptance), count: items.count)
                        ? "取消全部勾选" : "全部勾选")
                }
                // 验收进度条（Linear / GitHub 的清单进度思路）：只写“2/3 已完成”
                // 不够直观，一条细进度条扫一眼就知道这张卡离能确认还有多远。
                GeometryReader { proxy in
                    ZStack(alignment: .leading) {
                        Capsule().fill(RelayPalette.line)
                        Capsule().fill(RelayPalette.sent)
                            .frame(width: max(0, proxy.size.width * AcceptanceChecklist.progress(items: items)))
                    }
                }
                .frame(height: 4)
                .accessibilityLabel("验收进度 \(Int(AcceptanceChecklist.progress(items: items) * 100))%")
                ForEach(items, id: \.index) { item in
                    Button { store.toggleAcceptanceItem(cardID: card.id, index: item.index) } label: {
                        HStack(spacing: 8) {
                            Image(systemName: item.checked ? "checkmark.circle.fill" : "circle")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(item.checked ? RelayPalette.sent : RelayPalette.muted)
                                .accessibilityHidden(true)
                            Text(item.text)
                                .font(.system(size: 13))
                                .foregroundStyle(item.checked ? RelayPalette.muted : RelayPalette.ink)
                                .strikethrough(item.checked)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(.vertical, 3)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(item.checked ? "已完成" : "未完成")：\(item.text)")
                    // 右键复制这一条（GitHub 任务清单的思路）：只有
                    // 这一项没过时贴回对话催改，不用复制全部再删其余
                    // 几项；勾选状态一起带上，和复制全部同一口径。
                    .contextMenu {
                        Button("复制这一条") {
                            _ = copyMessageText(AcceptanceChecklist.line(item: item))
                        }
                    }
                }
            }
        }
    }

    /// 卡片时间线（Linear / GitHub 的时间线思路）：创建节点 + 最近一次状态变化节点，
    /// 下面一行写这张卡等了多久；待确认放超过一天用警告色提醒。
    private func timeline(card: RelayCard) -> some View {
        let events = CardTimeline.events(for: card)
        let waited = CardTimeline.waitedSeconds(for: card)
        return VStack(alignment: .leading, spacing: 8) {
            FormLabel("时间线")
            ForEach(Array(events.enumerated()), id: \.offset) { index, event in
                HStack(spacing: 8) {
                    Circle()
                        .fill(index == events.count - 1 ? RelayPalette.accent : RelayPalette.muted)
                        .frame(width: 7, height: 7)
                        .accessibilityHidden(true)
                    Text(event.title)
                        .font(.system(size: 12, weight: .medium))
                    Spacer()
                    Text(RelayTime.agoString(from: event.date))
                        .font(.system(size: 11))
                        .foregroundStyle(RelayPalette.muted)
                }
            }
            Text(CardTimeline.waitedLabel(for: card))
                .font(.system(size: 11))
                .foregroundStyle(waited > 86400 ? RelayPalette.warning : RelayPalette.muted)
        }
        // 右键复制时间线（Linear 议题时间线复制的思路，和卡片行
        // 复制创建时间同一条线）：汇报里写这张卡什么时候派的、
        // 等了多久才送达，整份一抄，不用对着相对时间逐项敲。
        .contextMenu {
            Button("复制时间线") { _ = copyMessageText(CardTimeline.text(for: card)) }
        }
    }

    /// 路由端点：来源和接收两端都写分支名、提供方和模型。端点本身
    /// 可以点（Linear 详情页里点负责人跳过去的思路）：审卡时想看来源
    /// 分支那边的上下文、或接收分支跑到哪了，点一下直接打开那个分支，
    /// 不用关掉详情再去侧边栏找；分支已归档或已被删时只是展示、不给点。
    @ViewBuilder
    private func routeEndpoint(_ title: String, role: RelayRole?, fallback: String) -> some View {
        if let role, !role.archived {
            Button {
                store.selectRole(role.id)
                dismiss()
            } label: {
                routeEndpointContent(title, role: role, fallback: fallback, clickable: true)
            }
            .buttonStyle(.plain)
            .help("打开\(role.name)分支的对话")
            .accessibilityLabel("\(title)分支\(role.name)，点一下打开它的对话")
        } else {
            routeEndpointContent(title, role: role, fallback: fallback, clickable: false)
        }
    }

    private func routeEndpointContent(_ title: String, role: RelayRole?,
                                      fallback: String, clickable: Bool) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(RelayPalette.muted)
            HStack(spacing: 7) {
                Image(systemName: role?.kind.symbol ?? "bubble.left")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(RelayPalette.accent)
                    .accessibilityHidden(true)
                Text(role?.name ?? fallback)
                    .font(.system(size: 13, weight: .semibold))
                    .lineLimit(1)
                if clickable {
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(RelayPalette.muted)
                        .accessibilityHidden(true)
                }
                if let role {
                    Text(role.provider.title)
                        .font(.system(size: 10))
                        .foregroundStyle(RelayPalette.muted)
                        .lineLimit(1)
                }
            }
            // 用的模型：审卡时要知道这张卡发过去由哪个模型执行，模型不对
            // 先在详情里看出来，不用确认完才发现；没选具体模型时写“默认模型”，
            // 和 @ 提及建议行同一条口径，不编造模型名。
            if let role {
                Text(role.model.isEmpty ? "默认模型" : role.model)
                    .font(.system(size: 10))
                    .foregroundStyle(RelayPalette.muted)
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    /// 审完一张还有下一张待确认时直接跳过去（逐张审卡），没有就关掉详情页。
    private func advanceOrDismiss() {
        if let next = nextPendingID { advance?(next) } else { dismiss() }
    }

    @ViewBuilder
    private func buttons(card: RelayCard, in project: RelayProject) -> some View {
        if let editing {
            Button("放弃编辑") { self.editing = nil }.relayAction().keyboardShortcut(.cancelAction)
            Button("保存修改") {
                store.saveCard(editing)
                if let storeError = store.errorMessage {
                    error = storeError
                    store.errorMessage = nil
                } else {
                    self.editing = nil
                }
            }
            .relayAction(prominent: true)
            .keyboardShortcut(.defaultAction)
            .disabled(editing.title.trimmed.isEmpty || editing.brief.trimmed.isEmpty)
        } else {
            Button("关闭") { dismiss() }.relayAction().keyboardShortcut(.cancelAction)
            // 看完卡直接跳到接收分支的对话，不用再去侧边栏找。
            if let target = project.role(card.target), !target.archived {
                Button {
                    store.selectRole(target.id)
                    dismiss()
                } label: {
                    Label("打开\(target.name)分支", systemImage: "bubble.left")
                }
                .relayAction()
                .help("打开接收分支的对话")
            }
            // 复制为新卡（Linear 复制议题的思路）：同类任务反复派时不用让
            // AI 重新生成，副本是新的待确认卡，跳过去改几个字就能审；
            // 只给任务卡，回传/子需求卡绑着原任务关联，复制会串账。
            if card.kind == .task {
                Button("复制为新卡") {
                    if let newID = store.duplicateCard(cardID, in: project.id) {
                        advance?(newID)
                    }
                }
                .relayAction()
                .help("复制一张同样的待确认卡，口令、验收、备注和附件照搬")
            }
            if card.status == .pending {
                Button("撤销卡片", role: .destructive) { confirmation = .cancel }
                    .relayAction()
                Button("编辑") { editing = card }.relayAction()
                // 回看上一张待确认：审到一半想对照刚审过的那张，
                // 不用关掉详情再去列表里找；没有上一张时不显示。
                if let previous = previousPendingID {
                    Button {
                        advance?(previous)
                    } label: {
                        Label("上一张待确认", systemImage: "chevron.left")
                    }
                    .relayAction()
                    .help("跳到上一张待确认")
                }
                // 逐张审卡：不用关掉详情页再点下一张，直接跳过去；
                // 没有下一张时不显示，审完确认就关掉。
                if let next = nextPendingID {
                    Button {
                        advance?(next)
                    } label: {
                        Label("下一张待确认", systemImage: "chevron.right")
                    }
                    .relayAction()
                    .help(pendingRemaining > 0 ? "还有 \(pendingRemaining) 张待确认" : "跳到下一张待确认")
                }
                Button {
                    store.confirmCard(cardID)
                    if let storeError = store.errorMessage {
                        error = storeError
                        store.errorMessage = nil
                    } else {
                        advanceOrDismiss()
                    }
                } label: {
                    Label("确认发送", systemImage: "arrow.up.right")
                }
                .relayAction(prominent: true)
                // 键盘确认（Linear 收件箱键盘流的思路）：逐张审卡时看完
                // 一张按 ⌘↩ 就确认并跳下一张，不用鼠标摸到按钮；只在
                // 预览态有这个按钮，编辑态的 ⌘↩ 不会误发。禁用条件和
                // 点按钮同一套，接收分支归档或执行中时按了也没反应。
                .keyboardShortcut(.return, modifiers: .command)
                .disabled(project.role(card.target)?.archived != false || store.isRunning(card.target))
                .help("把口令发给当前接收分支（⌘↩）")
                // 确认后直接看接收分支跑起来：确认完通常就想盯着目标分支
                // 的执行，不用关掉详情页再去侧边栏找；接收分支正在执行或
                // 已归档时不给，和“确认发送”是同一套禁用条件。
                if let target = project.role(card.target), !target.archived {
                    Button {
                        store.confirmCard(cardID)
                        if let storeError = store.errorMessage {
                            error = storeError
                            store.errorMessage = nil
                        } else {
                            store.selectRole(target.id)
                            dismiss()
                        }
                    } label: {
                        Label("确认并打开\(target.name)分支", systemImage: "arrow.up.right.circle")
                    }
                    .relayAction()
                    .disabled(store.isRunning(card.target))
                    .help("把口令发给接收分支，并打开它的对话看执行")
                }
            }
            if card.status == .uncertain || card.status == .failed {
                Button("撤销卡片", role: .destructive) { confirmation = .cancel }
                    .relayAction()
                Button("记为已送达") {
                    confirmation = .recover(delivered: true)
                }
                .relayAction()
                Button("移回待确认") {
                    confirmation = .recover(delivered: false)
                }
                .relayAction()
            }
            if card.status == .cancelled {
                // 恢复为待确认：点错撤销时卡就这么没了，口令、验收、备注
                // 都还在记录里，恢复回来接着审，不用让 AI 重新生成一张。
                Button("恢复为待确认") { store.restoreCard(cardID) }
                    .relayAction()
                    .help("把这张已撤销的卡恢复成待确认，接着审")
            }
        }
    }
}

struct RelayTextArea: View {
    @Binding var text: String
    let title: String
    let minimumHeight: CGFloat
    @FocusState private var focused: Bool

    var body: some View {
        TextEditor(text: $text)
            .font(.system(size: 13))
            .scrollContentBackground(.hidden)
            .focused($focused)
            .padding(7)
            .frame(height: minimumHeight)
            .background(RelayPalette.paper.opacity(0.62), in: RoundedRectangle(cornerRadius: 9))
            .overlay {
                RoundedRectangle(cornerRadius: 9)
                    .strokeBorder(focused ? RelayPalette.accent : RelayPalette.line)
                    .allowsHitTesting(false)
            }
            .accessibilityLabel(title)
    }
}

/// 口令模板管理（Raycast / Slack 的 Snippets 思路）：标题和口令都能改，
/// 空标题或空口令的行不存；点“完成”一次提交整份，删掉的模板一起清掉。
struct TemplatesSheet: View {
    let store: RelayStore

    @Environment(\.dismiss) private var dismiss
    @State private var templates: [PromptTemplate]
    // 导入结果：新加了几条、文件读不懂，都写一句话，不静默失败。
    @State private var importResult: String?

    init(store: RelayStore) {
        self.store = store
        _templates = State(initialValue: store.data.promptTemplates)
    }

    var body: some View {
        DialogFrame(title: "口令模板", symbol: "text.badge.plus", width: 560) {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    // 导出 / 导入（Raycast Snippets 导入导出的思路）：
                    // 模板攒了一堆，换电脑或发给同事时整份带走，
                    // 不用一条一条抄；导入合并进当前列表，重复正文
                    // 跳过，点“完成”才存盘，和改模板同一条路。
                    HStack(spacing: 8) {
                        Button("导出模板…") { exportTemplates() }
                            .relayAction()
                            .disabled(!templates.contains {
                                PromptTemplates.isValid(title: $0.title, body: $0.body)
                            })
                            .help("把模板导出成 JSON 文件")
                        Button("导入模板…") { importTemplates() }
                            .relayAction()
                            .help("从导出的 JSON 文件合并模板进来")
                        if let importResult {
                            Text(importResult)
                                .font(.system(size: 11))
                                .foregroundStyle(RelayPalette.muted)
                                .lineLimit(1)
                        }
                        Spacer()
                    }
                    if templates.isEmpty {
                        Text("还没有模板。点“添加模板”，把每天反复敲的口令存下来，输入框点一下就填进去。")
                            .font(.system(size: 13))
                            .foregroundStyle(RelayPalette.muted)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    ForEach($templates, id: \.id) { $template in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                TextField("模板标题", text: $template.title)
                                    .relayInput()
                                    .accessibilityLabel("模板标题")
                                // 上移/下移排序：模板顺序就是斜杠建议和模板
                                // 菜单的列法，斜杠建议封顶 8 条，天天用的
                                // 排在后面敲 `/` 露不出来；只有一条时不给。
                                if templates.count > 1 {
                                    Button {
                                        templates = PromptTemplates.moved(
                                            templates, id: $template.wrappedValue.id, offset: -1)
                                    } label: {
                                        Label("模板上移", systemImage: "chevron.up").labelStyle(.iconOnly)
                                    }
                                    .buttonStyle(.plain)
                                    .foregroundStyle(RelayPalette.muted)
                                    .disabled(templates.first?.id == $template.wrappedValue.id)
                                    .help("把这条模板往前挪一位")
                                    .accessibilityLabel("模板上移")
                                    Button {
                                        templates = PromptTemplates.moved(
                                            templates, id: $template.wrappedValue.id, offset: 1)
                                    } label: {
                                        Label("模板下移", systemImage: "chevron.down").labelStyle(.iconOnly)
                                    }
                                    .buttonStyle(.plain)
                                    .foregroundStyle(RelayPalette.muted)
                                    .disabled(templates.last?.id == $template.wrappedValue.id)
                                    .help("把这条模板往后挪一位")
                                    .accessibilityLabel("模板下移")
                                }
                                // 复制一条：和旧模板只差几个字时，复制完改几个字就行。
                                Button {
                                    templates = PromptTemplates.duplicated(
                                        $template.wrappedValue, in: templates)
                                } label: {
                                    Label("复制模板", systemImage: "doc.on.doc").labelStyle(.iconOnly)
                                }
                                .buttonStyle(.plain)
                                .foregroundStyle(RelayPalette.muted)
                                .help("复制这条模板")
                                .accessibilityLabel("复制这条模板")
                                Button { templates.removeAll { $0.id == $template.wrappedValue.id } } label: {
                                    Label("删除模板", systemImage: "trash").labelStyle(.iconOnly)
                                }
                                .buttonStyle(.plain)
                                .foregroundStyle(RelayPalette.warning)
                                .help("删除这条模板")
                                .accessibilityLabel("删除这条模板")
                            }
                            RelayTextArea(text: $template.body, title: "模板口令", minimumHeight: 55)
                        }
                        .padding(12)
                        .background(RelayPalette.paper.opacity(0.75), in: RoundedRectangle(cornerRadius: 12))
                        .overlay {
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(RelayPalette.line)
                                .allowsHitTesting(false)
                        }
                        // 右键复制正文/标题（Raycast Snippets 复制片段的思路）：
                        // 模板正文要贴到别处用时，不用点进口令框全选再复制；
                        // 空标题或空正文不给对应的一项。
                        .contextMenu {
                            if !$template.wrappedValue.body.trimmed.isEmpty {
                                Button("复制正文") {
                                    _ = copyMessageText($template.wrappedValue.body.trimmed)
                                }
                            }
                            if !$template.wrappedValue.title.trimmed.isEmpty {
                                Button("复制标题") {
                                    _ = copyMessageText($template.wrappedValue.title.trimmed)
                                }
                            }
                        }
                    }
                    Button { templates.append(PromptTemplate(title: "", body: "")) } label: {
                        Label("添加模板", systemImage: "plus")
                    }
                    .relayAction()
                }
                .padding(24)
            }
            .frame(maxHeight: 420)
        } actions: {
            Button("取消") { dismiss() }.relayAction().keyboardShortcut(.cancelAction)
            Button("完成") {
                store.replaceTemplates(templates)
                dismiss()
            }
            .relayAction(prominent: true)
            .keyboardShortcut(.defaultAction)
        }
    }

    /// 导出模板：导的是当前列表里有效的几条（还没点“完成”的改动
    /// 也算），写成 JSON 文件；失败写进结果行，不静默。
    private func exportTemplates() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = ConversationExport.filename(
            base: "口令模板", fileExtension: "json")
        panel.allowedContentTypes = [.json]
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try PromptTemplates.exportedData(templates)
                .write(to: url, options: .atomic)
            importResult = nil
        } catch {
            importResult = "导出失败：\(error.localizedDescription)"
        }
    }

    /// 导入模板：合并进当前列表（重复正文跳过），点“完成”才存盘；
    /// 文件读不懂时写明失败，现有模板不动。
    private func importTemplates() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        guard panel.runModal() == .OK, let url = panel.url else { return }
        guard let data = try? Data(contentsOf: url),
              let merged = PromptTemplates.imported(from: data, into: templates)
        else {
            importResult = "导入失败：这个文件不是模板导出文件。"
            return
        }
        let added = merged.count - templates.count
        templates = merged
        importResult = added > 0
            ? "已导入 \(added) 条，点“完成”保存。"
            : "没有新模板，文件里的都已经有了。"
    }
}

/// 分支附件一览（Slack / Linear 的文件浏览思路）：本分支发过的所有附件
/// 按消息顺序排，点一下打开文件，图片点一下在应用里看大图；
/// 文件被外部删掉时写明打不开，不报错。
struct AttachmentsSheet: View {
    let store: RelayStore
    let role: RelayRole
    let messages: [RelayMessage]

    @Environment(\.dismiss) private var dismiss
    @State private var previewID: UUID?
    // 类型、发送者、排序、时间范围记进 UserDefaults（Linear 视图状态的思路），
    // 下次打开一览接着上次的口径；文件名搜索是临时找文件用的，不记。
    // 附件按类型筛选（Slack 文件浏览的筛选思路）：图片和文件分开看，
    // 找截图不用在文档里翻，找文档不用在截图里翻。
    @State private var kind: BranchAttachments.Kind = AttachmentListPreferences.load().kind
    // 附件按发送者筛选（Slack 文件浏览按发送者筛的思路）：自己发的
    // 需求截图和 AI 产出的文件分开看。
    @State private var sender: BranchAttachments.Sender = AttachmentListPreferences.load().sender
    // 附件按文件名搜索：和类型筛选叠加用，附件多了先按类型收窄、再按名字找。
    @State private var query = ""
    // 附件排序：默认按消息顺序，大文件多时按大小找最大的、按名字找某个文件。
    @State private var sort: BranchAttachments.Sort = AttachmentListPreferences.load().sort
    // 附件按时间范围筛（Slack / GitHub 搜索时间筛选的思路，和全局
    // 搜索、收藏一览同一条线）：只看这周发的，不用翻几个月前的。
    @State private var range: GlobalSearch.TimeRange = AttachmentListPreferences.load().range
    // 导出结果：拷好几个、跳过几个，导完写一句话，失败的也写清楚。
    @State private var exportResult: String?
    // 键盘导航选中的行（Slack 文件浏览键盘流的思路）：附件多了上下键
    // 移动、回车打开，不用鼠标一行一行点；和待处理总览同一条线。
    @State private var selectedIndex = 0
    // 复制清单后的“已复制”提示：和收藏一览复制同一口径。
    @State private var copiedList = false

    private var entries: [BranchAttachmentEntry] { BranchAttachments.collect(from: messages) }
    private var filtered: [BranchAttachmentEntry] {
        BranchAttachments.sorted(entries: BranchAttachments.search(
            entries: BranchAttachments.filter(
                entries: BranchAttachments.filter(
                    entries: BranchAttachments.filter(entries: entries, kind: kind),
                    sender: sender),
                range: range), query: query), by: sort)
    }

    /// 选中下标越界时夹回最后一行：筛着筛着附件变少了，旧下标别指到空行。
    private var safeSelectedIndex: Int {
        filtered.isEmpty ? 0 : min(selectedIndex, filtered.count - 1)
    }

    /// 是否有筛选动过默认：动过才给“清除筛选”入口，和待处理
    /// 总览同一口径；文件名搜索有自己的清空按钮，不算在这里。
    private var filtering: Bool {
        BranchAttachments.hasActiveFilter(kind: kind, sender: sender,
                                          sort: sort, range: range)
    }

    /// 一键清除筛选：四处筛选全回默认，文件名搜索不动；偏好
    /// 跟着 onChange 存盘，下次打开也是全看。
    private func clearFilters() {
        kind = .all
        sender = .all
        sort = .messageOrder
        range = .all
    }

    var body: some View {
        DialogFrame(title: "附件 · \(role.name)", symbol: "paperclip", width: 520) {
            if entries.isEmpty {
                Text("本分支还没有发过附件。")
                    .font(.system(size: 13))
                    .foregroundStyle(RelayPalette.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(24)
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 6) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(RelayPalette.muted)
                            .accessibilityHidden(true)
                        TextField("按文件名搜…", text: $query)
                            .textFieldStyle(.plain)
                            .font(.system(size: 12))
                        if !query.isEmpty {
                            Button { query = "" } label: {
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
                    Picker("类型", selection: $kind) {
                        ForEach(BranchAttachments.Kind.allCases, id: \.self) { kind in
                            Text(kind.title).tag(kind)
                        }
                    }
                    .pickerStyle(.segmented)
                    .accessibilityLabel("按类型筛选附件")
                    Picker("发送者", selection: $sender) {
                        ForEach(BranchAttachments.Sender.allCases, id: \.self) { sender in
                            Text(sender.title).tag(sender)
                        }
                    }
                    .pickerStyle(.segmented)
                    .accessibilityLabel("按发送者筛选附件")
                    HStack {
                        // 附件总计：筛出来的共几张、合计多大，清理大文件前先看一眼。
                        // 右键复制总计（Finder 状态栏的思路，和附件清单复制同一条线）：
                        // 汇报里写这个分支攒了多少附件、多大，右键直接抄不用逐项数。
                        Text(BranchAttachments.summary(entries: filtered))
                            .font(.system(size: 11))
                            .foregroundStyle(RelayPalette.muted)
                            .contextMenu {
                                Button("复制总计") { _ = copyMessageText(BranchAttachments.summary(entries: filtered)) }
                            }
                        Spacer()
                        // 一键清除筛选（Linear 清除筛选的思路，和待
                        // 处理总览同一条线）：四处筛选都记进偏好，
                        // 找完文件想回到全看时点一下全回默认；文件
                        // 名搜索不动，它有自己的清空按钮。
                        if filtering {
                            Button("清除筛选") { clearFilters() }
                                .buttonStyle(.plain)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(RelayPalette.accent)
                                .help("清除全部筛选和排序，文件名搜索不动")
                                .accessibilityLabel("清除筛选")
                        }
                        // 时间菜单：只看最近发的附件，和类型、发送者、
                        // 文件名叠加筛，复制清单和导出跟着走；口径和
                        // 全局搜索的时间范围一致，记下来下次接着用。
                        Menu {
                            ForEach(GlobalSearch.TimeRange.allCases) { option in
                                Button {
                                    range = option
                                } label: {
                                    if range == option {
                                        Label(option.title, systemImage: "checkmark")
                                    } else {
                                        Text(option.title)
                                    }
                                }
                            }
                        } label: {
                            HStack(spacing: 3) {
                                Text(range.title)
                                Image(systemName: "chevron.up.chevron.down")
                                    .font(.system(size: 9, weight: .medium))
                            }
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(range == .all ? RelayPalette.muted : RelayPalette.accent)
                        }
                        .menuStyle(.borderlessButton)
                        .fixedSize()
                        .help("只看某个时间范围内发的附件")
                        .accessibilityLabel("附件时间范围，当前\(range.title)")
                        Menu("排序：\(sort.title)") {
                            ForEach(BranchAttachments.Sort.allCases, id: \.self) { option in
                                Button(option.title) { sort = option }
                            }
                        }
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(RelayPalette.muted)
                        .accessibilityLabel("附件排序")
                    }
                    if let exportResult {
                        Text(exportResult)
                            .font(.system(size: 11))
                            .foregroundStyle(RelayPalette.muted)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    if filtered.isEmpty {
                        Text(query.trimmed.isEmpty ? "没有符合筛选的附件。" : "没有匹配「\(query.trimmed)」的附件。")
                            .font(.system(size: 13))
                            .foregroundStyle(RelayPalette.muted)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    ScrollViewReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 6) {
                            ForEach(Array(filtered.enumerated()), id: \.offset) { index, entry in
                                attachmentRow(entry, selected: index == safeSelectedIndex)
                                    .id(index)
                            }
                        }
                    }
                    .frame(maxHeight: 400)
                    // 键盘移动选中行时滚到那一行：附件多、滚出去了才选中，
                    // 不跟过去就不知道回车会打开哪个。
                    .onChange(of: selectedIndex) { _, _ in
                        guard !filtered.isEmpty else { return }
                        withAnimation { proxy.scrollTo(safeSelectedIndex) }
                    }
                    }
                    if !filtered.isEmpty {
                        Text("↑↓ 移动 · 回车 打开 · Esc 关闭")
                            .font(.system(size: 11))
                            .foregroundStyle(RelayPalette.muted)
                    }
                }
                .padding(24)
            }
        } actions: {
            // 复制清单（Slack 文件浏览复制清单的思路）：汇报里列这支
            // 发过哪些文件只要剪贴板，不用导出原文件再抄名字；复制
            // 的就是现在筛出来的这几条，没有附件时不给入口。
            Button(copiedList ? "已复制" : "复制清单") {
                NSPasteboard.general.clearContents()
                copiedList = NSPasteboard.general.setString(
                    BranchAttachments.markdown(entries: filtered, roleName: role.name),
                    forType: .string)
            }
            .relayAction()
            .disabled(filtered.isEmpty)
            .help("把现在列出来的附件复制成 Markdown 清单")
            // 导出附件（Finder 的批量导出思路）：附件在磁盘上是原文件，拷到
            // 一个文件夹里就能直接发给别人或归档；筛着的时候只导筛出来的，
            // 想全导不用先把筛选清掉，菜单里另有一项“导出全部”；找不到文件
            // 的跳过，导完写一句话。
            if filtered.count == entries.count {
                Button("导出…") { exportAttachments(filtered) }
                    .relayAction()
                    .disabled(filtered.isEmpty)
                    .help("把当前列出的附件原文件拷到一个文件夹")
            } else {
                Menu("导出…") {
                    Button("导出当前列出的（\(filtered.count) 个）") { exportAttachments(filtered) }
                        .disabled(filtered.isEmpty)
                    Button("导出全部（\(entries.count) 个）") { exportAttachments(entries) }
                        .disabled(entries.isEmpty)
                }
                .relayAction()
                .help("把附件原文件拷到一个文件夹")
            }
            Button("关闭") { dismiss() }
                .relayAction(prominent: true)
                .keyboardShortcut(.cancelAction)
        }
        // 类型、发送者、排序、时间范围一变就存盘，下次打开一览接着这个口径；
        // 筛选或排序一变选中下标回到第一行，旧下标别指到不存在的行。
        .onChange(of: kind) { _, _ in savePreferences(); selectedIndex = 0 }
        .onChange(of: sender) { _, _ in savePreferences(); selectedIndex = 0 }
        .onChange(of: sort) { _, _ in savePreferences(); selectedIndex = 0 }
        .onChange(of: range) { _, _ in savePreferences(); selectedIndex = 0 }
        .onChange(of: query) { _, _ in selectedIndex = 0 }
        // 键盘导航（待处理总览同款）：搜索框获焦时上下键在附件之间
        // 移动，回车打开当前行（图片预览、文件打开，和点一行同一条路）；
        // 没附件时不拦截，免得挡住别的按键。
        .onKeyPress(phases: .down) { press in
            guard !filtered.isEmpty else { return .ignored }
            switch press.key {
            case .downArrow:
                selectedIndex = ConversationSearch.nextIndex(current: safeSelectedIndex, count: filtered.count)
                return .handled
            case .upArrow:
                selectedIndex = ConversationSearch.previousIndex(current: safeSelectedIndex, count: filtered.count)
                return .handled
            case .return:
                open(filtered[safeSelectedIndex])
                return .handled
            default:
                return .ignored
            }
        }
    }

    /// 打开一个附件：图片弹大图预览，文件用默认应用打开；点一行和
    /// 键盘回车走同一条路。
    private func open(_ entry: BranchAttachmentEntry) {
        if entry.attachment.isImage {
            previewID = entry.attachment.id
        } else if let url = store.attachmentURL(entry.attachment), NSWorkspace.shared.open(url) {
            return
        } else {
            store.errorMessage = "无法打开附件「\(entry.attachment.name)」。"
        }
    }

    private func savePreferences() {
        AttachmentListPreferences(kind: kind, sender: sender, sort: sort, range: range).save()
    }

    /// 导出一批附件到用户选的文件夹：找不到文件的跳过，导完写一句话。
    private func exportAttachments(_ entries: [BranchAttachmentEntry]) {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.canCreateDirectories = true
        panel.message = "选择一个文件夹，把附件原文件拷过去。"
        panel.prompt = "导出"
        guard panel.runModal() == .OK, let folder = panel.url else { return }
        let result = store.exportAttachments(entries, to: folder)
        exportResult = result.skipped == 0
            ? "已导出 \(result.copied) 个附件。"
            : "已导出 \(result.copied) 个附件，\(result.skipped) 个找不到文件已跳过。"
    }

    private func attachmentRow(_ entry: BranchAttachmentEntry, selected: Bool) -> some View {
        let url = store.attachmentURL(entry.attachment)
        return Group {
            if entry.attachment.isImage {
                Button { open(entry) } label: {
                    rowContent(entry, url: url, selected: selected)
                }
                .buttonStyle(.plain)
                .help("预览 \(entry.attachment.name)")
                .popover(isPresented: Binding(
                    get: { previewID == entry.attachment.id },
                    set: { if !$0, previewID == entry.attachment.id { previewID = nil } }
                )) {
                    if let url, let image = NSImage(contentsOf: url) {
                        Image(nsImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 420, height: 290)
                            .padding(10)
                            .accessibilityLabel(entry.attachment.name)
                    } else {
                        Text("无法预览此图片。").padding(14)
                    }
                }
            } else {
                Button { open(entry) } label: {
                    rowContent(entry, url: url, selected: selected)
                }
                .buttonStyle(.plain)
                .help("打开 \(entry.attachment.name)")
            }
        }
        // 在 Finder 中显示（macOS 文件浏览的右键思路）：附件在磁盘上的原文件
        // 要改名、压缩或发给别人时，不用先猜它存在哪个目录，直接定位过去。
        // 定位到消息：附件是为哪句话发的，看一眼上下文才知道这文件是干嘛的，
        // 不用关掉一览、回对话里自己翻。
        .contextMenu {
            // 复制文件名（Finder 复制名称的思路，和已发附件条、
            // 全局搜索附件行同一条线）：口令里要引用这个文件名时
            // 右键直接抄，不用对着名字一个字一个字敲；原文件
            // 不在了名字也照样能抄。
            Button("复制文件名") { _ = copyMessageText(entry.attachment.name) }
            // 复制发送时刻（Slack 复制消息时间的思路，和消息行右键
            // 同一条线）：这份附件是哪天随消息发的，右键直接抄完整
            // 时刻进汇报；旧数据没记消息时间的就不给这一项。
            if let created = entry.messageCreated {
                Button("复制发送时刻") { _ = copyMessageText(RelayTime.fullString(from: created)) }
            }
            if let messageID = BranchAttachments.messageID(of: entry, in: messages) {
                Button("定位到消息") {
                    store.jumpToMessage(messageID, in: role.id)
                    dismiss()
                }
            }
            if let url {
                // 复制图片（Slack / Telegram 的思路）：已发附件条右键能复制
                // 图片，一览里也同款，截图想贴到别处不用先跳回消息。
                if entry.attachment.isImage, let image = NSImage(contentsOf: url) {
                    Button("复制图片") {
                        NSPasteboard.general.clearContents()
                        NSPasteboard.general.writeObjects([image])
                    }
                }
                Button("复制文件") {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.writeObjects([url as NSURL])
                }
                // 另存为：已发附件条右键能另存，一览里也同款，图片和
                // 非图片都给，要把原文件留一份到自己的文件夹不用先
                // 跳回消息或去 Finder 里翻附件目录。
                Button("另存为…") {
                    AttachmentSave.save(entry.attachment, from: url) {
                        store.errorMessage = $0
                    }
                }
                Button("在 Finder 中显示") {
                    NSWorkspace.shared.activateFileViewerSelecting([url])
                }
            }
        }
    }

    private func rowContent(_ entry: BranchAttachmentEntry, url: URL?, selected: Bool) -> some View {
        HStack(spacing: 10) {
            // 图片行先看缩略图：截图一多，只看名字分不清哪张是哪张，缩略图
            // 一眼认出来；和已发附件条同一份 AttachmentThumbnail，读不到
            // 文件时回退到通用图标。
            AttachmentThumbnail(attachment: entry.attachment, url: url)
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.attachment.name)
                    .font(.system(size: 13, weight: .medium))
                    .lineLimit(1)
                    .truncationMode(.middle)
                    .frame(maxWidth: .infinity, alignment: .leading)
                // 摘要后面跟大小，再跟消息日期：找文件时一眼看出是几百 KB
                // 还是快 20 MB、是哪天发的，同名文件发过好几次也能分清。
                Text(entry.snippet + (entry.attachment.size.map { " · \(AttachmentSize.string(bytes: $0))" } ?? "")
                     + (entry.messageCreated.map { " · \(RelayTime.agoString(from: $0))" } ?? ""))
                    .font(.system(size: 11))
                    .foregroundStyle(RelayPalette.muted)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            Text(entry.isUserMessage ? "我发的" : "AI 回复")
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(RelayPalette.muted)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        // 键盘选中行加淡色底：上下键移动时知道回车会打开哪个，
        // 和待处理总览同一条线。
        .background(selected ? RelayPalette.accentWash : RelayPalette.paper.opacity(0.75),
                    in: RoundedRectangle(cornerRadius: 10))
        .overlay {
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(RelayPalette.line)
                .allowsHitTesting(false)
        }
    }
}

/// 快捷键一览：帮助菜单里打开，Grokbot 的满胶囊形态——按键是胶囊，说明在右。
struct ShortcutsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""
    // 复制整份表后的“已复制”提示：两秒后恢复，避免一直停在已复制上。
    @State private var copied = false
    @State private var copyCount = 0

    var body: some View {
        let items = KeyboardShortcuts.filter(query: query)
        return DialogFrame(title: "快捷键一览", symbol: "keyboard", width: 420) {
            VStack(alignment: .leading, spacing: 4) {
                // 搜索快捷键（Raycast 命令面板的搜索思路）：二十多条一页页
                // 扫太慢，敲动作或按键直接筛；筛不到时写明，不留一片空。
                HStack(spacing: 6) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(RelayPalette.muted)
                        .accessibilityHidden(true)
                    TextField("按动作或按键搜索…", text: $query)
                        .textFieldStyle(.plain)
                        .font(.system(size: 13))
                    if !query.isEmpty {
                        Button { query = "" } label: {
                            Label("清空搜索", systemImage: "xmark.circle.fill").labelStyle(.iconOnly)
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(RelayPalette.muted)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(RelayPalette.pane, in: Capsule())
                .overlay { Capsule().strokeBorder(RelayPalette.line).allowsHitTesting(false) }
                .padding(.horizontal, 24)
                .padding(.bottom, 8)
                if items.isEmpty {
                    Text("没有匹配「\(query)」的快捷键")
                        .font(.system(size: 12))
                        .foregroundStyle(RelayPalette.muted)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                }
                ForEach(items) { item in
                    HStack(spacing: 12) {
                        Text(item.keys)
                            .font(.system(size: 12, weight: .semibold, design: .monospaced))
                            .padding(.horizontal, 9)
                            .padding(.vertical, 4)
                            .background(RelayPalette.paper, in: Capsule())
                            .overlay { Capsule().strokeBorder(RelayPalette.line).allowsHitTesting(false) }
                        Text(item.action)
                            .font(.system(size: 13))
                            .foregroundStyle(RelayPalette.ink)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 5)
                    // 右键复制这一条（Raycast 命令面板复制清单的
                    // 思路）：只想把某一个键贴进笔记时不用复制整份
                    // 再删其余二十多条；和复制全部同一口径。
                    .contextMenu {
                        Button("复制这一条") {
                            _ = copyMessageText(KeyboardShortcuts.line(item: item))
                        }
                    }
                }
            }
            .padding(.vertical, 12)
        } actions: {
            // 复制整份表（Raycast 命令面板复制清单的思路）：贴进笔记或
            // 发给同事时不用对着一览一条一条抄；筛着的时候只复制筛出的。
            Button(copied ? "已复制" : (query.trimmed.isEmpty ? "复制全部" : "复制筛出的")) {
                copied = copyMessageText(KeyboardShortcuts.text(items: items))
                if copied { copyCount += 1 }
            }
            .relayAction()
            .disabled(items.isEmpty)
            .help("把快捷键表复制成纯文本")
            .task(id: copyCount) {
                guard copied, (try? await Task.sleep(for: .seconds(2))) != nil,
                      !Task.isCancelled else { return }
                copied = false
            }
            Button("好", role: .cancel) { dismiss() }
                .relayAction(prominent: true)
        }
    }
}

/// 诊断日志（VS Code 输出面板的思路）：适配器遇到读不懂的字段或事件时，
/// 只记一条系统日志、不抛错、不编造数据；这里把最近 100 条列出来，轮次丢了
/// 工具调用、历史里冒出不认识的内容时，不用再去翻系统日志。同一标签只记
/// 第一次出现的那条，免得刷屏；清空后同样的内容再出现会重新记。
struct DiagnosticsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var entries = AdapterDiagnostics.entries()
    @State private var copied = false
    @State private var sourceFilter: String? = nil
    @State private var query = ""

    /// 筛过的记录：复制、计数都按筛过的来，刷新时才重新读全部。
    private var filteredEntries: [DiagnosticEntry] {
        AdapterDiagnostics.filtered(entries, source: sourceFilter, query: query)
    }

    private var isFiltering: Bool { sourceFilter != nil || !query.trimmed.isEmpty }

    /// 菜单里有的来源：只列当前日志里出现过的，固定顺序在前。
    private var availableSources: [String] {
        let present = Set(entries.map(\.source))
        return ["Codex", "Claude", "自配模型"].filter { present.contains($0) }
            + present.filter { !["Codex", "Claude", "自配模型"].contains($0) }.sorted()
    }

    var body: some View {
        DialogFrame(title: "诊断日志", symbol: "stethoscope", width: 560) {
            if entries.isEmpty {
                Text("还没有诊断记录。适配器遇到读不懂的字段或事件时，会记在这里。")
                    .font(.system(size: 13))
                    .foregroundStyle(RelayPalette.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(24)
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    // 按来源筛选（Xcode 控制台的来源筛选思路）：Codex、Claude、
                    // 自配模型的未知内容混在一起时，只看其中一家的；复制也只
                    // 复制筛出来的，贴到 issue 里不用再一行行挑。
                    HStack(spacing: 6) {
                        Text("来源：")
                            .font(.system(size: 12))
                            .foregroundStyle(RelayPalette.muted)
                        Menu {
                            Button { sourceFilter = nil } label: {
                                if sourceFilter == nil {
                                    Label("全部", systemImage: "checkmark")
                                } else { Text("全部") }
                            }
                            ForEach(availableSources, id: \.self) { source in
                                Button { sourceFilter = source } label: {
                                    if sourceFilter == source {
                                        Label(source, systemImage: "checkmark")
                                    } else { Text(source) }
                                }
                            }
                        } label: {
                            HStack(spacing: 3) {
                                Text(sourceFilter ?? "全部")
                                Image(systemName: "chevron.down").font(.system(size: 8, weight: .semibold))
                            }
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(RelayPalette.muted)
                        }
                        .menuStyle(.borderlessButton)
                        .help("只看某个来源的诊断记录")
                        .accessibilityLabel("诊断日志来源筛选，当前\(sourceFilter ?? "全部")")
                        // 关键字搜索（Xcode 控制台过滤框的思路）：记下某个未知
                        // 字段名时直接搜它，不用一百条一行行扫。
                        HStack(spacing: 5) {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(RelayPalette.muted)
                            TextField("搜关键字…", text: $query)
                                .textFieldStyle(.plain)
                                .font(.system(size: 12))
                                .frame(width: 150)
                            if !query.isEmpty {
                                Button { query = "" } label: {
                                    Label("清空搜索", systemImage: "xmark.circle.fill").labelStyle(.iconOnly)
                                }
                                .buttonStyle(.plain)
                                .foregroundStyle(RelayPalette.muted)
                                .help("清空关键字")
                            }
                        }
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .background(RelayPalette.pane, in: Capsule())
                        Spacer()
                        // 一键清除筛选（Linear 清除筛选的思路，和待处理
                        // 总览、全局搜索、⌘K 同一条线）：按来源筛着时
                        // 点一下回全部，关键字不动。
                        if AdapterDiagnostics.hasActiveFilter(source: sourceFilter) {
                            Button("清除筛选") { sourceFilter = nil }
                                .buttonStyle(.plain)
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(RelayPalette.accent)
                                .help("清除来源筛选，关键字不动")
                                .accessibilityLabel("清除筛选")
                        }
                        Text("\(filteredEntries.count) 条")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(RelayPalette.muted)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 16)
                    if filteredEntries.isEmpty {
                        Text(query.trimmed.isEmpty ? "这个来源暂无诊断记录。" : "没有匹配「\(query.trimmed)」的诊断记录。")
                            .font(.system(size: 13))
                            .foregroundStyle(RelayPalette.muted)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 24)
                            .padding(.bottom, 24)
                    } else {
                        ScrollView {
                            VStack(alignment: .leading, spacing: 6) {
                                ForEach(filteredEntries, id: \.label) { entry in
                                    HStack(alignment: .top, spacing: 10) {
                                        Text(RelayTime.clockString(from: entry.date))
                                            .font(.system(size: 11, weight: .medium, design: .monospaced))
                                            .foregroundStyle(RelayPalette.muted)
                                        Text(entry.label)
                                            .font(.system(size: 12))
                                            .foregroundStyle(RelayPalette.ink)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 7)
                                    .background(RelayPalette.paper.opacity(0.75), in: RoundedRectangle(cornerRadius: 10))
                                    // 复制这一条（VS Code 输出面板复制单行的思路）：
                                    // 只想把某条未知字段贴进 issue 时右键直接抄，
                                    // 不用复制全部再删掉其余几十行；文案和复制
                                    // 全部、导出文件同一口径。
                                    .contextMenu {
                                        Button("复制这一条") {
                                            _ = copyMessageText(DiagnosticExport.line(entry: entry))
                                        }
                                    }
                                }
                            }
                        }
                        .frame(maxHeight: 400)
                        .padding(.horizontal, 24)
                        .padding(.bottom, 24)
                    }
                }
            }
        } actions: {
            Button("刷新") { entries = AdapterDiagnostics.entries() }
                .relayAction()
                .disabled(entries == AdapterDiagnostics.entries())
            Button(copied ? "已复制" : (isFiltering ? "复制筛出的" : "复制全部")) {
                copied = copyMessageText(DiagnosticExport.text(entries: filteredEntries))
            }
            .relayAction()
            .disabled(filteredEntries.isEmpty)
            Button("导出到文件…") { exportDiagnostics() }
                .relayAction()
                .disabled(filteredEntries.isEmpty)
                .help("把当前列出的诊断记录存成文本文件")
            Button("清空") {
                AdapterDiagnostics.clear()
                entries = []
                sourceFilter = nil
                query = ""
            }
            .relayAction()
            .disabled(entries.isEmpty)
            Button("关闭", role: .cancel) { dismiss() }
                .relayAction(prominent: true)
                .keyboardShortcut(.cancelAction)
        }
    }

    /// 导出到文件：和“复制全部 / 复制筛出的”是同一份文本，筛着来源时只导
    /// 筛出的；写盘失败静默忽略，和代码块“保存为文件”同一口径。
    private func exportDiagnostics() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = DiagnosticExport.filename()
        panel.allowedContentTypes = [.plainText]
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        try? DiagnosticExport.text(entries: filteredEntries).write(to: url, atomically: true, encoding: .utf8)
    }
}

/// 全局搜索面板（Slack 全局搜索的思路）：记得一句话、不记得在哪个分支时，
/// 在整个项目里搜，点一下结果就切到那个分支、滚到那条消息。
struct GlobalSearchSheet: View {
    let store: RelayStore
    @State private var query = ""
    @State private var sort: GlobalSearch.Sort
    // 结果类型（Slack / Linear 的搜索类型筛选思路）：同句话在分支、卡片、
    // 消息、附件里都出现过时，只想看其中一类；默认全部，和以前一样。
    @State private var kind: GlobalSearch.Kind
    // 时间范围（Slack / GitHub 的搜索时间筛选思路）：对话攒久了同句话
    // 在好几个月前都出现过，只想看最近的；分支结果没有时间，不参与筛选。
    @State private var timeRange: GlobalSearch.TimeRange
    // 搜索选项：对话内 ⌘F 第三十三轮已经有了，全局搜索还是不区分大小写
    // 的包含匹配；搜代码标识符时 “Card” 和 “card” 是两个东西，“卡”
    // 不该命中 “卡片”，这里补齐同一口径，默认都关着。
    @State private var options: GlobalSearch.Options
    // 搜索范围：项目一多同句话在别的项目里也命中，开着时只搜当前
    // 打开的项目；偏好记下来，下次打开接着上次的范围。
    @State private var currentProjectOnly: Bool
    // 消息按发送者筛：同句话自己发过、AI 也回过时只看一边的；
    // 只筛消息区，偏好记下来，下次打开接着上次的口径。
    @State private var speaker: MessageSpeaker
    // 只看收藏的消息：收藏攒的是要点，搜词时只想看当时标过的
    // 那几条；只筛消息区，偏好记下来，和发送者同一条线。
    @State private var starredOnly: Bool
    // 只看有附件的消息：记得某句话是跟着截图或文件一起发的时，
    // 只看带了附件的那几条；只筛消息区，偏好记下来，和只看
    // 收藏同一条线。
    @State private var attachmentsOnly: Bool
    // 按回答模型筛消息：分支中途换过模型，同句话好几个模型都
    // 答过时只看某个模型的；只筛消息区。模型名会变、菜单只列
    // 现在搜的范围里出现过的，临时口径不持久化，和收藏一览
    // 按模型筛同一条线。
    @State private var filterModel: String?
    // 只看有备注的卡片：备注里写着为什么先不确认、要等谁，
    // 搜词时只看当时留过话的那几张；只筛卡片区，临时口径
    // 不持久化，和按模型筛同一条线。
    @State private var cardNotedOnly = false
    // 卡片只看有附件：卡是跟着截图或文件一起派的时，只看带了
    // 附件的那几张；只筛卡片区，临时口径不持久化，和卡片
    // 只看有备注同一条线。
    @State private var cardAttachmentsOnly = false
    // 卡片只看验收未完成：验收还没勾完的卡搜词时先挑出来对着
    // 验收审；只筛卡片区，临时口径不持久化，和卡片只看有
    // 附件同一条线。
    @State private var cardUncheckedAcceptanceOnly = false
    // 消息只看已中止：一轮跑到一半被停掉、回复只流出一半，
    // 搜词时只看当时中止的那几条接着问；只筛消息区，临时
    // 口径不持久化，和卡片只看验收未完成同一条线。
    @State private var cancelledOnly = false
    // 附件按类型筛：同名附件里截图和日志文件混在一起时只看
    // 图片或只看文件；只筛附件区，临时口径不持久化，和按
    // 模型筛、卡片只看有备注同一条线。
    @State private var attachmentKind: GlobalSearch.AttachmentKind = .all
    @Environment(\.dismiss) private var dismiss
    // 键盘选中的行：上下键在全部结果之间移动，回车打开当前行；
    // 查询或排序变了就回到第一行，旧下标别指到不存在的行。
    @State private var selectedIndex = 0
    // 最近搜过的词：同一句话隔几天又要搜时，点一下填进搜索框。
    @State private var recents: [String] = RecentSearches.load()
    // 复制结果后的“已复制”提示：和待处理总览复制同一口径。
    @State private var copiedResults = false

    // 筛选偏好（VS Code 搜索开关的思路）：排序、类型、时间范围和两个
    // 开关记进 UserDefaults，下次打开接着上次的口径，不用每回重新点。
    init(store: RelayStore) {
        self.store = store
        let preferences = GlobalSearchPreferences.load()
        _sort = State(initialValue: preferences.sort)
        _kind = State(initialValue: preferences.kind)
        _timeRange = State(initialValue: preferences.timeRange)
        _options = State(initialValue: preferences.options)
        _currentProjectOnly = State(initialValue: preferences.currentProjectOnly)
        _speaker = State(initialValue: preferences.speaker)
        _starredOnly = State(initialValue: preferences.starredOnly)
        _attachmentsOnly = State(initialValue: preferences.attachmentsOnly)
    }

    private func savePreferences() {
        GlobalSearchPreferences(sort: sort, kind: kind,
                                timeRange: timeRange, options: options,
                                currentProjectOnly: currentProjectOnly,
                                speaker: speaker, starredOnly: starredOnly,
                                attachmentsOnly: attachmentsOnly).save()
    }

    /// 是否有筛选动过默认：动过才给“清除筛选”入口，和待处理
    /// 总览同一口径；查询词有自己的清空按钮，不算在这里。
    private var filtering: Bool {
        GlobalSearch.hasActiveFilter(sort: sort, kind: kind, timeRange: timeRange,
                                     options: options,
                                     currentProjectOnly: currentProjectOnly,
                                     speaker: speaker, starredOnly: starredOnly,
                                     attachmentsOnly: attachmentsOnly,
                                     model: filterModel,
                                     cardNotedOnly: cardNotedOnly,
                                     cardAttachmentsOnly: cardAttachmentsOnly,
                                     cardUncheckedAcceptanceOnly: cardUncheckedAcceptanceOnly,
                                     cancelledOnly: cancelledOnly,
                                     attachmentKind: attachmentKind)
    }

    /// 一键清除筛选：十几处筛选全回默认，查询词不动；记进偏好
    /// 的几处跟着 onChange 存盘，下次打开也是全看。
    private func clearFilters() {
        sort = .branchOrder
        kind = .all
        timeRange = .all
        options = GlobalSearch.Options()
        currentProjectOnly = false
        speaker = .all
        starredOnly = false
        attachmentsOnly = false
        filterModel = nil
        cardNotedOnly = false
        cardAttachmentsOnly = false
        cardUncheckedAcceptanceOnly = false
        cancelledOnly = false
        attachmentKind = .all
    }

    /// 实际搜的项目：只搜当前项目开着且有当前项目时就那一个，
    /// 否则全部项目，和以前一样。
    private var scopedProjects: [RelayProject] {
        if currentProjectOnly, let project = store.project { return [project] }
        return store.data.projects
    }

    /// 现在搜的范围里出现过的回答模型：模型菜单只列这些，每行
    /// 写清几条，按出现顺序排；没记模型的老回复和用户消息不
    /// 进菜单，和收藏一览的模型菜单同一条线。
    private var searchModels: [(name: String, count: Int)] {
        var order: [String] = []
        var counts: [String: Int] = [:]
        for project in scopedProjects {
            for role in project.roles {
                for message in role.messages {
                    guard let model = message.model?.trimmed, !model.isEmpty else { continue }
                    if counts[model] == nil { order.append(model) }
                    counts[model, default: 0] += 1
                }
            }
        }
        return order.map { (name: $0, count: counts[$0] ?? 0) }
    }

    // 四区先按查询各算一份，再按类型筛：筛掉的分区为空，计数行与
    // 键盘导航自动跟着走（四区都走同一份 sections 计算属性）。
    private var sections: (roles: [GlobalSearch.RoleHit], cards: [GlobalSearch.CardHit],
                          messages: [GlobalSearch.Hit], attachments: [GlobalSearch.AttachmentHit]) {
        GlobalSearch.sections(roles: allRoleHits, cards: allCardHits, messages: allHits,
                              attachments: allAttachmentHits, kind: kind)
    }

    private var hits: [GlobalSearch.Hit] { sections.messages }
    private var cardHits: [GlobalSearch.CardHit] { sections.cards }
    private var attachmentHits: [GlobalSearch.AttachmentHit] { sections.attachments }
    private var roleHits: [GlobalSearch.RoleHit] { sections.roles }

    private var allHits: [GlobalSearch.Hit] {
        GlobalSearch.filtered(
            GlobalSearch.filtered(
                GlobalSearch.filtered(
                    GlobalSearch.filtered(
                        GlobalSearch.filtered(
                            GlobalSearch.filtered(
                                GlobalSearch.sorted(GlobalSearch.search(in: scopedProjects, query: query, options: options), by: sort),
                                range: timeRange),
                            speaker: speaker),
                        starredOnly: starredOnly),
                    attachmentsOnly: attachmentsOnly),
                model: filterModel),
            cancelledOnly: cancelledOnly)
    }

    private var allCardHits: [GlobalSearch.CardHit] {
        GlobalSearch.filtered(
            GlobalSearch.filtered(
                GlobalSearch.filtered(
                    GlobalSearch.filtered(
                        GlobalSearch.sorted(GlobalSearch.searchCards(in: scopedProjects, query: query, options: options), by: sort),
                        range: timeRange),
                    notedOnly: cardNotedOnly),
                attachmentsOnly: cardAttachmentsOnly),
            uncheckedAcceptanceOnly: cardUncheckedAcceptanceOnly)
    }

    private var allAttachmentHits: [GlobalSearch.AttachmentHit] {
        GlobalSearch.filtered(
            GlobalSearch.filtered(
                GlobalSearch.sorted(GlobalSearch.searchAttachments(in: scopedProjects, query: query, options: options), by: sort),
                range: timeRange),
            attachmentKind: attachmentKind)
    }

    private var allRoleHits: [GlobalSearch.RoleHit] {
        // 正在执行的分支集合：面板按 store.isRunning 填，搜出来的分支行
        // 就能先看到谁在跑，和 ⌘K 行、@ 提及建议行同一条线。
        let runningIDs = Set(store.data.projects.flatMap { project in
            project.roles.filter { store.isRunning($0.id) }.map(\.id)
        })
        // 有草稿的分支集合：面板打开时读一次，和 ⌘K 面板同一条线；
        // 搜出来的分支行就能先看到哪句还留着半截。
        let drafts = ComposerDrafts.load()
        let draftIDs = Set(drafts.keys.filter { ComposerDrafts.hasDraft(for: $0, in: drafts) })
        return GlobalSearch.searchRoles(in: scopedProjects, query: query,
                                        runningIDs: runningIDs, draftIDs: draftIDs,
                                        options: options)
    }

    /// 键盘导航用的扁平结果列：分支、卡片、消息、附件按面板顺序排。
    private var navigationItems: [GlobalSearch.NavigationItem] {
        GlobalSearch.flattened(roles: roleHits, cards: cardHits, messages: hits, attachments: attachmentHits)
    }

    /// 选中下标越界时夹回最后一行：搜着搜着结果变少了，旧下标别指到空行。
    private var safeSelectedIndex: Int {
        navigationItems.isEmpty ? 0 : min(selectedIndex, navigationItems.count - 1)
    }

    /// 还没敲字、列着最近搜索时：上下键在最近搜索之间移动、回车
    /// 填进搜索框，和有结果时同一套键盘流，不用摸鼠标点那一行。
    private var isRecentsMode: Bool {
        query.trimmed.isEmpty && !recents.isEmpty
    }

    /// 最近搜索的选中下标越界时夹回最后一行：删掉一条后旧下标
    /// 别指到不存在的行。
    private var safeRecentIndex: Int {
        recents.isEmpty ? 0 : min(selectedIndex, recents.count - 1)
    }

    /// 当前选中的行是否就是这一行：选中行加淡色底，鼠标没过去也知道
    /// 回车会打开哪一条。
    private func isSelected(_ item: GlobalSearch.NavigationItem) -> Bool {
        navigationItems.isEmpty ? false : navigationItems[safeSelectedIndex].id == item.id
    }

    /// 打开一条结果：和点鼠标走同一条路，分支切项目再切分支，卡片
    /// 跳卡开详情，消息和附件跳到所在消息；卡片跳卡时 store 自己关面板。
    private func open(_ item: GlobalSearch.NavigationItem) {
        switch item {
        case .role(let hit):
            store.selectProject(hit.projectID)
            store.selectRole(hit.roleID)
            dismiss()
        case .card(let hit):
            store.jumpToCard(hit.card.id, in: hit.projectID, to: hit.targetID)
        case .message(let hit):
            store.jumpToMessage(hit.message.id, in: hit.roleID, to: hit.projectID)
            dismiss()
        case .attachment(let hit):
            store.jumpToMessage(hit.messageID, in: hit.roleID, to: hit.projectID)
            dismiss()
        }
        recordRecentSearch()
    }

    /// 记一条最近搜索：同一句话隔几天又要搜时，不用重新敲一遍；
    /// 回车提交或点开一条结果时记，空查询不记。
    private func recordRecentSearch() {
        guard !query.trimmed.isEmpty else { return }
        let updated = RecentSearches.appending(query, to: recents)
        recents = updated
        RecentSearches.save(updated)
    }

    /// 摘要里的命中词加粗（GitHub / Linear 的搜索结果思路）：分段里命中
    /// 的那段加粗，其余保持原样；空查询时整段都不加粗。加粗按搜索选项算，
    /// 和匹配口径一致，区分大小写 / 全词开着时不该加粗的词不加粗。
    private func highlightedText(_ text: String, query: String) -> Text {
        GlobalSearch.highlightedSegments(text, query: query, options: options).reduce(Text("")) { partial, segment in
            partial + Text(segment.text).bold(segment.matched)
        }
    }

    var body: some View {
        DialogFrame(title: "全局搜索", symbol: "magnifyingglass", width: 560) {
            searchPanel
            .onChange(of: starredOnly) { _, _ in selectedIndex = 0; savePreferences() }
            .onChange(of: attachmentsOnly) { _, _ in selectedIndex = 0; savePreferences() }
            .onChange(of: filterModel) { _, _ in selectedIndex = 0 }
            .onChange(of: cardNotedOnly) { _, _ in selectedIndex = 0 }
            .onChange(of: cardAttachmentsOnly) { _, _ in selectedIndex = 0 }
            .onChange(of: cardUncheckedAcceptanceOnly) { _, _ in selectedIndex = 0 }
            .onChange(of: cancelledOnly) { _, _ in selectedIndex = 0 }
            .onChange(of: attachmentKind) { _, _ in selectedIndex = 0 }
            .onKeyPress(phases: .down) { press in handleSearchKeyPress(press) }
        } actions: {
            // 复制结果（和导出同一份 Markdown）：搜到的相关消息、
            // 卡片整份贴进复盘只要剪贴板，不用先存文件再打开抄；
            // 复制的就是现在列出来的这几条，筛选都算数。
            Button(copiedResults ? "已复制" : "复制结果为 Markdown") {
                NSPasteboard.general.clearContents()
                copiedResults = NSPasteboard.general.setString(
                    GlobalSearch.markdown(query: query, roles: roleHits, cards: cardHits,
                                          messages: hits, attachments: attachmentHits),
                    forType: .string)
            }
            .relayAction()
            .disabled(navigationItems.isEmpty)
            .help("把现在列出来的搜索结果复制成 Markdown")
            // 导出结果（和待处理总览、收藏一览导出同一条线）：搜到一堆
            // 相关消息、卡片，整份贴进复盘时不用一条一条点开抄；导的
            // 就是现在列出来的这几条，筛选都算数；没结果时不给入口。
            Button("导出结果为 Markdown…") { exportResults() }
                .relayAction()
                .disabled(navigationItems.isEmpty)
                .help("把现在列出来的搜索结果导出成 Markdown 文件")
            Button("关闭", role: .cancel) { dismiss() }
                .relayAction(prominent: true)
                .keyboardShortcut(.cancelAction)
        }
    }

    /// 全局搜索面板前半段修饰链：和 body 里的后半段分开写，
    /// 一整条链太长编译器类型检查会超时（第六十八轮 CI 红过）。
    private var searchPanel: some View {
        searchContent
            .padding(24)
            .onChange(of: query) { _, _ in selectedIndex = 0 }
            // 筛选一变就存盘：关掉面板再打开还是这个口径；选中下标同时
            // 回到第一行，旧下标别指到不存在的行。
            .onChange(of: sort) { _, _ in selectedIndex = 0; savePreferences() }
            .onChange(of: kind) { _, _ in selectedIndex = 0; savePreferences() }
            .onChange(of: timeRange) { _, _ in selectedIndex = 0; savePreferences() }
            .onChange(of: options) { _, _ in selectedIndex = 0; savePreferences() }
            .onChange(of: currentProjectOnly) { _, _ in selectedIndex = 0; savePreferences() }
            .onChange(of: speaker) { _, _ in selectedIndex = 0; savePreferences() }
    }

    /// 键盘导航（⌘K 快速切换同款）：搜索框获焦时上下键在结果之间
    /// 移动，回车打开当前行；没结果时不拦截，免得挡住别的按键。
    /// 还没敲字、列着最近搜索时同一套键在最近搜索之间移动，
    /// 回车把选中的词填进搜索框。
    private func handleSearchKeyPress(_ press: KeyPress) -> KeyPress.Result {
            if navigationItems.isEmpty {
                guard isRecentsMode else { return .ignored }
                switch press.key {
                case .downArrow:
                    selectedIndex = ConversationSearch.nextIndex(current: safeRecentIndex, count: recents.count)
                    return .handled
                case .upArrow:
                    selectedIndex = ConversationSearch.previousIndex(current: safeRecentIndex, count: recents.count)
                    return .handled
                case .return:
                    query = recents[safeRecentIndex]
                    return .handled
                default:
                    return .ignored
                }
            }
            switch press.key {
            case .downArrow:
                selectedIndex = ConversationSearch.nextIndex(current: safeSelectedIndex, count: navigationItems.count)
                return .handled
            case .upArrow:
                selectedIndex = ConversationSearch.previousIndex(current: safeSelectedIndex, count: navigationItems.count)
                return .handled
            case .return:
                open(navigationItems[safeSelectedIndex])
                return .handled
            default:
                return .ignored
            }
    }

    /// 全局搜索面板主体：从 body 里抽出来单独成一个表达式，
    /// 不然主体加上一长串 onChange 修饰链，编译器类型检查会超时
    /// （第六十八轮 CI 就是这么红的）。
    private var searchContent: some View {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 6) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(RelayPalette.muted)
                        .accessibilityHidden(true)
                    TextField("在全部对话分支、交接卡、附件、分支备注、项目名和项目备注里搜索…", text: $query)
                        .textFieldStyle(.plain)
                        .font(.system(size: 13))
                        .onSubmit { recordRecentSearch() }
                    // 搜索框清空：搜完一轮直接清掉重搜，不用按住删除键一个个删。
                    if !query.isEmpty {
                        Button { query = "" } label: {
                            Label("清空搜索", systemImage: "xmark.circle.fill").labelStyle(.iconOnly)
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(RelayPalette.muted)
                    }
                    // 一键清除筛选（Linear 清除筛选的思路，和待处理
                    // 总览同一条线）：筛选叠了十几处、几处还记进
                    // 偏好，搜完一轮想回到全看时点一下全回默认；
                    // 查询词不动，它有自己的清空按钮。
                    if filtering {
                        Button("清除筛选") { clearFilters() }
                            .buttonStyle(.plain)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(RelayPalette.accent)
                            .fixedSize()
                            .help("清除全部筛选和排序，查询词不动")
                            .accessibilityLabel("清除筛选")
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(RelayPalette.pane, in: Capsule())
                .overlay { Capsule().strokeBorder(RelayPalette.line).allowsHitTesting(false) }
                // 搜索范围：开着时只搜当前打开的项目，别的项目的同名
                // 命中不再占满结果；范围写在开关旁，忘了上次开过也看得出来。
                if let project = store.project {
                    HStack(spacing: 8) {
                        Button { currentProjectOnly.toggle() } label: {
                            Text("只搜当前项目")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(currentProjectOnly ? RelayPalette.paper : RelayPalette.muted)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(currentProjectOnly ? RelayPalette.ink : Color.clear, in: Capsule())
                                .overlay { Capsule().strokeBorder(RelayPalette.line).allowsHitTesting(false) }
                        }
                        .buttonStyle(.plain)
                        .help("只在当前打开的项目里搜")
                        .accessibilityLabel("只搜当前项目")
                        Text(currentProjectOnly ? "只搜「\(project.name)」" : "搜全部项目")
                            .font(.system(size: 11))
                            .foregroundStyle(RelayPalette.muted)
                            .lineLimit(1)
                        Spacer()
                        // 模型菜单：只看某个模型答的消息，和发送者、
                        // 只看收藏、只看有附件叠加筛，导出导的也是
                        // 筛出来的这几条；菜单里只列现在搜的范围里
                        // 出现过的模型，没有带模型的消息时不显示。
                        if !searchModels.isEmpty {
                            Menu {
                                Button {
                                    filterModel = nil
                                } label: {
                                    if filterModel == nil {
                                        Label("全部模型", systemImage: "checkmark")
                                    } else {
                                        Text("全部模型")
                                    }
                                }
                                ForEach(searchModels, id: \.name) { option in
                                    Button {
                                        filterModel = option.name
                                    } label: {
                                        if filterModel == option.name {
                                            Label("\(option.name) · \(option.count) 条",
                                                  systemImage: "checkmark")
                                        } else {
                                            Text("\(option.name) · \(option.count) 条")
                                        }
                                    }
                                }
                            } label: {
                                HStack(spacing: 3) {
                                    Text(filterModel ?? "全部模型")
                                        .lineLimit(1)
                                    Image(systemName: "chevron.up.chevron.down")
                                        .font(.system(size: 9, weight: .medium))
                                }
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(filterModel == nil ? RelayPalette.muted : RelayPalette.accent)
                            }
                            .menuStyle(.borderlessButton)
                            .fixedSize()
                            .help("消息结果只看某个模型答的")
                            .accessibilityLabel("消息模型，当前\(filterModel ?? "全部模型")")
                        }
                        // 只看有附件：记得某句话是跟着截图或文件一起
                        // 发的时，只看带了附件的那几条；只筛消息区，
                        // 开关状态写在药丸上，忘了上次开过也看得出来。
                        Button { attachmentsOnly.toggle() } label: {
                            HStack(spacing: 3) {
                                Image(systemName: "paperclip")
                                    .font(.system(size: 9, weight: .semibold))
                                Text("只看有附件")
                            }
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(attachmentsOnly ? RelayPalette.paper : RelayPalette.muted)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(attachmentsOnly ? RelayPalette.ink : Color.clear, in: Capsule())
                            .overlay { Capsule().strokeBorder(RelayPalette.line).allowsHitTesting(false) }
                        }
                        .buttonStyle(.plain)
                        .help("消息结果只看带了附件的")
                        .accessibilityLabel("只看有附件的消息")
                        // 只看收藏：收藏攒的是要点，搜词时只想看当时
                        // 标过的那几条；只筛消息区，和发送者同一口径，
                        // 开关状态写在药丸上，忘了上次开过也看得出来。
                        Button { starredOnly.toggle() } label: {
                            HStack(spacing: 3) {
                                Image(systemName: starredOnly ? "star.fill" : "star")
                                    .font(.system(size: 9, weight: .semibold))
                                Text("只看收藏")
                            }
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(starredOnly ? RelayPalette.paper : RelayPalette.muted)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(starredOnly ? RelayPalette.ink : Color.clear, in: Capsule())
                            .overlay { Capsule().strokeBorder(RelayPalette.line).allowsHitTesting(false) }
                        }
                        .buttonStyle(.plain)
                        .help("消息结果只看收藏过的")
                        .accessibilityLabel("只看收藏的消息")
                        // 只看已中止：一轮跑到一半被停掉、回复只流
                        // 出一半，搜词时只看当时中止的那几条接着
                        // 问；只筛消息区，开关状态写在药丸上。
                        Button { cancelledOnly.toggle() } label: {
                            HStack(spacing: 3) {
                                Image(systemName: "stop.circle")
                                    .font(.system(size: 9, weight: .semibold))
                                Text("只看已中止")
                            }
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(cancelledOnly ? RelayPalette.paper : RelayPalette.muted)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(cancelledOnly ? RelayPalette.ink : Color.clear, in: Capsule())
                            .overlay { Capsule().strokeBorder(RelayPalette.line).allowsHitTesting(false) }
                        }
                        .buttonStyle(.plain)
                        .help("消息结果只看已中止的回复")
                        .accessibilityLabel("只看已中止的消息")
                        // 卡片只看有备注：备注里写着为什么先不确认、
                        // 要等谁，搜词时只看当时留过话的那几张；
                        // 只筛卡片区，开关状态写在药丸上。
                        Button { cardNotedOnly.toggle() } label: {
                            Text("卡片有备注")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(cardNotedOnly ? RelayPalette.paper : RelayPalette.muted)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(cardNotedOnly ? RelayPalette.ink : Color.clear, in: Capsule())
                                .overlay { Capsule().strokeBorder(RelayPalette.line).allowsHitTesting(false) }
                        }
                        .buttonStyle(.plain)
                        .help("卡片结果只看写了备注的")
                        .accessibilityLabel("只看有备注的卡片")
                        // 卡片只看有附件：卡是跟着截图或文件一起派
                        // 的时，只看带了附件的那几张；只筛卡片区，
                        // 开关状态写在药丸上。
                        Button { cardAttachmentsOnly.toggle() } label: {
                            HStack(spacing: 3) {
                                Image(systemName: "paperclip")
                                    .font(.system(size: 9, weight: .semibold))
                                Text("卡片有附件")
                            }
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(cardAttachmentsOnly ? RelayPalette.paper : RelayPalette.muted)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(cardAttachmentsOnly ? RelayPalette.ink : Color.clear, in: Capsule())
                            .overlay { Capsule().strokeBorder(RelayPalette.line).allowsHitTesting(false) }
                        }
                        .buttonStyle(.plain)
                        .help("卡片结果只看带了附件的")
                        .accessibilityLabel("只看有附件的卡片")
                        // 卡片只看验收未完成：验收还没勾完的卡搜词
                        // 时先挑出来对着验收审；只筛卡片区，开关
                        // 状态写在药丸上。
                        Button { cardUncheckedAcceptanceOnly.toggle() } label: {
                            Text("卡片验收未完")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(cardUncheckedAcceptanceOnly ? RelayPalette.paper : RelayPalette.muted)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(cardUncheckedAcceptanceOnly ? RelayPalette.ink : Color.clear, in: Capsule())
                                .overlay { Capsule().strokeBorder(RelayPalette.line).allowsHitTesting(false) }
                        }
                        .buttonStyle(.plain)
                        .help("卡片结果只看验收还没勾完的")
                        .accessibilityLabel("只看验收未完成的卡片")
                    }
                }
                if query.trimmed.isEmpty {
                    if !recents.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("最近搜索")
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundStyle(RelayPalette.muted)
                                Spacer()
                                Button("清除") {
                                    recents = []
                                    RecentSearches.save([])
                                }
                                .buttonStyle(.plain)
                                .font(.system(size: 11))
                                .foregroundStyle(RelayPalette.muted)
                            }
                            ForEach(Array(recents.enumerated()), id: \.offset) { index, term in
                                HStack(spacing: 6) {
                                    Button { query = term } label: {
                                        HStack(spacing: 6) {
                                            Image(systemName: "magnifyingglass")
                                                .font(.system(size: 11, weight: .medium))
                                                .foregroundStyle(RelayPalette.muted)
                                                .accessibilityHidden(true)
                                            Text(term)
                                                .font(.system(size: 12))
                                                .foregroundStyle(RelayPalette.ink)
                                                .lineLimit(1)
                                            Spacer()
                                        }
                                        .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityLabel("搜索\(term)")
                                    // 单条删除：敲错的词只删这一条，不用全清把好词一起删掉。
                                    Button {
                                        recents = RecentSearches.removing(term, from: recents)
                                        RecentSearches.save(recents)
                                    } label: {
                                        Label("删除这条最近搜索", systemImage: "xmark")
                                            .labelStyle(.iconOnly)
                                            .font(.system(size: 10, weight: .medium))
                                    }
                                    .buttonStyle(.plain)
                                    .foregroundStyle(RelayPalette.muted)
                                    .help("删除这条最近搜索")
                                    .accessibilityLabel("删除最近搜索\(term)")
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                // 键盘选中行加淡色底：上下键移动时知道回车
                                // 会填哪一条，和搜索结果行同一条线。
                                .background(index == safeRecentIndex
                                            ? RelayPalette.accentWash
                                            : RelayPalette.paper.opacity(0.75),
                                            in: RoundedRectangle(cornerRadius: 10))
                                // 右键复制搜索词（Raycast 历史记录复制的思路）：
                                // 这个词想贴到别处搜或写进汇报时右键直接抄，
                                // 不用先填进搜索框再全选复制。
                                .contextMenu {
                                    Button("复制搜索词") { _ = copyMessageText(term) }
                                }
                            }
                            Text("↑↓ 移动 · 回车 填入 · Esc 关闭")
                                .font(.system(size: 11))
                                .foregroundStyle(RelayPalette.muted)
                        }
                    }
                    Text("敲几个字，在对话分支、交接卡、附件文件名和分支备注里找。已归档的分支不搜。")
                        .font(.system(size: 12))
                        .foregroundStyle(RelayPalette.muted)
                } else if hits.isEmpty && cardHits.isEmpty && attachmentHits.isEmpty && roleHits.isEmpty {
                    Text("没有找到「\(query)」")
                        .font(.system(size: 12))
                        .foregroundStyle(RelayPalette.muted)
                } else {
                    HStack {
                        Text("共 \(hits.count) 条消息 · \(cardHits.count) 张卡 · \(attachmentHits.count) 个附件 · \(roleHits.count) 个分支")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(RelayPalette.muted)
                        Spacer()
                        // 结果类型：同句话在分支、卡片、消息、附件里都出现过时，
                        // 只想看其中一类；筛掉的分区计数是 0，键盘导航也只在留下的区里走。
                        Menu {
                            ForEach(GlobalSearch.Kind.allCases) { option in
                                Button { kind = option } label: {
                                    if kind == option {
                                        Label(option.title, systemImage: "checkmark")
                                    } else {
                                        Text(option.title)
                                    }
                                }
                            }
                        } label: {
                            HStack(spacing: 3) {
                                Image(systemName: "square.stack.3d.up")
                                    .font(.system(size: 9, weight: .medium))
                                Text(kind.title)
                            }
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(RelayPalette.muted)
                        }
                        .menuStyle(.borderlessButton)
                        .help("只看某一类搜索结果")
                        .accessibilityLabel("搜索结果类型，当前\(kind.title)")
                        // 消息发送者：同句话自己发过、AI 也回过时只看一边的，
                        // 和收藏一览、附件一览按发送者筛同一条线；只筛消息区，
                        // 分支、卡片、附件结果不受影响。
                        Menu {
                            ForEach(MessageSpeaker.allCases, id: \.self) { option in
                                Button { speaker = option } label: {
                                    if speaker == option {
                                        Label(option.title, systemImage: "checkmark")
                                    } else {
                                        Text(option.title)
                                    }
                                }
                            }
                        } label: {
                            HStack(spacing: 3) {
                                Image(systemName: "person")
                                    .font(.system(size: 9, weight: .medium))
                                Text(speaker.title)
                            }
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(speaker == .all ? RelayPalette.muted : RelayPalette.accent)
                        }
                        .menuStyle(.borderlessButton)
                        .help("消息结果只看我的消息、AI 回复或交接消息")
                        .accessibilityLabel("消息发送者，当前\(speaker.title)")
                        // 附件类型：同名附件里截图和日志文件混在一起时
                        // 只看图片或只看文件；只筛附件区，计数行与键盘
                        // 导航跟着走，导出导的也是筛出来的这几个。
                        Menu {
                            ForEach(GlobalSearch.AttachmentKind.allCases) { option in
                                Button { attachmentKind = option } label: {
                                    if attachmentKind == option {
                                        Label(option.title, systemImage: "checkmark")
                                    } else {
                                        Text(option.title)
                                    }
                                }
                            }
                        } label: {
                            HStack(spacing: 3) {
                                Image(systemName: "paperclip")
                                    .font(.system(size: 9, weight: .medium))
                                Text(attachmentKind.title)
                            }
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(attachmentKind == .all ? RelayPalette.muted : RelayPalette.accent)
                        }
                        .menuStyle(.borderlessButton)
                        .help("附件结果只看图片或只看文件")
                        .accessibilityLabel("附件类型，当前\(attachmentKind.title)")
                        // 结果排序：同句话在好几个分支出现过时，最新优先先看到
                        // 最近那条；默认按分支顺序，和对话里的顺序一致。
                        Menu {
                            ForEach(GlobalSearch.Sort.allCases) { option in
                                Button { sort = option } label: {
                                    if sort == option {
                                        Label(option.title, systemImage: "checkmark")
                                    } else {
                                        Text(option.title)
                                    }
                                }
                            }
                        } label: {
                            HStack(spacing: 3) {
                                Image(systemName: "arrow.up.arrow.down")
                                    .font(.system(size: 9, weight: .medium))
                                Text(sort.title)
                            }
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(RelayPalette.muted)
                        }
                        .menuStyle(.borderlessButton)
                        .help("搜索结果按分支顺序或最新优先排序")
                        .accessibilityLabel("搜索结果排序，当前\(sort.title)")
                        // 时间范围：对话攒久了同句话在好几个月前都出现过，
                        // 只想看最近的；分支结果没有时间，不参与筛选。
                        Menu {
                            ForEach(GlobalSearch.TimeRange.allCases) { option in
                                Button { timeRange = option } label: {
                                    if timeRange == option {
                                        Label(option.title, systemImage: "checkmark")
                                    } else {
                                        Text(option.title)
                                    }
                                }
                            }
                        } label: {
                            HStack(spacing: 3) {
                                Image(systemName: "calendar")
                                    .font(.system(size: 9, weight: .medium))
                                Text(timeRange.title)
                            }
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(RelayPalette.muted)
                        }
                        .menuStyle(.borderlessButton)
                        .help("只看某个时间范围内的消息、卡片和附件，分支结果不受影响")
                        .accessibilityLabel("搜索时间范围，当前\(timeRange.title)")
                        // 搜索选项（VS Code / Xcode 的搜索选项思路）：和对话内 ⌘F
                        // 同一对开关，搜代码标识符时更准；切选项后匹配变了，
                        // 从第一行重数。开关都关着时和以前的行为一致。
                        Button { options.caseSensitive.toggle() } label: {
                            Text("Aa")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(options.caseSensitive ? RelayPalette.paper : RelayPalette.muted)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(options.caseSensitive ? RelayPalette.ink : Color.clear, in: Capsule())
                        }
                        .buttonStyle(.plain)
                        .help("区分大小写")
                        .accessibilityLabel("区分大小写")
                        Button { options.wholeWord.toggle() } label: {
                            Text("全词")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(options.wholeWord ? RelayPalette.paper : RelayPalette.muted)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(options.wholeWord ? RelayPalette.ink : Color.clear, in: Capsule())
                        }
                        .buttonStyle(.plain)
                        .help("全词匹配：只找独立成词的命中")
                        .accessibilityLabel("全词匹配")
                    }
                    ScrollViewReader { proxy in
                        ScrollView {
                            LazyVStack(alignment: .leading, spacing: 4) {
                            // 分支命中：只记得分支是干嘛的、不记得叫什么时，
                            // 按备注或模型也能找到；点一下切到那个分支。
                            ForEach(roleHits) { hit in
                                Button { open(.role(hit)) } label: {
                                    VStack(alignment: .leading, spacing: 3) {
                                        HStack(spacing: 6) {
                                            Text(hit.roleName)
                                                .font(.system(size: 11, weight: .semibold))
                                                .foregroundStyle(RelayPalette.accent)
                                            Text(hit.model)
                                                .font(.system(size: 11))
                                                .foregroundStyle(RelayPalette.muted)
                                                .lineLimit(1)
                                            Text(hit.projectName)
                                                .font(.system(size: 11))
                                                .foregroundStyle(RelayPalette.muted)
                                                .lineLimit(1)
                                            // 待确认数：跳过去之前就知道这个分支有没有卡等着审，
                                            // 和侧边栏角标、⌘K 行同一条线；没有时不占地方。
                                            if hit.pending > 0 {
                                                Text("\(hit.pending) 张待确认")
                                                    .font(.system(size: 11, weight: .semibold))
                                                    .foregroundStyle(RelayPalette.accent)
                                            }
                                            // 执行中：提过去的口令要排队等它跑完这一轮，
                                            // 不先说明白，跳过去才发现要等。
                                            if hit.running {
                                                HStack(spacing: 4) {
                                                    Circle()
                                                        .fill(RelayPalette.accent)
                                                        .frame(width: 6, height: 6)
                                                    Text("执行中")
                                                        .font(.system(size: 11, weight: .semibold))
                                                        .foregroundStyle(RelayPalette.accent)
                                                }
                                            }
                                            // 未读消息数：跳过去之前就知道这个分支有
                                            // 新消息没看，和 ⌘K 行同一条线；待确认
                                            // 用暖橙，未读用灰字，不混在一起。
                                            if hit.unread > 0 {
                                                Text("\(hit.unread) 条未读")
                                                    .font(.system(size: 11, weight: .medium))
                                                    .foregroundStyle(RelayPalette.muted)
                                            }
                                            // 草稿标记：切走的分支里还留着半句话，搜到时
                                            // 先标出来，和侧边栏分支行、⌘K 行同一条线；
                                            // 没草稿时不占地方。
                                            if hit.draft {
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
                                        }
                                        if !hit.note.trimmed.isEmpty {
                                            highlightedText(hit.note, query: query)
                                                .font(.system(size: 12))
                                                .foregroundStyle(RelayPalette.ink)
                                                .lineLimit(2)
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                        }
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(isSelected(.role(hit)) ? RelayPalette.accentWash : RelayPalette.paper.opacity(0.75), in: RoundedRectangle(cornerRadius: 10))
                                }
                                .buttonStyle(.plain)
                                .id(GlobalSearch.NavigationItem.role(hit).id)
                                .accessibilityLabel("打开\(hit.roleName)")
                                // 右键复制分支名（Finder / VS Code 复制
                                // 名称的思路，和侧边栏、⌘K 分支行右键
                                // 同一条线）：搜到分支、只想抄名字去写
                                // 文档时，不用先点开再右键侧边栏；有
                                // 备注时连备注也能一起抄。消息、卡片、
                                // 附件行早有右键，分支行这轮补齐。
                                .contextMenu {
                                    Button("复制分支名") { _ = copyMessageText(hit.roleName) }
                                    if !hit.note.trimmed.isEmpty {
                                        Button("复制分支备注") { _ = copyMessageText(hit.note.trimmed) }
                                    }
                                }
                            }
                            ForEach(cardHits) { hit in
                                Button { open(.card(hit)) } label: {
                                    VStack(alignment: .leading, spacing: 3) {
                                        HStack(spacing: 6) {
                                            Text(hit.card.status.title)
                                                .font(.system(size: 11, weight: .semibold))
                                                .foregroundStyle(RelayPalette.accent)
                                            Text(hit.card.title)
                                                .font(.system(size: 11, weight: .semibold))
                                                .foregroundStyle(RelayPalette.ink)
                                                .lineLimit(1)
                                            // 有备注标记：卡片上写了自己的备注（为什么先不确认、
                                            // 要等谁）时，搜到之前就知道这张卡留过话；和交接
                                            // 面板的卡片行同一条线，没备注时不占地方。
                                            if !hit.card.note.trimmed.isEmpty {
                                                Text("有备注")
                                                    .font(.system(size: 11, weight: .medium))
                                                    .foregroundStyle(RelayPalette.accent)
                                            }
                                            Text("\(hit.sourceName) → \(hit.targetName)")
                                                .font(.system(size: 11))
                                                .foregroundStyle(RelayPalette.muted)
                                                .lineLimit(1)
                                            Text(hit.projectName)
                                                .font(.system(size: 11))
                                                .foregroundStyle(RelayPalette.muted)
                                                .lineLimit(1)
                                            // 创建时间：消息和附件结果都有“多久前”，卡片结果
                                            // 没有，同标题的卡分不清哪张是新放的、哪张放了很久。
                                            Text(RelayTime.agoString(from: hit.card.created))
                                                .font(.system(size: 11))
                                                .foregroundStyle(RelayPalette.muted)
                                        }
                                        if !hit.card.brief.trimmed.isEmpty {
                                            highlightedText(hit.card.brief, query: query)
                                                .font(.system(size: 12))
                                                .foregroundStyle(RelayPalette.ink)
                                                .lineLimit(2)
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                        }
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(isSelected(.card(hit)) ? RelayPalette.accentWash : RelayPalette.paper.opacity(0.75), in: RoundedRectangle(cornerRadius: 10))
                                }
                                .buttonStyle(.plain)
                                .id(GlobalSearch.NavigationItem.card(hit).id)
                                .accessibilityLabel("打开\(hit.card.title)")
                                // 右键快捷处理（Linear 列表里直接处理的思路）：搜到
                                // 待确认卡时不用点开详情就能确认或撤销，和交接
                                // 面板、待处理总览的卡片行同一条线；按卡所在的
                                // 项目处理，搜到别的项目的卡也生效。确认仍由
                                // 用户亲手点，审核后才发送不变。
                                .contextMenu {
                                    if hit.card.status == .pending {
                                        Button("确认发送") { store.confirmCard(hit.card.id, in: hit.projectID) }
                                            .disabled(store.isRunning(hit.card.target))
                                        Button("撤销") { store.cancelCard(hit.card.id, in: hit.projectID) }
                                    } else if hit.card.status == .failed || hit.card.status == .uncertain {
                                        Button("撤销") { store.cancelCard(hit.card.id, in: hit.projectID) }
                                    } else if hit.card.status == .cancelled {
                                        Button("恢复为待确认") { store.restoreCard(hit.card.id, in: hit.projectID) }
                                    }
                                    // 复制标题（Linear / GitHub 复制议题标题
                                    // 的思路，和交接面板卡片行同一条线）：
                                    // 搜到这张卡想列进汇报时右键直接抄。
                                    Button("复制标题") { _ = copyMessageText(hit.card.title) }
                                    // 复制创建时间（Slack 复制消息时间的思路，和交接
                                    // 面板卡片行同一条线）：搜到这张卡想写派卡时刻
                                    // 时右键直接抄完整时刻。
                                    Button("复制创建时间") { _ = copyMessageText(RelayTime.fullString(from: hit.card.created)) }
                                    // 复制备注：没写备注不给这一项，和交接面板同一条线。
                                    if !hit.card.note.trimmed.isEmpty {
                                        Button("复制备注") { _ = copyMessageText(hit.card.note.trimmed) }
                                    }
                                    // 复制验收条件：勾没勾一起带上，没写验收
                                    // 不给这一项，和交接面板同一条线。
                                    if !hit.card.acceptance.trimmed.isEmpty {
                                        Button("复制验收条件") {
                                            _ = copyMessageText(AcceptanceChecklist.text(
                                                acceptance: hit.card.acceptance,
                                                checked: Set(hit.card.checkedAcceptance)))
                                        }
                                    }
                                    if let project = store.data.projects.first(where: { $0.id == hit.projectID }) {
                                        Button("复制口令") {
                                            _ = copyMessageText(RelayProtocol.delivery(
                                                hit.card, project: project,
                                                nickname: hit.targetName))
                                        }
                                        // 复制整张卡：标题、状态、路由、口令、验收
                                        // 一起进剪贴板，贴到别处核对不用点开详情
                                        // 再抄，和卡片详情同一条线。
                                        Button("复制整张卡") {
                                            _ = copyMessageText(CardExport.cardMarkdown(
                                                card: hit.card, sourceName: hit.sourceName,
                                                targetName: hit.targetName))
                                        }
                                    }
                                }
                            }
                            ForEach(hits) { hit in
                                Button { open(.message(hit)) } label: {
                                    VStack(alignment: .leading, spacing: 3) {
                                        HStack(spacing: 6) {
                                            Text(hit.roleName)
                                                .font(.system(size: 11, weight: .semibold))
                                                .foregroundStyle(RelayPalette.accent)
                                            Text(hit.message.isUser ? "我的消息" : "AI 回复")
                                                .font(.system(size: 11))
                                                .foregroundStyle(RelayPalette.muted)
                                            // 回答模型：分支中途换过模型时，同一句话在不同模型
                                            // 嘴里是两个答案，跳过去之前先看这句是谁答的；
                                            // 和对话里 AI 回复旁的模型标注同一条线。
                                            if let model = ConversationExport.modelLabel(for: hit.message) {
                                                Text(model)
                                                    .font(.system(size: 11))
                                                    .foregroundStyle(RelayPalette.muted)
                                                    .lineLimit(1)
                                            }
                                            // 收藏标记：星标的消息是对话里的要点，全局搜到时
                                            // 也标出来，跳过去之前就知道这条留过；没收藏时不占地方。
                                            if hit.message.starred {
                                                Image(systemName: "star.fill")
                                                    .font(.system(size: 9, weight: .semibold))
                                                    .foregroundStyle(RelayPalette.accent)
                                                    .accessibilityLabel("已收藏")
                                            }
                                            Text(hit.projectName)
                                                .font(.system(size: 11))
                                                .foregroundStyle(RelayPalette.muted)
                                                .lineLimit(1)
                                            Text(RelayTime.agoString(from: hit.message.created))
                                                .font(.system(size: 11))
                                                .foregroundStyle(RelayPalette.muted)
                                        }
                                        highlightedText(GlobalSearch.snippet(for: hit.message, query: query, options: options), query: query)
                                            .font(.system(size: 12))
                                            .foregroundStyle(RelayPalette.ink)
                                            .lineLimit(2)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(isSelected(.message(hit)) ? RelayPalette.accentWash : RelayPalette.paper.opacity(0.75), in: RoundedRectangle(cornerRadius: 10))
                                }
                                .buttonStyle(.plain)
                                .id(GlobalSearch.NavigationItem.message(hit).id)
                                .accessibilityLabel("跳到\(hit.roleName)的消息")
                                // 右键直接处理（Linear 列表里直接处理的思路，和
                                // 卡片行、附件行同一条线）：搜到一句话想带走或
                                // 留个星标，不用先跳过去再找；收藏按消息所在
                                // 的项目处理，搜到别的项目的消息也生效。复制的
                                // 是显示口径的正文（剥掉角色前缀和交接块），
                                // 和对话里复制同一份。
                                .contextMenu {
                                    Button("复制消息") {
                                        let project = store.data.projects
                                            .first { $0.id == hit.projectID }
                                        let role = project?.role(hit.roleID)
                                        let text = if let project, let role {
                                            ConversationExport.displayText(
                                                for: hit.message, from: role, in: project)
                                        } else {
                                            GlobalSearch.searchableText(hit.message)
                                        }
                                        _ = copyMessageText(text)
                                    }
                                    // 复制发送时刻（Slack 复制消息时间的思路，
                                    // 和对话里消息右键同一条线）：搜到这句想
                                    // 写清是什么时候说的，右键直接抄完整时刻。
                                    Button("复制发送时刻") {
                                        _ = copyMessageText(RelayTime.fullString(from: hit.message.created))
                                    }
                                    // 复制模型名（VS Code 复制模型标识的思路，和对话里
                                    // AI 回复右键同一条线）：搜到这句想写清是谁答的
                                    // 时右键直接抄，没记模型的不给这一项。
                                    if let model = ConversationExport.modelLabel(for: hit.message) {
                                        Button("复制模型名") { _ = copyMessageText(model) }
                                    }
                                    // 复制分支名（Finder / VS Code 复制名称的思路，
                                    // 和分支行右键同一条线）：搜到这句想写清是
                                    // 哪个分支说的，右键直接抄。
                                    Button("复制分支名") { _ = copyMessageText(hit.roleName) }
                                    Button(hit.message.starred ? "取消收藏" : "收藏消息") {
                                        store.toggleStarred(messageID: hit.message.id,
                                                            for: hit.roleID,
                                                            in: hit.projectID)
                                    }
                                }
                            }
                            // 附件命中：只记得文件名、不记得发在哪个分支时也不用
                            // 一个个附件一览翻；点一下跳到它所在的那条消息。
                            ForEach(attachmentHits) { hit in
                                Button { open(.attachment(hit)) } label: {
                                    VStack(alignment: .leading, spacing: 3) {
                                        HStack(spacing: 6) {
                                            Image(systemName: hit.attachment.isImage ? "photo" : "doc")
                                                .font(.system(size: 11, weight: .semibold))
                                                .foregroundStyle(RelayPalette.accent)
                                                .accessibilityHidden(true)
                                            Text(hit.roleName)
                                                .font(.system(size: 11, weight: .semibold))
                                                .foregroundStyle(RelayPalette.accent)
                                            Text(hit.isUser ? "我的消息" : "AI 回复")
                                                .font(.system(size: 11))
                                                .foregroundStyle(RelayPalette.muted)
                                            Text(hit.projectName)
                                                .font(.system(size: 11))
                                                .foregroundStyle(RelayPalette.muted)
                                                .lineLimit(1)
                                            Text(RelayTime.agoString(from: hit.messageCreated))
                                                .font(.system(size: 11))
                                                .foregroundStyle(RelayPalette.muted)
                                        }
                                        highlightedText(hit.attachment.name, query: query)
                                            .font(.system(size: 12))
                                            .foregroundStyle(RelayPalette.ink)
                                            .lineLimit(2)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                        // 消息摘要：同名文件好几个时，只看名字分不清是为哪句话发的，
                                        // 看一眼摘要才知道，不用点进去再翻上下文。
                                        Text(hit.snippet)
                                            .font(.system(size: 11))
                                            .foregroundStyle(RelayPalette.muted)
                                            .lineLimit(1)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                        // 文件大小：搜到同名文件时一眼看出是哪个，旧数据没有大小时不显示。
                                        if let size = hit.attachment.size {
                                            Text(AttachmentSize.string(bytes: size))
                                                .font(.system(size: 11))
                                                .foregroundStyle(RelayPalette.muted)
                                        }
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(isSelected(.attachment(hit)) ? RelayPalette.accentWash : RelayPalette.paper.opacity(0.75), in: RoundedRectangle(cornerRadius: 10))
                                }
                                .buttonStyle(.plain)
                                .id(GlobalSearch.NavigationItem.attachment(hit).id)
                                .accessibilityLabel("跳到\(hit.attachment.name)所在的消息")
                                // 在 Finder 中显示（附件一览同款右键）：全局搜到文件时，
                                // 想改名、压缩或发给别人，不用先跳到消息再去附件一览找，
                                // 在结果上右键直接定位到磁盘上的原文件；复制文件后
                                // 直接粘到 Finder 或别处，不用先跳过去再找。
                                .contextMenu {
                                    // 复制文件名（Finder 复制名称的思路，和
                                    // 已发附件条、附件一览同一条线）：口令
                                    // 里要引用这个文件名时右键直接抄；原
                                    // 文件不在了名字也照样能抄。
                                    Button("复制文件名") { _ = copyMessageText(hit.attachment.name) }
                                    // 复制发送时刻（Slack 复制消息时间的思路，和附件
                                    // 一览同一条线）：搜到的这份附件是哪天随消息发
                                    // 的，右键直接抄完整时刻进汇报。
                                    Button("复制发送时刻") {
                                        _ = copyMessageText(RelayTime.fullString(from: hit.messageCreated))
                                    }
                                    if let url = store.attachmentURL(hit.attachment) {
                                        // 复制图片：和附件一览同款，搜到截图直接进剪贴板。
                                        if hit.attachment.isImage, let image = NSImage(contentsOf: url) {
                                            Button("复制图片") {
                                                NSPasteboard.general.clearContents()
                                                NSPasteboard.general.writeObjects([image])
                                            }
                                        }
                                        Button("复制文件") {
                                            NSPasteboard.general.clearContents()
                                            NSPasteboard.general.writeObjects([url as NSURL])
                                        }
                                        // 另存为：和附件一览同款，搜到的文件直接
                                        // 存一份到自己的文件夹，不用先跳到消息。
                                        Button("另存为…") {
                                            AttachmentSave.save(hit.attachment, from: url) {
                                                store.errorMessage = $0
                                            }
                                        }
                                        Button("在 Finder 中显示") {
                                            NSWorkspace.shared.activateFileViewerSelecting([url])
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .frame(maxHeight: 380)
                    // 键盘移动选中行时滚到那一行：结果多、滚出去了才选中，
                    // 不跟过去就不知道回车会打开哪一条。
                    .onChange(of: selectedIndex) { _, _ in
                        guard !navigationItems.isEmpty else { return }
                        withAnimation { proxy.scrollTo(navigationItems[safeSelectedIndex].id) }
                    }
                    HStack(spacing: 12) {
                        Text("↑↓ 移动 · 回车 打开 · Esc 关闭")
                            .font(.system(size: 11))
                            .foregroundStyle(RelayPalette.muted)
                        Spacer()
                    }
                    }
                }
            }
    }

    private func exportResults() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = ConversationExport.filename(
            base: "全局搜索-\(query.trimmed.capped(20))", fileExtension: "md")
        panel.allowedContentTypes = [UTType(filenameExtension: "md") ?? .plainText]
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try GlobalSearch.markdown(query: query, roles: roleHits, cards: cardHits,
                                      messages: hits, attachments: attachmentHits)
                .write(to: url, atomically: true, encoding: .utf8)
        } catch {
            store.errorMessage = "导出失败：\(error.localizedDescription)"
        }
    }
}

/// 待处理总览（Linear 收件箱的思路）：全部项目的待确认卡按项目分段列出，
/// 点一下切到那个项目、打开卡片详情；没有待确认时显示空态。
/// 跳卡走 store.jumpToCard：它会关掉本面板，工作台再弹卡片详情。
struct PendingOverviewSheet: View {
    let store: RelayStore
    @Environment(\.dismiss) private var dismiss
    // 只看超期：总览里几十张待确认卡时，先把放超过一天的挑出来审，
    // 和交接面板的“只看超期”药丸同一条线；开关记下来，下次打开
    // 接着上次的口径，不用每回重新点。
    @State private var overdueOnly = PendingOverviewPreference.load()
    // 关键字筛选（Linear 收件箱搜索的思路）：总览里几十张卡时按标题、
    // 口令、备注或分支名找那一张，不用一个项目一个项目翻；不持久化，
    // 关掉面板再打开回到空，和诊断日志搜索同一条线。
    @State private var query = ""
    // 按卡片类型筛（Linear 按议题类型过滤的思路）：和交接面板的类型
    // 菜单同一条线，只想先审回传时不用一张一张认；临时口径，不持久化。
    @State private var filterKind: CardKind?
    // 按项目筛（Linear 收件箱按项目过滤的思路）：项目一多总览里
    // 好几个项目的卡混在一起，只想先清一个项目的时收窄到那个
    // 项目；临时口径，不持久化，和类型筛选同一条线。
    @State private var filterProjectID: UUID?
    // 按接收分支筛（Linear 收件箱按负责人过滤的思路）：总览按接收
    // 分支分了段，但段多时还是要滚着找，只想先审发给某一支的卡
    // 时收窄到那一支；临时口径，不持久化，和项目筛选同一条线。
    // 选接收分支时项目筛选跟着切到它所在的项目，免得两个筛选
    // 互相打架看空态。
    @State private var filterTargetID: UUID?
    // 按来源分支筛（Linear 按创建人过滤的思路）：回传卡是开发、
    // 测试发回来的，只想先审某一支发回来的卡时收窄到那一支；
    // 临时口径，不持久化，和接收分支筛选同一条线。选来源分支
    // 时项目筛选跟着切到它所在的项目，免得两个筛选互相打架。
    @State private var filterSourceID: UUID?
    // 按时间范围筛（Slack / GitHub 搜索时间筛选的思路，和全局
    // 搜索、收藏一览、附件一览、交接面板同一条线）：待确认卡
    // 攒了几个月，只想先审这周新派的时收窄到最近；临时口径，
    // 不持久化，和接收/来源筛选同一条线。
    @State private var filterRange: GlobalSearch.TimeRange = .all
    // 只看有备注（Linear 只看带评论议题的思路，和交接面板、
    // 全局搜索卡片只看有备注同一条线）：备注里写着为什么先
    // 不确认、要等谁，跨项目审卡前先挑留过话的几张；临时
    // 口径，不持久化，和接收/来源筛选同一条线。
    @State private var filterNotedOnly = false
    // 只看验收未完成（Linear / GitHub 任务清单只看未完成项的
    // 思路，和交接面板只看验收未完成同一条线）：验收还没勾
    // 完的卡跨项目先挑出来对着验收审；临时口径，不持久化，
    // 和只看有备注同一条线。
    @State private var filterUncheckedAcceptanceOnly = false
    // 只看有附件（Slack 搜索按内容类型筛的思路，和交接面板、
    // 全局搜索卡片只看有附件同一条线）：卡跟着截图或文件一起
    // 派的时跨项目先挑带了附件的对着原图审；临时口径，不
    // 持久化，和只看验收未完成同一条线。
    @State private var filterAttachmentsOnly = false
    // 排序（Linear 收件箱排序的思路）：默认最老优先先审等最久的，
    // 刚派完一轮想先看新回传时切最新优先；和只看超期一起记下来，
    // 下次打开接着上次的口径。
    @State private var sort = PendingOverviewPreference.loadSort()
    // 键盘导航选中的行（Linear 收件箱键盘流的思路）：总览里几十张卡
    // 时上下键移动、回车打开，不用鼠标一张一张点；和全局搜索同一条线。
    @State private var selectedIndex = 0
    // 复制当前筛选后的“已复制”提示：和收藏一览复制同一口径。
    @State private var copiedOverview = false

    private var groups: [PendingOverview.Group] {
        PendingOverview.groups(projects: store.data.projects, overdueOnly: overdueOnly,
                               query: query, kind: filterKind, projectID: filterProjectID,
                               sort: sort, targetID: filterTargetID, sourceID: filterSourceID,
                               range: filterRange, notedOnly: filterNotedOnly,
                               uncheckedAcceptanceOnly: filterUncheckedAcceptanceOnly,
                               attachmentsOnly: filterAttachmentsOnly)
    }

    /// 是否有筛选动过默认：动过才给“清除筛选”入口，和交接面板
    /// 同一口径；关键字有自己的清空按钮，不算在这里。
    private var filtering: Bool {
        PendingOverview.hasActiveFilter(overdueOnly: overdueOnly, kind: filterKind,
                                        projectID: filterProjectID, sort: sort,
                                        targetID: filterTargetID, sourceID: filterSourceID,
                                        range: filterRange, notedOnly: filterNotedOnly,
                                        uncheckedAcceptanceOnly: filterUncheckedAcceptanceOnly,
                                        attachmentsOnly: filterAttachmentsOnly)
    }

    /// 一键清除筛选：十来处筛选全回默认，关键字不动；只看超期和
    /// 排序的偏好跟着 onChange 存盘，下次打开也是全看。
    private func clearFilters() {
        overdueOnly = false
        filterKind = nil
        filterProjectID = nil
        filterTargetID = nil
        filterSourceID = nil
        filterRange = .all
        filterNotedOnly = false
        filterUncheckedAcceptanceOnly = false
        filterAttachmentsOnly = false
        sort = .oldestFirst
    }

    /// 有待确认卡的项目：项目菜单只列这些，选了没卡的项目只会
    /// 看到空态；每个项目几张待确认在菜单行里现算。
    private var pendingProjects: [RelayProject] {
        store.data.projects.filter { PendingOverview.totalPending(in: [$0]) > 0 }
    }

    /// 项目菜单当前选的项目名：没选时写“全部项目”。
    private var filterProjectName: String {
        guard let filterProjectID,
              let project = store.data.projects.first(where: { $0.id == filterProjectID })
        else { return "全部项目" }
        return project.name
    }

    /// 有待确认卡发给它的分支：接收分支菜单只列这些，每行写清
    /// 项目、分支和几张，同名分支靠项目名分清；接收分支已不在
    /// 项目里时不列，那几张卡在全部接收方里照样看得到。
    private var pendingReceivers: [StarredRoleOption] {
        store.data.projects.flatMap { project in
            project.roles.compactMap { role -> StarredRoleOption? in
                let count = project.cards.count {
                    $0.status == .pending && $0.target == role.id
                }
                guard count > 0 else { return nil }
                return StarredRoleOption(id: role.id, projectID: project.id,
                                         label: "\(project.name) · \(role.name) · \(count) 张",
                                         roleName: role.name)
            }
        }
    }

    /// 接收分支菜单当前选的分支名：没选时写“全部接收方”。
    private var filterTargetName: String {
        guard let filterTargetID,
              let option = pendingReceivers.first(where: { $0.id == filterTargetID })
        else { return "全部接收方" }
        return option.roleName
    }

    /// 有待确认卡从它发出的分支：来源分支菜单只列这些，每行
    /// 写清项目、分支和几张，同名分支靠项目名分清；来源分支
    /// 已不在项目里时不列，那几张卡在全部来源里照样看得到。
    private var pendingSenders: [StarredRoleOption] {
        store.data.projects.flatMap { project in
            project.roles.compactMap { role -> StarredRoleOption? in
                let count = project.cards.count {
                    $0.status == .pending && $0.source == role.id
                }
                guard count > 0 else { return nil }
                return StarredRoleOption(id: role.id, projectID: project.id,
                                         label: "\(project.name) · \(role.name) · \(count) 张",
                                         roleName: role.name)
            }
        }
    }

    /// 来源分支菜单当前选的分支名：没选时写“全部来源”。
    private var filterSourceName: String {
        guard let filterSourceID,
              let option = pendingSenders.first(where: { $0.id == filterSourceID })
        else { return "全部来源" }
        return option.roleName
    }

    /// 键盘导航用的扁平卡列：按屏幕上的顺序排，上下键走的顺序和
    /// 眼睛看到的一致。
    private var navigationItems: [PendingOverview.NavigationItem] {
        PendingOverview.flattened(groups: groups)
    }

    /// 选中下标越界时夹回最后一行：筛着筛着卡变少了，旧下标别指到空行。
    private var safeSelectedIndex: Int {
        navigationItems.isEmpty ? 0 : min(selectedIndex, navigationItems.count - 1)
    }

    /// 当前选中的行是否就是这张卡：选中行加淡色底，鼠标没过去也知道
    /// 回车会打开哪一张。
    private func isSelected(_ card: RelayCard) -> Bool {
        navigationItems.isEmpty ? false : navigationItems[safeSelectedIndex].card.id == card.id
    }

    /// 总览里现在列出来的卡数：不过滤时和 totalPending 一致，筛超期时
    /// 只数筛出来的，标题和空态都按这个数写。
    private var shownCount: Int { groups.reduce(0) { $0 + $1.cards.count } }

    var body: some View {
        DialogFrame(title: "待处理总览", symbol: "tray.full", width: 560) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    Text(!query.trimmed.isEmpty || filterKind != nil || filterProjectID != nil || filterTargetID != nil || filterSourceID != nil || filterRange != .all || filterNotedOnly || filterUncheckedAcceptanceOnly || filterAttachmentsOnly
                         ? "筛出 \(shownCount) 张待确认交接，按\(sort.title)排。"
                         : overdueOnly
                         ? "全部项目共 \(shownCount) 张超期待确认交接，按\(sort.title)排。"
                         : "全部项目共 \(PendingOverview.totalPending(in: store.data.projects)) 张待确认交接，按\(sort.title)排。")
                        .font(.system(size: 12))
                        .foregroundStyle(RelayPalette.muted)
                    Spacer()
                    // 排序菜单：最老优先先审等最久的，最新优先先看刚
                    // 回传的；段内顺序、键盘导航和导出都跟着走。
                    Menu {
                        ForEach(PendingOverview.Sort.allCases, id: \.self) { option in
                            Button {
                                sort = option
                            } label: {
                                if sort == option {
                                    Label(option.title, systemImage: "checkmark")
                                } else {
                                    Text(option.title)
                                }
                            }
                        }
                    } label: {
                        HStack(spacing: 3) {
                            Text(sort.title)
                            Image(systemName: "chevron.up.chevron.down")
                                .font(.system(size: 9, weight: .medium))
                        }
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(sort == .oldestFirst ? RelayPalette.muted : RelayPalette.accent)
                    }
                    .menuStyle(.borderlessButton)
                    .fixedSize()
                    .help("待确认交接的排序")
                    .accessibilityLabel("待确认排序，当前\(sort.title)")
                    // 项目菜单：只看一个项目的待确认，和只看超期、类型、
                    // 关键字叠加筛，导出导的也是筛出来的这几张；菜单里
                    // 只列有待确认卡的项目，每行写清几张。
                    Menu {
                        Button {
                            filterProjectID = nil
                        } label: {
                            if filterProjectID == nil {
                                Label("全部项目", systemImage: "checkmark")
                            } else {
                                Text("全部项目")
                            }
                        }
                        ForEach(pendingProjects) { project in
                            Button {
                                filterProjectID = project.id
                            } label: {
                                if filterProjectID == project.id {
                                    Label("\(project.name) · \(PendingOverview.totalPending(in: [project])) 张",
                                          systemImage: "checkmark")
                                } else {
                                    Text("\(project.name) · \(PendingOverview.totalPending(in: [project])) 张")
                                }
                            }
                        }
                    } label: {
                        HStack(spacing: 3) {
                            Text(filterProjectName)
                            Image(systemName: "chevron.up.chevron.down")
                                .font(.system(size: 9, weight: .medium))
                        }
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(filterProjectID == nil ? RelayPalette.muted : RelayPalette.accent)
                    }
                    .menuStyle(.borderlessButton)
                    .fixedSize()
                    .help("只看一个项目的待确认交接")
                    .accessibilityLabel("待确认项目，当前\(filterProjectName)")
                    // 类型菜单：只看派单、回传或子需求合并，和只看超期、
                    // 关键字叠加筛，导出导的也是筛出来的这几张。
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
                    Toggle("只看超期", isOn: $overdueOnly)
                        .font(.system(size: 12))
                        .foregroundStyle(RelayPalette.muted)
                        .toggleStyle(.switch)
                        .help("只列放超过一天的待确认卡")
                        .accessibilityLabel("只看超期")
                        .onChange(of: overdueOnly) { _, value in
                            PendingOverviewPreference.save(value)
                        }
                    // 一键清除筛选（Linear 收件箱清除筛选的思路，和
                    // 交接面板同一条线）：筛选叠了十来处，审完一轮
                    // 想回到全看时点一下全回默认，不用一个一个点
                    // 回去；关键字不动，它有自己的清空按钮。
                    if filtering {
                        Button("清除筛选") { clearFilters() }
                            .buttonStyle(.plain)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(RelayPalette.accent)
                            .help("清除全部筛选和排序，关键字不动")
                            .accessibilityLabel("清除筛选")
                    }
                }
                HStack(spacing: 8) {
                  HStack(spacing: 6) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(RelayPalette.muted)
                        .accessibilityHidden(true)
                    TextField("按标题、口令、备注或分支名筛…", text: $query)
                        .textFieldStyle(.plain)
                        .font(.system(size: 12))
                        .accessibilityLabel("筛选待确认交接")
                    if !query.isEmpty {
                        Button { query = "" } label: {
                            Label("清空筛选", systemImage: "xmark.circle.fill").labelStyle(.iconOnly)
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(RelayPalette.muted)
                        .help("清空筛选")
                        .accessibilityLabel("清空筛选")
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(RelayPalette.pane, in: Capsule())
                .overlay { Capsule().strokeBorder(RelayPalette.line).allowsHitTesting(false) }
                    // 接收分支菜单：只看发给某一支的待确认，和项目、
                    // 类型、只看超期、关键字叠加筛，导出导的也是筛
                    // 出来的这几张；菜单里只列有待确认卡发给它的分支。
                    Menu {
                        Button {
                            filterTargetID = nil
                        } label: {
                            if filterTargetID == nil {
                                Label("全部接收方", systemImage: "checkmark")
                            } else {
                                Text("全部接收方")
                            }
                        }
                        ForEach(pendingReceivers) { option in
                            Button {
                                filterTargetID = option.id
                                filterProjectID = option.projectID
                            } label: {
                                if filterTargetID == option.id {
                                    Label(option.label, systemImage: "checkmark")
                                } else {
                                    Text(option.label)
                                }
                            }
                        }
                    } label: {
                        HStack(spacing: 3) {
                            Text(filterTargetName)
                            Image(systemName: "chevron.up.chevron.down")
                                .font(.system(size: 9, weight: .medium))
                        }
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(filterTargetID == nil ? RelayPalette.muted : RelayPalette.accent)
                    }
                    .menuStyle(.borderlessButton)
                    .fixedSize()
                    .help("只看发给某个分支的待确认交接")
                    .accessibilityLabel("待确认接收分支，当前\(filterTargetName)")
                    // 来源分支菜单：只看某一支发回来的待确认，和
                    // 项目、类型、接收分支、只看超期、关键字叠加
                    // 筛，导出导的也是筛出来的这几张；菜单里只列
                    // 有待确认卡从它发出的分支。
                    Menu {
                        Button {
                            filterSourceID = nil
                        } label: {
                            if filterSourceID == nil {
                                Label("全部来源", systemImage: "checkmark")
                            } else {
                                Text("全部来源")
                            }
                        }
                        ForEach(pendingSenders) { option in
                            Button {
                                filterSourceID = option.id
                                filterProjectID = option.projectID
                            } label: {
                                if filterSourceID == option.id {
                                    Label(option.label, systemImage: "checkmark")
                                } else {
                                    Text(option.label)
                                }
                            }
                        }
                    } label: {
                        HStack(spacing: 3) {
                            Text(filterSourceName)
                            Image(systemName: "chevron.up.chevron.down")
                                .font(.system(size: 9, weight: .medium))
                        }
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(filterSourceID == nil ? RelayPalette.muted : RelayPalette.accent)
                    }
                    .menuStyle(.borderlessButton)
                    .fixedSize()
                    .help("只看某个分支发出的待确认交接")
                    .accessibilityLabel("待确认来源分支，当前\(filterSourceName)")
                    // 时间范围菜单：只看今天、最近 7 天或最近
                    // 30 天建的待确认卡，和项目、类型、接收/
                    // 来源、只看超期、关键字叠加筛，导出导的
                    // 也是筛出来的这几张。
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
                    .help("只看某个时间范围内建的待确认交接")
                    .accessibilityLabel("待确认时间范围，当前\(filterRange.title)")
                    // 只看有备注药丸：备注里写着为什么先不确认、要等
                    // 谁，跨项目审卡前先把留过话的几张挑出来看，和
                    // 项目、类型、接收/来源、时间、只看超期、关键
                    // 字叠加筛，导出跟着走；开关状态写在药丸上。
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
                    .help("只看写了备注的待确认交接")
                    .accessibilityLabel("只看有备注的待确认交接")
                    // 只看验收未完成药丸：验收还没勾完的卡跨项目
                    // 先挑出来对着验收审，和项目、类型、接收/
                    // 来源、时间、只看超期、只看有备注、关键字
                    // 叠加筛，导出跟着走；开关状态写在药丸上。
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
                    .help("只看验收还没勾完的待确认交接")
                    .accessibilityLabel("只看验收未完成的待确认交接")
                    // 只看有附件药丸：卡跟着截图或文件一起派的时
                    // 跨项目先挑带了附件的对着原图审，和项目、类
                    // 型、接收/来源、时间、只看超期、只看有备注、
                    // 验收未完、关键字叠加筛，导出跟着走；开关
                    // 状态写在药丸上。
                    Button { filterAttachmentsOnly.toggle() } label: {
                        HStack(spacing: 3) {
                            Image(systemName: "paperclip")
                                .font(.system(size: 9, weight: .semibold))
                            Text("有附件")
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
                    .help("只看带了附件的待确认交接")
                    .accessibilityLabel("只看有附件的待确认交接")
                }
                if groups.isEmpty {
                    VStack(spacing: 7) {
                        Image(systemName: "checkmark.circle")
                            .font(.system(size: 22, weight: .light))
                            .accessibilityHidden(true)
                        Text(!query.trimmed.isEmpty
                             ? "没有匹配「\(query.trimmed)」的待确认交接"
                             : filterSourceID != nil
                             ? "这个分支发出的暂无符合筛选的待确认交接"
                             : filterTargetID != nil
                             ? "发给这个分支的暂无符合筛选的待确认交接"
                             : filterProjectID != nil
                             ? "这个项目暂无符合筛选的待确认交接"
                             : filterKind != nil
                             ? "暂无\(filterKind?.title ?? "")待确认交接"
                             : filterNotedOnly
                             ? "暂无写了备注的待确认交接"
                             : filterUncheckedAcceptanceOnly
                             ? "暂无验收未完成的待确认交接"
                             : filterAttachmentsOnly
                             ? "暂无带附件的待确认交接"
                             : filterRange != .all
                             ? "这个时间范围内暂无符合筛选的待确认交接"
                             : overdueOnly ? "暂无超期待确认交接" : "暂无待确认交接")
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundStyle(RelayPalette.muted)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 36)
                } else {
                    ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 16) {
                            ForEach(groups) { group in
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack(spacing: 6) {
                                        Text(group.project.name)
                                            .font(.system(size: 12, weight: .semibold))
                                            .foregroundStyle(RelayPalette.muted)
                                        Text("\(group.cards.count) 张")
                                            .font(.system(size: 11, weight: .medium))
                                            .foregroundStyle(RelayPalette.muted)
                                    }
                                    .padding(.horizontal, 4)
                                    // 分组标题右键复制项目名（Linear 分组标题的思路，
                                    // 和项目菜单复制项目名同一条线）：汇报里写哪个
                                    // 项目积了几张卡，右键直接抄名字不用切过去。
                                    .contextMenu {
                                        Button("复制项目名") { _ = copyMessageText(group.project.name) }
                                    }
                                    // 按接收分支分段：同一项目里好几个分支都有卡等着审时，
                                    // 混在一起分不清哪张是发给谁的，每段写“发给开发 · 2 张”。
                                    ForEach(PendingOverview.sections(for: group)) { section in
                                        Text("发给\(section.targetName) · \(section.cards.count) 张")
                                            .font(.system(size: 11, weight: .semibold))
                                            .foregroundStyle(RelayPalette.muted)
                                            .padding(.horizontal, 4)
                                            .padding(.top, 2)
                                            // 分段标题右键复制接收分支名（同上）：
                                            // 这几张卡是发给谁的，右键直接抄进汇报。
                                            .contextMenu {
                                                Button("复制分支名") { _ = copyMessageText(section.targetName) }
                                            }
                                        ForEach(section.cards) { card in
                                            Button {
                                                store.jumpToCard(card.id, in: group.project.id, to: card.target)
                                            } label: {
                                                VStack(alignment: .leading, spacing: 4) {
                                                    Text(card.title)
                                                        .font(.system(size: 13, weight: .semibold))
                                                        .foregroundStyle(RelayPalette.ink)
                                                        .lineLimit(1)
                                                        .frame(maxWidth: .infinity, alignment: .leading)
                                                    Text(card.brief)
                                                        .font(.system(size: 12))
                                                        .foregroundStyle(RelayPalette.muted)
                                                        .lineLimit(1)
                                                        .frame(maxWidth: .infinity, alignment: .leading)
                                                    HStack(spacing: 6) {
                                                        CardRoute(
                                                            source: group.project.role(card.source)?.name ?? "来源分支",
                                                            target: group.project.role(card.target)?.name ?? "接收分支"
                                                        )
                                                        // 有备注标记：卡片上写了自己的备注（为什么先
                                                        // 不确认、要等谁）时，总览里先标出来，和
                                                        // 交接面板、全局搜索卡片行同一条线。
                                                        if !card.note.trimmed.isEmpty {
                                                            Text("有备注")
                                                                .font(.system(size: 11, weight: .medium))
                                                                .foregroundStyle(RelayPalette.accent)
                                                        }
                                                        Text(RelayTime.agoString(from: card.created))
                                                            .font(.system(size: 11))
                                                            // 超一天的待确认卡用警告色：和交接面板的卡片行
                                                            // 同一条线，在总览里一眼看到哪张被漏了最久。
                                                            .foregroundStyle(CardOverdue.isOverdue(card)
                                                                ? RelayPalette.warning : RelayPalette.muted)
                                                    }
                                                }
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 9)
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                                // 键盘选中行加淡色底：上下键移动时知道
                                                // 回车会打开哪一张，和全局搜索同一条线。
                                                .background(isSelected(card) ? RelayPalette.accentWash : RelayPalette.paper.opacity(0.75),
                                                            in: RoundedRectangle(cornerRadius: 10))
                                            }
                                            .buttonStyle(.plain)
                                            .id(card.id)
                                            .accessibilityLabel("打开\(card.title)")
                                            // 右键快捷处理：同交接面板的卡片行，待确认卡在总览
                                            // 里也能直接确认或撤销，不用先跳过去再点开详情。
                                            // 按卡所在的项目处理：总览汇了全部项目，只查当前
                                            // 项目的话别的项目的卡点了没反应。
                                            .contextMenu {
                                                Button("确认发送") { store.confirmCard(card.id, in: group.project.id) }
                                                    .disabled(store.isRunning(card.target))
                                                Button("撤销") { store.cancelCard(card.id, in: group.project.id) }
                                                // 复制标题（Linear / GitHub 复制议题标题
                                                // 的思路，和交接面板卡片行同一条线）：
                                                // 总览里列这张卡时右键直接抄标题。
                                                Button("复制标题") { _ = copyMessageText(card.title) }
                                                // 复制创建时间（Slack 复制消息时间的思路，和交接
                                                // 面板卡片行同一条线）：行里只显示相对时间，
                                                // 汇报里写派卡时刻时右键直接抄完整时刻。
                                                Button("复制创建时间") { _ = copyMessageText(RelayTime.fullString(from: card.created)) }
                                                // 复制备注：没写备注不给这一项，和交接面板同一条线。
                                                if !card.note.trimmed.isEmpty {
                                                    Button("复制备注") { _ = copyMessageText(card.note.trimmed) }
                                                }
                                                // 复制验收条件：勾没勾一起带上，没写验收
                                                // 不给这一项，和交接面板同一条线。
                                                if !card.acceptance.trimmed.isEmpty {
                                                    Button("复制验收条件") {
                                                        _ = copyMessageText(AcceptanceChecklist.text(
                                                            acceptance: card.acceptance,
                                                            checked: Set(card.checkedAcceptance)))
                                                    }
                                                }
                                                Button("复制口令") {
                                                    _ = copyMessageText(RelayProtocol.delivery(
                                                        card, project: group.project,
                                                        nickname: group.project.role(card.target)?.name ?? "接收分支"))
                                                }
                                                // 复制整张卡：标题、状态、路由、口令、验收
                                                // 一起进剪贴板，贴周报或核对时不用点开
                                                // 详情再抄，和卡片详情同一条线。
                                                Button("复制整张卡") {
                                                    _ = copyMessageText(CardExport.cardMarkdown(
                                                        card: card,
                                                        sourceName: group.project.role(card.source)?.name ?? "来源分支",
                                                        targetName: group.project.role(card.target)?.name ?? "接收分支"))
                                                }
                                            }
                                    }
                                }
                            }
                        }
                    }
                    }
                    .frame(maxHeight: 380)
                    // 键盘移动选中行时滚到那一行：卡多、滚出去了才选中，
                    // 不跟过去就不知道回车会打开哪一张。
                    .onChange(of: selectedIndex) { _, _ in
                        guard !navigationItems.isEmpty else { return }
                        withAnimation { proxy.scrollTo(navigationItems[safeSelectedIndex].id) }
                    }
                    HStack(spacing: 12) {
                        Text("↑↓ 移动 · 回车 打开 · Esc 关闭")
                            .font(.system(size: 11))
                            .foregroundStyle(RelayPalette.muted)
                        Spacer()
                    }
                    }
                }
            }
            .padding(24)
            // 筛选一变选中下标回到第一行，旧下标别指到不存在的行。
            .onChange(of: query) { _, _ in selectedIndex = 0 }
            .onChange(of: filterKind) { _, _ in selectedIndex = 0 }
            .onChange(of: filterProjectID) { _, _ in selectedIndex = 0 }
            .onChange(of: filterTargetID) { _, _ in selectedIndex = 0 }
            .onChange(of: filterSourceID) { _, _ in selectedIndex = 0 }
            .onChange(of: filterRange) { _, _ in selectedIndex = 0 }
            .onChange(of: filterNotedOnly) { _, _ in selectedIndex = 0 }
            .onChange(of: filterUncheckedAcceptanceOnly) { _, _ in selectedIndex = 0 }
            .onChange(of: filterAttachmentsOnly) { _, _ in selectedIndex = 0 }
            .onChange(of: overdueOnly) { _, _ in selectedIndex = 0 }
            .onChange(of: sort) { _, value in
                selectedIndex = 0
                PendingOverviewPreference.save(sort: value)
            }
            // 键盘导航（全局搜索同款）：搜索框获焦时上下键在卡之间移动，
            // 回车打开当前行；没卡时不拦截，免得挡住别的按键。
            .onKeyPress(phases: .down) { press in
                guard !navigationItems.isEmpty else { return .ignored }
                switch press.key {
                case .downArrow:
                    selectedIndex = ConversationSearch.nextIndex(current: safeSelectedIndex, count: navigationItems.count)
                    return .handled
                case .upArrow:
                    selectedIndex = ConversationSearch.previousIndex(current: safeSelectedIndex, count: navigationItems.count)
                    return .handled
                case .return:
                    let item = navigationItems[safeSelectedIndex]
                    store.jumpToCard(item.card.id, in: item.projectID, to: item.card.target)
                    return .handled
                default:
                    return .ignored
                }
            }
        } actions: {
            // 复制总览（和导出同一份 Markdown）：审卡清单贴进周报
            // 只要剪贴板，不用先走保存面板存成文件再打开抄；复制的
            // 就是现在筛出来的这几张，没有卡时不给入口。
            Button(copiedOverview ? "已复制" : "复制为 Markdown") {
                NSPasteboard.general.clearContents()
                copiedOverview = NSPasteboard.general.setString(
                    PendingOverview.markdown(groups: groups, sort: sort),
                    forType: .string)
            }
            .relayAction()
            .disabled(groups.isEmpty)
            .help("把现在列出来的待确认交接复制成 Markdown")
            // 导出总览（Linear 收件箱导出 / GitHub 清单贴汇报的思路）：
            // 审卡前把全部待确认清单发给别人或贴进周报，导的就是现在
            // 筛出来的这几张，和屏幕上看到的一致；没有卡时不给入口。
            Button("导出为 Markdown…") { exportOverview() }
                .relayAction()
                .disabled(groups.isEmpty)
                .help("把现在列出来的待确认交接导出成 Markdown 文件")
            Button("关闭", role: .cancel) { dismiss() }
                .relayAction(prominent: true)
                .keyboardShortcut(.cancelAction)
        }
    }

    private func exportOverview() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = ConversationExport.filename(
            base: "待处理总览", fileExtension: "md")
        panel.allowedContentTypes = [UTType(filenameExtension: "md") ?? .plainText]
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try PendingOverview.markdown(groups: groups, sort: sort)
                .write(to: url, atomically: true, encoding: .utf8)
        } catch {
            store.errorMessage = "导出失败：\(error.localizedDescription)"
        }
    }
}

/// 分支菜单的一行（收藏一览与待处理总览共用）：分支 id、所在项目和菜单文案。
private struct StarredRoleOption: Identifiable {
    let id: UUID
    let projectID: UUID
    let label: String
    let roleName: String
}

/// 收藏一览（Slack Saved Items 的思路）：星标的消息散在各个项目各个
/// 分支里，以前只能进每个分支开“只看收藏”一条条翻；一览按项目、分支
/// 分段列出全部收藏，点一下切到那个项目、跳到那条消息。
struct StarredOverviewSheet: View {
    let store: RelayStore
    @Environment(\.dismiss) private var dismiss
    // 收藏关键字搜索（Slack Saved Items 的搜索思路）：收藏攒多了只记得
    // 大概说了什么时敲词找，不用一个项目一个项目翻。
    @State private var query = ""
    // 按发送者筛（和附件一览按发送者筛同一条线）：自己定的口径和
    // AI 给的结论分开看；临时口径，不持久化。
    @State private var sender: StarredOverview.Sender = .all
    // 按项目筛（Linear 收件箱按项目过滤的思路，和待处理总览同一条
    // 线）：收藏攒在好几个项目里，只想回看一个项目的要点时收窄到
    // 那个项目；临时口径，不持久化。
    @State private var filterProjectID: UUID?
    // 按分支筛（Slack Saved Items 按来源筛的思路）：一个项目里
    // 好几支都留了要点，只想回看其中一支的结论时收窄到那一支；
    // 临时口径，不持久化，和项目筛选同一条线。选分支时项目筛选
    // 跟着切到那一支所在的项目，免得两个筛选互相打架看空态。
    @State private var filterRoleID: UUID?
    // 排序（Slack Saved Items / Notion 列表排序的思路）：默认最新
    // 在上，按时间顺序回看一串要点时切最旧在上；临时口径，
    // 不持久化，和发送者、项目筛选同一条线。
    @State private var sort: StarredOverview.Sort = .newestFirst
    // 按时间范围筛（Slack / GitHub 搜索时间筛选的思路，和全局
    // 搜索同一条线）：收藏攒了几个月，只想回看这周留的要点时
    // 收窄到最近；临时口径，不持久化，和排序同一条线。
    @State private var timeRange: GlobalSearch.TimeRange = .all
    // 只看有附件（Slack 搜索按内容类型筛的思路，和全局搜索只看
    // 有附件同一条线）：要点跟着截图或文件一起留的时只看带了
    // 附件的那几条；临时口径，不持久化，和时间范围同一条线。
    @State private var attachmentsOnly = false
    // 按模型筛（ChatGPT / Claude 按模型回看的思路）：分支中途
    // 换过模型，收藏里好几个模型的结论混在一起，只想回看某个
    // 模型给的方案时收窄到它；临时口径，不持久化，和只看有
    // 附件同一条线。菜单只列收藏里出现过的模型。
    @State private var filterModel: String?
    // 只看已中止（ChatGPT / Linear 按状态回看的思路，和对话内
    // 搜索、全局搜索只看已中止同一条线）：当时标了星想回头
    // 接着问的半截结论只看这几条；临时口径，不持久化，和按
    // 模型筛同一条线。
    @State private var cancelledOnly = false
    // 键盘导航选中的行（Slack Saved Items / Raycast 列表键盘流的思
    // 路）：收藏攒多了上下键移动、回车跳到那条消息，不用鼠标一条
    // 一条点；和待处理总览、全局搜索同一条线。
    @State private var selectedIndex = 0
    // 复制当前筛选后的“已复制”提示：和复制口令同一口径，
    // 点一下就变，免得不知道复制上没有。
    @State private var copiedStarred = false

    private var groups: [StarredOverview.Group] {
        StarredOverview.groups(projects: store.data.projects, query: query, sender: sender,
                               projectID: filterProjectID, sort: sort, roleID: filterRoleID,
                               range: timeRange, attachmentsOnly: attachmentsOnly,
                               model: filterModel, cancelledOnly: cancelledOnly)
    }

    /// 有收藏的项目：项目菜单只列这些，选了没收藏的项目只会看到
    /// 空态；每个项目几条收藏在菜单行里现算。
    private var starredProjects: [RelayProject] {
        store.data.projects.filter { StarredOverview.totalStarred(in: [$0]) > 0 }
    }

    /// 项目菜单当前选的项目名：没选时写“全部项目”。
    private var filterProjectName: String {
        guard let filterProjectID,
              let project = store.data.projects.first(where: { $0.id == filterProjectID })
        else { return "全部项目" }
        return project.name
    }

    /// 有收藏的分支：分支菜单只列这些，每行写清项目、分支和几条，
    /// 同名分支靠项目名分清；已归档分支的收藏也列，和一览同一口径。
    private var starredRoles: [StarredRoleOption] {
        store.data.projects.flatMap { project in
            project.roles.compactMap { role -> StarredRoleOption? in
                let count = role.messages.count(where: \.starred)
                guard count > 0 else { return nil }
                return StarredRoleOption(id: role.id, projectID: project.id,
                                         label: "\(project.name) · \(role.name) · \(count) 条",
                                         roleName: role.name)
            }
        }
    }

    /// 收藏里出现过的回答模型：模型菜单只列这些，每行写清几条，
    /// 按出现顺序排；没记模型的老回复和用户消息不进菜单。
    private var starredModels: [(name: String, count: Int)] {
        var order: [String] = []
        var counts: [String: Int] = [:]
        for project in store.data.projects {
            for role in project.roles {
                for message in role.messages where message.starred {
                    guard let model = message.model?.trimmed, !model.isEmpty else { continue }
                    if counts[model] == nil { order.append(model) }
                    counts[model, default: 0] += 1
                }
            }
        }
        return order.map { (name: $0, count: counts[$0] ?? 0) }
    }

    /// 分支菜单当前选的分支名：没选时写“全部分支”。
    private var filterRoleName: String {
        guard let filterRoleID,
              let option = starredRoles.first(where: { $0.id == filterRoleID })
        else { return "全部分支" }
        return option.roleName
    }

    /// 键盘导航用的扁平收藏列：按屏幕上的顺序排，上下键走的顺序和
    /// 眼睛看到的一致。
    private var navigationItems: [StarredOverview.Entry] {
        StarredOverview.flattened(groups: groups)
    }

    /// 选中下标越界时夹回最后一行：筛着筛着收藏变少了，旧下标别指到空行。
    private var safeSelectedIndex: Int {
        navigationItems.isEmpty ? 0 : min(selectedIndex, navigationItems.count - 1)
    }

    /// 当前选中的行是否就是这条收藏：选中行加淡色底，鼠标没过去也
    /// 知道回车会跳到哪一条。
    private func isSelected(_ entry: StarredOverview.Entry) -> Bool {
        navigationItems.isEmpty ? false : navigationItems[safeSelectedIndex].message.id == entry.message.id
    }

    private var total: Int { StarredOverview.totalStarred(in: store.data.projects) }
    private var shown: Int { groups.reduce(0) { $0 + $1.count } }

    /// 是否有筛选动过默认：动过才给“清除筛选”入口，和待处理
    /// 总览同一口径；关键字有自己的清空按钮，不算在这里。
    private var filtering: Bool {
        StarredOverview.hasActiveFilter(sender: sender, projectID: filterProjectID,
                                        sort: sort, roleID: filterRoleID,
                                        range: timeRange, attachmentsOnly: attachmentsOnly,
                                        model: filterModel, cancelledOnly: cancelledOnly)
    }

    /// 一键清除筛选：八处筛选全回默认，关键字不动。
    private func clearFilters() {
        sender = .all
        filterProjectID = nil
        filterRoleID = nil
        sort = .newestFirst
        timeRange = .all
        attachmentsOnly = false
        filterModel = nil
        cancelledOnly = false
    }

    var body: some View {
        DialogFrame(title: "收藏一览", symbol: "star", width: 560) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    Text(query.trimmed.isEmpty && sender == .all && filterProjectID == nil && filterRoleID == nil && timeRange == .all && !attachmentsOnly && filterModel == nil && !cancelledOnly
                         ? "全部项目共 \(total) 条收藏，点一下跳到那条消息。"
                         : "筛出 \(shown) 条收藏，点一下跳到那条消息。")
                        .font(.system(size: 12))
                        .foregroundStyle(RelayPalette.muted)
                    Spacer()
                    // 一键清除筛选（Linear 清除筛选的思路，和待处理
                    // 总览同一条线）：筛选叠了八处，回看完一轮想回
                    // 到全看时点一下全回默认；关键字不动，它有自己
                    // 的清空按钮。
                    if filtering {
                        Button("清除筛选") { clearFilters() }
                            .buttonStyle(.plain)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(RelayPalette.accent)
                            .help("清除全部筛选和排序，关键字不动")
                            .accessibilityLabel("清除筛选")
                    }
                    // 排序菜单：最新在上先看最近留的，最旧在上按时间
                    // 顺序从头回看；段内顺序、键盘导航和导出跟着走。
                    Menu {
                        ForEach(StarredOverview.Sort.allCases, id: \.self) { option in
                            Button {
                                sort = option
                            } label: {
                                if sort == option {
                                    Label(option.title, systemImage: "checkmark")
                                } else {
                                    Text(option.title)
                                }
                            }
                        }
                    } label: {
                        HStack(spacing: 3) {
                            Text(sort.title)
                            Image(systemName: "chevron.up.chevron.down")
                                .font(.system(size: 9, weight: .medium))
                        }
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(sort == .newestFirst ? RelayPalette.muted : RelayPalette.accent)
                    }
                    .menuStyle(.borderlessButton)
                    .fixedSize()
                    .help("收藏的排序")
                    .accessibilityLabel("收藏排序，当前\(sort.title)")
                    // 项目菜单：只看一个项目的收藏，和关键字、发送者叠加
                    // 筛，导出导的也是筛出来的这几条；菜单里只列有收藏
                    // 的项目，每行写清几条。
                    Menu {
                        Button {
                            filterProjectID = nil
                        } label: {
                            if filterProjectID == nil {
                                Label("全部项目", systemImage: "checkmark")
                            } else {
                                Text("全部项目")
                            }
                        }
                        ForEach(starredProjects) { project in
                            Button {
                                filterProjectID = project.id
                            } label: {
                                if filterProjectID == project.id {
                                    Label("\(project.name) · \(StarredOverview.totalStarred(in: [project])) 条",
                                          systemImage: "checkmark")
                                } else {
                                    Text("\(project.name) · \(StarredOverview.totalStarred(in: [project])) 条")
                                }
                            }
                        }
                    } label: {
                        HStack(spacing: 3) {
                            Text(filterProjectName)
                            Image(systemName: "chevron.up.chevron.down")
                                .font(.system(size: 9, weight: .medium))
                        }
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(filterProjectID == nil ? RelayPalette.muted : RelayPalette.accent)
                    }
                    .menuStyle(.borderlessButton)
                    .fixedSize()
                    .help("只看一个项目的收藏")
                    .accessibilityLabel("收藏项目，当前\(filterProjectName)")
                    // 发送者菜单：只看我的消息或 AI 回复，和关键字叠加筛，
                    // 导出导的也是筛出来的这几条。
                    Menu {
                        ForEach(StarredOverview.Sender.allCases, id: \.self) { option in
                            Button {
                                sender = option
                            } label: {
                                if sender == option {
                                    Label(option.title, systemImage: "checkmark")
                                } else {
                                    Text(option.title)
                                }
                            }
                        }
                    } label: {
                        HStack(spacing: 3) {
                            Text(sender == .all ? "全部发送者" : sender.title)
                            Image(systemName: "chevron.up.chevron.down")
                                .font(.system(size: 9, weight: .medium))
                        }
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(sender == .all ? RelayPalette.muted : RelayPalette.accent)
                    }
                    .menuStyle(.borderlessButton)
                    .fixedSize()
                    .help("只看我的消息或 AI 回复的收藏")
                    .accessibilityLabel("收藏发送者，当前\(sender == .all ? "全部发送者" : sender.title)")
                }
                if total > 0 {
                    HStack(spacing: 6) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(RelayPalette.muted)
                            .accessibilityHidden(true)
                        TextField("按正文、分支或项目搜…", text: $query)
                            .textFieldStyle(.plain)
                            .font(.system(size: 12))
                        if !query.isEmpty {
                            Button { query = "" } label: {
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
                    // 分支菜单：只看一支的收藏，和项目、关键字、发送者
                    // 叠加筛，导出导的也是筛出来的这几条；菜单里只列
                    // 有收藏的分支。选分支时项目筛选跟着切过去。
                    Menu {
                        Button {
                            filterRoleID = nil
                        } label: {
                            if filterRoleID == nil {
                                Label("全部分支", systemImage: "checkmark")
                            } else {
                                Text("全部分支")
                            }
                        }
                        ForEach(starredRoles) { option in
                            Button {
                                filterRoleID = option.id
                                filterProjectID = option.projectID
                            } label: {
                                if filterRoleID == option.id {
                                    Label(option.label, systemImage: "checkmark")
                                } else {
                                    Text(option.label)
                                }
                            }
                        }
                    } label: {
                        HStack(spacing: 3) {
                            Text(filterRoleName)
                            Image(systemName: "chevron.up.chevron.down")
                                .font(.system(size: 9, weight: .medium))
                        }
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(filterRoleID == nil ? RelayPalette.muted : RelayPalette.accent)
                    }
                    .menuStyle(.borderlessButton)
                    .fixedSize()
                    .help("只看一个分支的收藏")
                    .accessibilityLabel("收藏分支，当前\(filterRoleName)")
                    // 时间菜单：只看最近留的收藏，和项目、分支、关键
                    // 字、发送者叠加筛，导出导的也是筛出来的这几条；
                    // 口径和全局搜索的时间范围一致。
                    Menu {
                        ForEach(GlobalSearch.TimeRange.allCases) { option in
                            Button {
                                timeRange = option
                            } label: {
                                if timeRange == option {
                                    Label(option.title, systemImage: "checkmark")
                                } else {
                                    Text(option.title)
                                }
                            }
                        }
                    } label: {
                        HStack(spacing: 3) {
                            Text(timeRange.title)
                            Image(systemName: "chevron.up.chevron.down")
                                .font(.system(size: 9, weight: .medium))
                        }
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(timeRange == .all ? RelayPalette.muted : RelayPalette.accent)
                    }
                    .menuStyle(.borderlessButton)
                    .fixedSize()
                    .help("只看某个时间范围内的收藏")
                    .accessibilityLabel("收藏时间范围，当前\(timeRange.title)")
                    // 只看有附件药丸：要点跟着截图或文件一起留的时
                    // 只看带了附件的那几条，和项目、分支、时间、
                    // 关键字、发送者叠加筛，导出跟着走；开关状态
                    // 写在药丸上，忘了开过也看得出来。
                    Button { attachmentsOnly.toggle() } label: {
                        Text("只看有附件")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(attachmentsOnly ? RelayPalette.paper : RelayPalette.muted)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(attachmentsOnly ? RelayPalette.ink : Color.clear, in: Capsule())
                            .overlay { Capsule().strokeBorder(RelayPalette.line).allowsHitTesting(false) }
                    }
                    .buttonStyle(.plain)
                    .fixedSize()
                    .help("只看带了附件的收藏")
                    .accessibilityLabel("只看有附件的收藏")
                    // 只看已中止药丸：当时标了星想回头接着问的
                    // 半截结论只看这几条，和项目、分支、时间、
                    // 关键字、发送者、只看有附件、模型叠加筛，
                    // 导出跟着走；开关状态写在药丸上。
                    Button { cancelledOnly.toggle() } label: {
                        HStack(spacing: 3) {
                            Image(systemName: "stop.circle")
                                .font(.system(size: 9, weight: .semibold))
                            Text("只看已中止")
                        }
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(cancelledOnly ? RelayPalette.paper : RelayPalette.muted)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(cancelledOnly ? RelayPalette.ink : Color.clear, in: Capsule())
                        .overlay { Capsule().strokeBorder(RelayPalette.line).allowsHitTesting(false) }
                    }
                    .buttonStyle(.plain)
                    .fixedSize()
                    .help("只看已中止的收藏")
                    .accessibilityLabel("只看已中止的收藏")
                    // 模型菜单：只看某个模型答的收藏，和项目、分支、
                    // 时间、关键字、发送者叠加筛，导出导的也是筛
                    // 出来的这几条；菜单里只列收藏里出现过的模型，
                    // 没有带模型的收藏时不显示。
                    if !starredModels.isEmpty {
                        Menu {
                            Button {
                                filterModel = nil
                            } label: {
                                if filterModel == nil {
                                    Label("全部模型", systemImage: "checkmark")
                                } else {
                                    Text("全部模型")
                                }
                            }
                            ForEach(starredModels, id: \.name) { option in
                                Button {
                                    filterModel = option.name
                                } label: {
                                    if filterModel == option.name {
                                        Label("\(option.name) · \(option.count) 条",
                                              systemImage: "checkmark")
                                    } else {
                                        Text("\(option.name) · \(option.count) 条")
                                    }
                                }
                            }
                        } label: {
                            HStack(spacing: 3) {
                                Text(filterModel ?? "全部模型")
                                    .lineLimit(1)
                                Image(systemName: "chevron.up.chevron.down")
                                    .font(.system(size: 9, weight: .medium))
                            }
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(filterModel == nil ? RelayPalette.muted : RelayPalette.accent)
                        }
                        .menuStyle(.borderlessButton)
                        .fixedSize()
                        .help("只看某个模型答的收藏")
                        .accessibilityLabel("收藏模型，当前\(filterModel ?? "全部模型")")
                    }
                }
                if groups.isEmpty {
                    VStack(spacing: 7) {
                        Image(systemName: "star")
                            .font(.system(size: 22, weight: .light))
                            .accessibilityHidden(true)
                        Text(total == 0 ? "暂无收藏消息"
                             : !query.trimmed.isEmpty ? "没有匹配「\(query.trimmed)」的收藏"
                             : sender != .all ? "没有\(sender.title)的收藏"
                             : filterModel != nil ? "没有\(filterModel ?? "")答的收藏"
                             : attachmentsOnly ? "没有带附件的收藏"
                             : cancelledOnly ? "没有已中止的收藏"
                             : timeRange != .all ? "这个时间范围内暂无符合筛选的收藏"
                             : filterRoleID != nil ? "这个分支暂无符合筛选的收藏"
                             : "这个项目暂无符合筛选的收藏")
                            .font(.system(size: 12, weight: .medium))
                        Text(total == 0
                             ? "在对话里点消息旁的星标，留下的要点会出现在这里。"
                             : "换个词试试，或清空搜索看全部收藏。")
                            .font(.system(size: 11))
                    }
                    .foregroundStyle(RelayPalette.muted)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 36)
                } else {
                    ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 16) {
                            ForEach(groups) { group in
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack(spacing: 6) {
                                        Text(group.project.name)
                                            .font(.system(size: 12, weight: .semibold))
                                            .foregroundStyle(RelayPalette.muted)
                                        Text("\(group.count) 条")
                                            .font(.system(size: 11, weight: .medium))
                                            .foregroundStyle(RelayPalette.muted)
                                    }
                                    .padding(.horizontal, 4)
                                    // 分组标题右键复制项目名（Linear 分组标题的思路，
                                    // 和待处理总览同一条线）：这条收藏是哪个项目的，
                                    // 汇报时右键直接抄名字不用跳过去。
                                    .contextMenu {
                                        Button("复制项目名") { _ = copyMessageText(group.project.name) }
                                    }
                                    ForEach(group.sections) { section in
                                        Text(section.archived
                                             ? "\(section.roleName)（已归档） · \(section.entries.count) 条"
                                             : "\(section.roleName) · \(section.entries.count) 条")
                                            .font(.system(size: 11, weight: .semibold))
                                            .foregroundStyle(RelayPalette.muted)
                                            .padding(.horizontal, 4)
                                            .padding(.top, 2)
                                            // 分段标题右键复制分支名（同上）：已归档
                                            // 只抄分支名本身，不带“（已归档）”后缀。
                                            .contextMenu {
                                                Button("复制分支名") { _ = copyMessageText(section.roleName) }
                                            }
                                        ForEach(section.entries) { entry in
                                            Button {
                                                store.jumpToMessage(entry.message.id,
                                                                    in: entry.roleID,
                                                                    to: entry.projectID)
                                                dismiss()
                                            } label: {
                                                VStack(alignment: .leading, spacing: 3) {
                                                    HStack(spacing: 6) {
                                                        Image(systemName: "star.fill")
                                                            .font(.system(size: 9, weight: .semibold))
                                                            .foregroundStyle(RelayPalette.accent)
                                                            .accessibilityHidden(true)
                                                        Text(entry.message.isUser ? "我的消息" : "AI 回复")
                                                            .font(.system(size: 11, weight: .semibold))
                                                            .foregroundStyle(RelayPalette.accent)
                                                        // 回答模型：和全局搜索消息行同一条线，
                                                        // 跳过去之前先看这句是谁答的。
                                                        if let model = ConversationExport.modelLabel(for: entry.message) {
                                                            Text(model)
                                                                .font(.system(size: 11))
                                                                .foregroundStyle(RelayPalette.muted)
                                                                .lineLimit(1)
                                                        }
                                                        Spacer(minLength: 4)
                                                        Text(RelayTime.agoString(from: entry.message.created))
                                                            .font(.system(size: 11))
                                                            .foregroundStyle(RelayPalette.muted)
                                                    }
                                                    Text(GlobalSearch.snippet(for: entry.message))
                                                        .font(.system(size: 12))
                                                        .foregroundStyle(RelayPalette.ink)
                                                        .lineLimit(2)
                                                        .frame(maxWidth: .infinity, alignment: .leading)
                                                }
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 9)
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                                // 键盘选中行加淡色底：上下键移动时知道
                                                // 回车会跳到哪一条，和待处理总览同一条线。
                                                .background(isSelected(entry) ? RelayPalette.accentWash : RelayPalette.paper.opacity(0.75),
                                                            in: RoundedRectangle(cornerRadius: 10))
                                            }
                                            .buttonStyle(.plain)
                                            .id(entry.message.id)
                                            .accessibilityLabel("跳到\(entry.roleName)的收藏消息")
                                            // 右键直接处理（Slack Saved Items 的思路）：
                                            // 过期的收藏在一览里取消，不用跳过去再
                                            // 找星标；正文也能直接复制带走。
                                            .contextMenu {
                                                Button("取消收藏") {
                                                    store.toggleStarred(messageID: entry.message.id,
                                                                        for: entry.roleID,
                                                                        in: entry.projectID)
                                                }
                                                // 复制发送时刻（Slack 复制消息时间的
                                                // 思路，和对话里消息右键同一条线）：
                                                // 收藏的这句是什么时候说的，右键
                                                // 直接抄完整时刻进汇报。
                                                Button("复制发送时刻") {
                                                    _ = copyMessageText(RelayTime.fullString(from: entry.message.created))
                                                }
                                                // 复制模型名（VS Code 复制模型标识的思路，和对话里
                                                // AI 回复右键同一条线）：收藏的这句是谁答的，
                                                // 右键直接抄进汇报，没记模型的不给这一项。
                                                if let model = ConversationExport.modelLabel(for: entry.message) {
                                                    Button("复制模型名") { _ = copyMessageText(model) }
                                                }
                                                // 复制分支名（Finder / VS Code 复制名称的
                                                // 思路，和全局搜索消息行同一条线）：
                                                // 收藏的这句是哪个分支说的，右键
                                                // 直接抄进汇报。
                                                Button("复制分支名") {
                                                    _ = copyMessageText(entry.roleName)
                                                }
                                                Button("复制消息") {
                                                    // 复制显示口径的正文（和全局搜索消息行同一条
                                                    // 线）：用户消息剥掉角色前缀、AI 回复剥掉
                                                    // 交接块，不把内部包装一起贴出去。
                                                    NSPasteboard.general.clearContents()
                                                    NSPasteboard.general.setString(copyText(for: entry),
                                                                                   forType: .string)
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .frame(maxHeight: 380)
                    // 键盘移动选中行时滚到那一行：收藏多、滚出去了才选中，
                    // 不跟过去就不知道回车会跳到哪一条。
                    .onChange(of: selectedIndex) { _, _ in
                        guard !navigationItems.isEmpty else { return }
                        withAnimation { proxy.scrollTo(navigationItems[safeSelectedIndex].message.id) }
                    }
                    HStack(spacing: 12) {
                        Text("↑↓ 移动 · 回车 打开 · Esc 关闭")
                            .font(.system(size: 11))
                            .foregroundStyle(RelayPalette.muted)
                        Spacer()
                    }
                    }
                }
            }
            .padding(24)
            // 筛选一变选中下标回到第一行，旧下标别指到不存在的行。
            .onChange(of: query) { _, _ in selectedIndex = 0 }
            .onChange(of: sender) { _, _ in selectedIndex = 0 }
            .onChange(of: filterProjectID) { _, _ in selectedIndex = 0 }
            .onChange(of: filterRoleID) { _, _ in selectedIndex = 0 }
            .onChange(of: sort) { _, _ in selectedIndex = 0 }
            .onChange(of: timeRange) { _, _ in selectedIndex = 0 }
            .onChange(of: attachmentsOnly) { _, _ in selectedIndex = 0 }
            .onChange(of: filterModel) { _, _ in selectedIndex = 0 }
            .onChange(of: cancelledOnly) { _, _ in selectedIndex = 0 }
            // 键盘导航（待处理总览同款）：搜索框获焦时上下键在收藏之间
            // 移动，回车跳到当前行；没收藏时不拦截，免得挡住别的按键。
            .onKeyPress(phases: .down) { press in
                guard !navigationItems.isEmpty else { return .ignored }
                switch press.key {
                case .downArrow:
                    selectedIndex = ConversationSearch.nextIndex(current: safeSelectedIndex, count: navigationItems.count)
                    return .handled
                case .upArrow:
                    selectedIndex = ConversationSearch.previousIndex(current: safeSelectedIndex, count: navigationItems.count)
                    return .handled
                case .return:
                    let entry = navigationItems[safeSelectedIndex]
                    store.jumpToMessage(entry.message.id, in: entry.roleID, to: entry.projectID)
                    dismiss()
                    return .handled
                default:
                    return .ignored
                }
            }
        } actions: {
            // 复制收藏（和导出同一份 Markdown）：贴进复盘只要剪贴板
            // 就够，不用先走保存面板存成文件再打开抄；复制的就是
            // 现在筛出来的这几条，没有收藏时不给入口。
            Button(copiedStarred ? "已复制" : "复制为 Markdown") {
                NSPasteboard.general.clearContents()
                copiedStarred = NSPasteboard.general.setString(
                    StarredOverview.markdown(groups: groups, projects: store.data.projects),
                    forType: .string)
            }
            .relayAction()
            .disabled(groups.isEmpty)
            .help("把现在列出来的收藏复制成 Markdown")
            // 导出收藏（Slack Saved Items 导出 / Notion 把要点带走的思路）：
            // 星标攒的是要点，整份贴进复盘或文档时不用一条一条跳过去抄；
            // 导的就是现在筛出来的这几条，没有收藏时不给入口。
            Button("导出为 Markdown…") { exportStarred() }
                .relayAction()
                .disabled(groups.isEmpty)
                .help("把现在列出来的收藏导出成 Markdown 文件")
            Button("关闭", role: .cancel) { dismiss() }
                .relayAction(prominent: true)
                .keyboardShortcut(.cancelAction)
        }
    }

    /// 收藏行复制出去的正文：按消息所在的项目和分支走对话导出同一
    /// 口径（剥角色前缀和交接块）；项目或分支找不到了退回可搜索
    /// 文本，不编造。
    private func copyText(for entry: StarredOverview.Entry) -> String {
        if let project = store.data.projects.first(where: { $0.id == entry.projectID }),
           let role = project.role(entry.roleID) {
            return ConversationExport.displayText(for: entry.message, from: role, in: project)
        }
        return GlobalSearch.searchableText(entry.message)
    }

    private func exportStarred() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = ConversationExport.filename(
            base: "收藏一览", fileExtension: "md")
        panel.allowedContentTypes = [UTType(filenameExtension: "md") ?? .plainText]
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try StarredOverview.markdown(groups: groups, projects: store.data.projects)
                .write(to: url, atomically: true, encoding: .utf8)
        } catch {
            store.errorMessage = "导出失败：\(error.localizedDescription)"
        }
    }
}
