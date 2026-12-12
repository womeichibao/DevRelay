import AppKit
import SwiftUI
import UniformTypeIdentifiers
import UserNotifications

@main
struct DevRelayApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @State private var store = RelayStore()
    // 外观偏好（ChatGPT / Linear / VS Code 的外观设置思路）：默认跟随系统，
    // 浅色/深色存在 UserDefaults，重启后还在。
    @State private var appearance = AppearancePreference.load()
    // 轮次完成时发系统通知（Slack / Mail 的后台通知思路）：默认开着，
    // 偏好存在 UserDefaults，重启后还在。
    @State private var turnNotificationsEnabled = TurnNotificationPreference.load()
    @State private var turnNotificationsFailureOnly = TurnNotificationPreference.loadFailureOnly()

    var body: some Scene {
        Window("DevRelay", id: "workspace") {
            WorkspaceView(store: store)
                .frame(minWidth: 940, minHeight: 600)
                .tint(RelayPalette.ink)
                .background(RelayPalette.paper)
                .preferredColorScheme(appearance.colorScheme)
        }
        .defaultSize(width: 1220, height: 780)
        .commands {
            CommandMenu("文件") {
                Button("新建项目…") { store.showNewProject = true }
                    .keyboardShortcut("n", modifiers: [.command, .shift])
                Divider()
                // 在 Finder 中打开当前项目目录（VS Code 在 Finder
                // 中打开的键盘思路）：项目目录是每天都要打开的
                // 地方，⌘⌥⇧O 直接打开，不用先开项目菜单再点；
                // 没选项目时禁用。
                Button("在 Finder 中打开当前项目目录") {
                    if let url = store.currentProjectDirectoryURL {
                        NSWorkspace.shared.open(url)
                    }
                }
                .keyboardShortcut("o", modifiers: [.command, .option, .shift])
                .disabled(store.currentProjectDirectoryURL == nil)
                // 在终端中打开当前项目目录（VS Code 在终端中
                // 打开的键盘思路）：项目目录是每天都要进去跑
                // 命令的地方，⌘⌥T 直接在终端开一个窗口，
                // 不用先开项目菜单再点；没选项目时禁用。
                // ⌘⌥⇧O 是在 Finder 中打开，⌘⌥T 是终端。
                Button("在终端中打开当前项目目录") {
                    if let url = store.currentProjectDirectoryURL {
                        _ = NSWorkspace.shared.open(
                            [url],
                            withAppBundleIdentifier: "com.apple.Terminal",
                            options: [], additionalEventParamDescriptor: nil,
                            launchIdentifiers: nil)
                    }
                }
                .keyboardShortcut("t", modifiers: [.command, .option])
                .disabled(!store.canOpenProjectInTerminal)
                // 当前项目上移 / 下移（Linear / Slack 工作区排序
                // 的键盘入口）：顺序决定菜单列法和 ⌘⌥←/→ 循环
                // 走法，⌘⌥⇧↑ / ⌘⌥⇧↓ 直接挪当前项目，不用开
                // 项目菜单点上移 / 下移；已经在最前 / 最后时
                // 对应菜单项禁用。
                Button("当前项目上移") { store.moveCurrentProject(offset: -1) }
                    .keyboardShortcut(.upArrow, modifiers: [.command, .option, .shift])
                    .disabled(!store.canMoveCurrentProject(offset: -1))
                Button("当前项目下移") { store.moveCurrentProject(offset: 1) }
                    .keyboardShortcut(.downArrow, modifiers: [.command, .option, .shift])
                    .disabled(!store.canMoveCurrentProject(offset: 1))
                // 打开当前项目设置（VS Code 打开工作区设置的
                // 键盘思路）：改项目名、工作目录、备注时
                // ⌘⌥⇧, 直接弹表单，不用开项目菜单找；没选
                // 项目时禁用。⌘, 是模型设置、⌘⌥, 是当前分支
                // 设置，再多按一个 ⇧ 是当前项目的。
                Button("当前项目设置…") { store.requestProjectSettings() }
                    .keyboardShortcut(",", modifiers: [.command, .option, .shift])
                    .disabled(store.project == nil)
                // 导出整个项目为 Markdown（Notion 导出整个
                // 工作区的键盘入口）：全部支的对话存一个文件
                // 归档时 ⌘⌥⇧X 直接弹保存面板，不用开项目
                // 菜单找；没选项目时禁用。⌘⇧X 是导出当前
                // 对话，多按一个 ⌥ 是整个项目。
                Button("导出整个项目为 Markdown…") { store.requestExportProject() }
                    .keyboardShortcut("x", modifiers: [.command, .option, .shift])
                    .disabled(store.project == nil)
                // 复制当前项目工作目录路径（VS Code 复制路径
                // 的键盘思路）：路径贴进终端 cd、贴进任务卡
                // 时 ⌘⌥⇧P 直接进剪贴板，不用开项目菜单点；
                // 没选项目时禁用。菜单点完即关、没有已复制
                // 反馈，和复制项目名同一口径。
                Button("复制当前项目工作目录路径") {
                    if let path = store.currentProjectDirectoryPath {
                        _ = copyMessageText(path)
                    }
                }
                .keyboardShortcut("p", modifiers: [.command, .option, .shift])
                .disabled(store.currentProjectDirectoryPath == nil)
                // 复制当前项目名（Finder / VS Code 复制名称的
                // 键盘思路）：写周报、建同名目录时 ⌘⌥N 直接
                // 进剪贴板，不用开项目菜单点；没选项目时
                // 禁用。菜单点完即关、没有已复制反馈，和
                // 复制工作目录路径同一口径。
                Button("复制当前项目名") {
                    if let name = store.currentProjectName {
                        _ = copyMessageText(name)
                    }
                }
                .keyboardShortcut("n", modifiers: [.command, .option])
                .disabled(store.currentProjectName == nil)
                // 复制当前项目 Git 分支名（VS Code 状态栏点
                // 分支名的键盘思路）：写提交信息、提 PR 时
                // ⌘⌥G 直接进剪贴板，不用开项目菜单点；
                // 不是 Git 仓库时禁用。⌘G 是下一个匹配，
                // 多按一个 ⌥ 是分支名。
                Button("复制当前项目 Git 分支名") {
                    if let branch = store.currentProjectGitBranch {
                        _ = copyMessageText(branch)
                    }
                }
                .keyboardShortcut("g", modifiers: [.command, .option])
                .disabled(store.currentProjectGitBranch == nil)
                // 复制整个项目为 Markdown（Notion 复制整个
                // 工作区的键盘入口）：整份贴进周报或复盘
                // 时 ⌘⌥W 直接进剪贴板，不用开项目菜单点；
                // 没选项目时禁用。⌘⌥⇧W 是复制当前对话
                // 全文，少按一个 ⇧ 是整个项目。
                Button("复制整个项目为 Markdown") {
                    if let text = store.currentProjectMarkdown() {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("w", modifiers: [.command, .option])
                .disabled(store.project == nil)
                // 复制当前项目备注（Notion 复制页面说明的键盘
                // 思路）：备注里写着这个项目是干嘛的，贴进
                // 汇报时 ⌘⌥P 直接进剪贴板，不用开项目菜单
                // 点；没写备注时禁用。⌘⌥⇧P 是复制工作目录
                // 路径，少按一个 ⇧ 是备注。
                Button("复制当前项目备注") {
                    if let note = store.currentProjectNote {
                        _ = copyMessageText(note)
                    }
                }
                .keyboardShortcut("p", modifiers: [.command, .option])
                .disabled(store.currentProjectNote == nil)
                // 复制当前项目概览（Linear / GitHub 统计行
                // 的键盘思路）：汇报里写这个项目几个分支、
                // 多少条消息、几张卡待确认时 ⌘⇧Z 直接进
                // 剪贴板，不用先进项目设置点；没选项目时
                // 禁用。⌘⌥' 是当前分支对话概览，⌘⇧Z 是
                // 整个项目。
                Button("复制当前项目概览") {
                    if let text = store.currentProjectOverviewText {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("z", modifiers: [.command, .shift])
                .disabled(store.currentProjectOverviewText == nil)
                // 复制全部项目概览（Linear / GitHub 统计
                // 行的键盘思路）：周报里一口气写几个项目
                // 各几个分支、几张卡待确认时 ⌘⌥⇧3 直接
                // 进剪贴板，一行一个项目，不用逐个切项
                // 目抄；菜单里写清几个项目，一个都没有时
                // 禁用。⌘⇧Z 是当前项目，这个键是全部。
                Button(store.projectTotalCount > 0
                       ? "复制全部项目概览（\(store.projectTotalCount) 个项目）"
                       : "复制全部项目概览") {
                    if let text = store.allProjectsOverviewText {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("3", modifiers: [.command, .option, .shift])
                .disabled(store.allProjectsOverviewText == nil)
                // 导出全部项目概览为 Markdown 文件（Linear
                // / GitHub 统计行导出归档的键盘思路）：几
                // 个项目各几个分支、几张卡待确认整份存档
                // 或发给别人时 ⌃⌘O 直接弹保存面板导走，一
                // 行一个项目，不用先复制再粘到文档里；菜
                // 单里写清几个项目，一个都没有时禁用。
                // ⌘⌥⇧3 是复制概览，这个键是导出成文件；
                // O 记概览（Overview）。
                Button(store.projectTotalCount > 0
                       ? "导出全部项目概览为 Markdown 文件（\(store.projectTotalCount) 个项目）…"
                       : "导出全部项目概览为 Markdown 文件…") { exportAllProjectsOverview() }
                .keyboardShortcut("o", modifiers: [.command, .control])
                .disabled(store.allProjectsOverviewText == nil)
                // 导出当前项目概览为 Markdown 文件
                // （Linear 项目概览导出归档的键盘思
                // 路）：只导手头这个项目的规模整份存档或
                // 发给别人时 ⌃⌘⇧O 直接弹保存面板导走，
                // 不用先 ⌘⇧Z 复制再粘到文档里；没有当前
                // 项目时禁用。⌃⌘O 是导出全部项目概览，
                // 多按一个 ⇧ 是只导当前项目。
                Button("导出当前项目概览为 Markdown 文件…") { exportCurrentProjectOverview() }
                .keyboardShortcut("o", modifiers: [.command, .control, .shift])
                .disabled(store.currentProjectOverviewText == nil)
                // 复制本项目待确认清单（GitHub 清单贴汇报
                // 的键盘思路）：只想把这一个项目等着审的卡
                // 贴进周报时 ⌘⇧' 直接进剪贴板，不用先开
                // 待处理总览按项目筛完再复制；菜单里写清
                // 几张，没有待确认卡时禁用。⌘⌥' 是复制当
                // 前分支对话概览，多按一个 ⇧ 是待确认清单。
                Button(store.currentProjectPendingCount > 0
                       ? "复制本项目待确认清单（\(store.currentProjectPendingCount) 张）"
                       : "复制本项目待确认清单") {
                    if let text = store.currentProjectPendingMarkdown {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("'", modifiers: [.command, .shift])
                .disabled(store.currentProjectPendingMarkdown == nil)
                // 复制全部项目待确认清单（GitHub 清单贴汇
                // 报的键盘思路）：周报里写全部项目还积了几
                // 张卡时 ⌘⌥⇧' 直接进剪贴板，不用先开待处
                // 理总览再点复制；菜单里写清几张，没有待确
                // 认卡时禁用。⌘⇧' 是本项目清单，多按一个
                // ⌥ 是全部项目。
                Button(store.pendingCardTotal > 0
                       ? "复制全部项目待确认清单（\(store.pendingCardTotal) 张）"
                       : "复制全部项目待确认清单") {
                    if let text = store.allPendingMarkdown {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("'", modifiers: [.command, .option, .shift])
                .disabled(store.allPendingMarkdown == nil)
                // 导出全部项目待确认清单为 Markdown 文件
                // （GitHub 清单导出归档的键盘思路）：积压清
                // 单要存档或发给别人时 ⌘⌥⇧0 直接弹保存面
                // 板整份导走，不用先开待处理总览再点导出；
                // 菜单里写清几张，没有待确认卡时禁用。
                // ⌘⌥⇧' 是复制清单，⌘⌥⇧0 是导出成文件。
                Button(store.pendingCardTotal > 0
                       ? "导出全部项目待确认清单为 Markdown 文件（\(store.pendingCardTotal) 张）…"
                       : "导出全部项目待确认清单为 Markdown 文件…") { exportAllPending() }
                .keyboardShortcut("0", modifiers: [.command, .option, .shift])
                .disabled(store.allPendingMarkdown == nil)
                // 导出本项目待确认清单为 Markdown 文件
                // （GitHub 清单导出归档的键盘思路）：只想
                // 把手头项目积的卡存档或发给别人时
                // ⌘⌥⇧2 直接弹保存面板导走，不用先开待处
                // 理总览按项目筛再点导出；菜单里写清几
                // 张，本项目没有待确认卡时禁用。⌘⇧' 是复
                // 制本项目清单，这个键是导出成文件。
                Button(store.currentProjectPendingCount > 0
                       ? "导出本项目待确认清单为 Markdown 文件（\(store.currentProjectPendingCount) 张）…"
                       : "导出本项目待确认清单为 Markdown 文件…") { exportCurrentProjectPending() }
                .keyboardShortcut("2", modifiers: [.command, .option, .shift])
                .disabled(store.currentProjectPendingMarkdown == nil)
                // 复制当前分支待确认清单（GitHub 清单贴汇
                // 报的键盘思路）：只想把发给这一支、等着
                // 审的卡贴进周报时 ⌃⌘P 直接进剪贴板，不
                // 用先开待处理总览按接收分支筛完再复制；
                // 菜单里写清几张，没有待确认卡时禁用。
                // ⌘⇧' 是本项目清单，这个键是当前分支；P
                // 记待确认（Pending）。
                Button(store.currentRolePendingCount > 0
                       ? "复制当前分支待确认清单（\(store.currentRolePendingCount) 张）"
                       : "复制当前分支待确认清单") {
                    if let text = store.currentRolePendingMarkdown {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("p", modifiers: [.command, .control])
                .disabled(store.currentRolePendingMarkdown == nil)
                // 导出当前分支待确认清单为 Markdown 文件
                // （GitHub 清单导出归档的键盘思路）：发给
                // 这一支的积压清单要存档或发给别人时
                // ⌃⌘⇧P 直接弹保存面板导走，不用先开待处
                // 理总览按接收分支筛再点导出；菜单里写清
                // 几张，没有待确认卡时禁用。⌃⌘P 是复制
                // 清单，多按一个 ⇧ 是导出成文件。
                Button(store.currentRolePendingCount > 0
                       ? "导出当前分支待确认清单为 Markdown 文件（\(store.currentRolePendingCount) 张）…"
                       : "导出当前分支待确认清单为 Markdown 文件…") { exportCurrentRolePending() }
                .keyboardShortcut("p", modifiers: [.command, .control, .shift])
                .disabled(store.currentRolePendingMarkdown == nil)
                // 复制全部超期待确认清单（Linear 逾期清单
                // 贴汇报的键盘思路）：周报里写几张卡被漏
                // 了超过一天时 ⌃⌘M 直接进剪贴板，不用先
                // 开待处理总览只看超期再复制；菜单里写清
                // 几张，没有超期卡时禁用。⌘⌥⇧' 是全部待
                // 确认清单，这个键只抄超期的。
                Button(store.overdueCardTotal > 0
                       ? "复制全部超期待确认清单（\(store.overdueCardTotal) 张）"
                       : "复制全部超期待确认清单") {
                    if let text = store.allOverduePendingMarkdown {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("m", modifiers: [.command, .control])
                .disabled(store.allOverduePendingMarkdown == nil)
                // 导出全部超期待确认清单为 Markdown 文件
                // （Linear 逾期清单导出归档的键盘思路）：
                // 被漏的卡清单要存档或发给别人时 ⌃⌘⇧M
                // 直接弹保存面板整份导走，不用先开待处
                // 理总览只看超期再点导出；菜单里写清几
                // 张，没有超期卡时禁用。⌃⌘M 是复制清
                // 单，多按一个 ⇧ 是导出成文件。
                Button(store.overdueCardTotal > 0
                       ? "导出全部超期待确认清单为 Markdown 文件（\(store.overdueCardTotal) 张）…"
                       : "导出全部超期待确认清单为 Markdown 文件…") { exportAllOverduePending() }
                .keyboardShortcut("m", modifiers: [.command, .control, .shift])
                .disabled(store.allOverduePendingMarkdown == nil)
                // 复制当前项目超期待确认清单（Linear 逾期
                // 清单按项目收窄的键盘思路）：只想把手头
                // 项目被漏的卡贴进周报时 ⌃⌘N 直接进剪贴
                // 板，不用先开待处理总览按项目筛完再只看
                // 超期复制；菜单里写清几张，本项目没有超
                // 期卡时禁用。⌃⌘M 是全部项目清单，这个
                // 键是当前项目。
                Button(store.currentProjectOverdueCount > 0
                       ? "复制当前项目超期待确认清单（\(store.currentProjectOverdueCount) 张）"
                       : "复制当前项目超期待确认清单") {
                    if let text = store.currentProjectOverdueMarkdown {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("n", modifiers: [.command, .control])
                .disabled(store.currentProjectOverdueMarkdown == nil)
                // 导出当前项目超期待确认清单为 Markdown
                // 文件（Linear 逾期清单按项目导出归档的
                // 键盘思路）：手头项目被漏的卡清单要存档
                // 或发给别人时 ⌃⌘⇧N 直接弹保存面板导
                // 走，不用先开待处理总览按项目筛完再只看
                // 超期导出；菜单里写清几张，本项目没有超
                // 期卡时禁用。⌃⌘N 是复制清单，多按一个
                // ⇧ 是导出成文件。
                Button(store.currentProjectOverdueCount > 0
                       ? "导出当前项目超期待确认清单为 Markdown 文件（\(store.currentProjectOverdueCount) 张）…"
                       : "导出当前项目超期待确认清单为 Markdown 文件…") { exportCurrentProjectOverduePending() }
                .keyboardShortcut("n", modifiers: [.command, .control, .shift])
                .disabled(store.currentProjectOverdueMarkdown == nil)
                // 复制当前分支超期待确认清单（Linear 逾
                // 期清单按接收分支收窄的键盘思路）：只想
                // 把发给这一支、被漏超过一天的卡贴进周
                // 报时 ⌃⌘K 直接进剪贴板，不用先开待处
                // 理总览按接收分支筛完再只看超期复制；
                // 菜单里写清几张，这一支没有超期卡时禁
                // 用。⌃⌘N 是当前项目清单，这个键是当
                // 前分支。
                Button(store.currentRoleOverdueCount > 0
                       ? "复制当前分支超期待确认清单（\(store.currentRoleOverdueCount) 张）"
                       : "复制当前分支超期待确认清单") {
                    if let text = store.currentRoleOverdueMarkdown {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("k", modifiers: [.command, .control])
                .disabled(store.currentRoleOverdueMarkdown == nil)
                // 导出当前分支超期待确认清单为 Markdown
                // 文件（Linear 逾期清单按接收分支导出归
                // 档的键盘思路）：发给这一支被漏的卡清
                // 单要存档或发给别人时 ⌃⌘⇧K 直接弹保
                // 存面板导走，不用先开待处理总览按接收
                // 分支筛完再只看超期导出；菜单里写清几
                // 张，这一支没有超期卡时禁用。⌃⌘K 是
                // 复制清单，多按一个 ⇧ 是导出成文件。
                Button(store.currentRoleOverdueCount > 0
                       ? "导出当前分支超期待确认清单为 Markdown 文件（\(store.currentRoleOverdueCount) 张）…"
                       : "导出当前分支超期待确认清单为 Markdown 文件…") { exportCurrentRoleOverduePending() }
                .keyboardShortcut("k", modifiers: [.command, .control, .shift])
                .disabled(store.currentRoleOverdueMarkdown == nil)
                // 复制全部验收未完成清单（Linear /
                // GitHub 任务清单只看未完成项贴汇报的
                // 键盘思路）：周报里写几张卡验收还没勾
                // 完时 ⌃⌘V 直接进剪贴板，不用先开待处
                // 理总览只看验收未完成再复制；菜单里写
                // 清几张，没有验收未完成的卡时禁用。
                // ⌘⌥⇧' 是全部待确认清单，这个键只抄验
                // 收没勾完的。
                Button(store.uncheckedAcceptanceTotal > 0
                       ? "复制全部验收未完成清单（\(store.uncheckedAcceptanceTotal) 张）"
                       : "复制全部验收未完成清单") {
                    if let text = store.allUncheckedAcceptanceMarkdown {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("v", modifiers: [.command, .control])
                .disabled(store.allUncheckedAcceptanceMarkdown == nil)
                // 导出全部验收未完成清单为 Markdown 文件
                // （Linear / GitHub 任务清单未完成项导出
                // 归档的键盘思路）：验收没勾完的卡清单要
                // 存档或发给别人时 ⌃⌘⇧V 直接弹保存面
                // 板整份导走，不用先开待处理总览只看验
                // 收未完成再导出；菜单里写清几张，没有
                // 验收未完成的卡时禁用。⌃⌘V 是复制清
                // 单，多按一个 ⇧ 是导出成文件。
                Button(store.uncheckedAcceptanceTotal > 0
                       ? "导出全部验收未完成清单为 Markdown 文件（\(store.uncheckedAcceptanceTotal) 张）…"
                       : "导出全部验收未完成清单为 Markdown 文件…") { exportAllUncheckedAcceptance() }
                .keyboardShortcut("v", modifiers: [.command, .control, .shift])
                .disabled(store.allUncheckedAcceptanceMarkdown == nil)
                // 复制当前项目验收未完成清单（Linear /
                // GitHub 任务清单未完成项按项目收窄的
                // 键盘思路）：只想把手头项目验收还没勾
                // 完的卡贴进周报时 ⌃⌘G 直接进剪贴
                // 板，不用先开待处理总览按项目筛完再只
                // 看验收未完成复制；菜单里写清几张，本
                // 项目没有这样的卡时禁用。⌃⌘V 是全部
                // 项目清单，这个键是当前项目。
                Button(store.currentProjectUncheckedAcceptanceCount > 0
                       ? "复制当前项目验收未完成清单（\(store.currentProjectUncheckedAcceptanceCount) 张）"
                       : "复制当前项目验收未完成清单") {
                    if let text = store.currentProjectUncheckedAcceptanceMarkdown {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("g", modifiers: [.command, .control])
                .disabled(store.currentProjectUncheckedAcceptanceMarkdown == nil)
                // 导出当前项目验收未完成清单为 Markdown
                // 文件（Linear / GitHub 任务清单未完成项
                // 按项目导出归档的键盘思路）：手头项目
                // 验收没勾完的卡清单要存档或发给别人
                // 时 ⌃⌘⇧G 直接弹保存面板导走，不用先
                // 开待处理总览按项目筛完再只看验收未
                // 完成导出；菜单里写清几张，本项目没有
                // 这样的卡时禁用。⌃⌘G 是复制清单，多
                // 按一个 ⇧ 是导出成文件。
                Button(store.currentProjectUncheckedAcceptanceCount > 0
                       ? "导出当前项目验收未完成清单为 Markdown 文件（\(store.currentProjectUncheckedAcceptanceCount) 张）…"
                       : "导出当前项目验收未完成清单为 Markdown 文件…") { exportCurrentProjectUncheckedAcceptance() }
                .keyboardShortcut("g", modifiers: [.command, .control, .shift])
                .disabled(store.currentProjectUncheckedAcceptanceMarkdown == nil)
                // 复制当前分支验收未完成清单（Linear /
                // GitHub 任务清单未完成项按接收方收窄
                // 的键盘思路）：只想把派给这一支、验收
                // 还没勾完的卡贴进交接说明时 ⌃⌘X 直
                // 接进剪贴板，不用先开待处理总览按接收
                // 分支筛完再只看验收未完成复制；菜单里
                // 写清几张，这一支没有这样的卡时禁用。
                // ⌃⌘G 是当前项目清单，这个键是当前分
                // 支。
                Button(store.currentRoleUncheckedAcceptanceCount > 0
                       ? "复制当前分支验收未完成清单（\(store.currentRoleUncheckedAcceptanceCount) 张）"
                       : "复制当前分支验收未完成清单") {
                    if let text = store.currentRoleUncheckedAcceptanceMarkdown {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("x", modifiers: [.command, .control])
                .disabled(store.currentRoleUncheckedAcceptanceMarkdown == nil)
                // 导出当前分支验收未完成清单为 Markdown
                // 文件（Linear / GitHub 任务清单未完成项
                // 按接收方导出归档的键盘思路）：派给这
                // 一支、验收没勾完的卡清单要存档或发给
                // 别人时 ⌃⌘⇧X 直接弹保存面板导走，不
                // 用先开待处理总览按接收分支筛完再只看
                // 验收未完成导出；菜单里写清几张，这一
                // 支没有这样的卡时禁用。⌃⌘X 是复制清
                // 单，多按一个 ⇧ 是导出成文件。
                Button(store.currentRoleUncheckedAcceptanceCount > 0
                       ? "导出当前分支验收未完成清单为 Markdown 文件（\(store.currentRoleUncheckedAcceptanceCount) 张）…"
                       : "导出当前分支验收未完成清单为 Markdown 文件…") { exportCurrentRoleUncheckedAcceptance() }
                .keyboardShortcut("x", modifiers: [.command, .control, .shift])
                .disabled(store.currentRoleUncheckedAcceptanceMarkdown == nil)
                // 复制全部有备注待确认清单（Linear 私人
                // 备注巡视的键盘思路）：审卡时写下的顾
                // 虑散在几个项目里，复盘时 ⌃⌥⌘N 直接
                // 进剪贴板，不用先开待处理总览只看有
                // 备注再复制；菜单里写清几张，没有写
                // 了备注的卡时禁用。⌘⌥⇧' 是全部待确
                // 认清单，这个键只抄写了备注的。
                Button(store.notedCardTotal > 0
                       ? "复制全部有备注待确认清单（\(store.notedCardTotal) 张）"
                       : "复制全部有备注待确认清单") {
                    if let text = store.allNotedPendingMarkdown {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("n", modifiers: [.command, .control, .option])
                .disabled(store.allNotedPendingMarkdown == nil)
                // 导出全部有备注待确认清单为 Markdown 文
                // 件（Linear 私人备注导出归档的键盘思
                // 路）：写了备注的卡清单要存档或发给别
                // 人时 ⌃⌥⌘⇧N 直接弹保存面板整份导
                // 走，不用先开待处理总览只看有备注再
                // 导出；菜单里写清几张，没有写了备注
                // 的卡时禁用。⌃⌥⌘N 是复制清单，多按
                // 一个 ⇧ 是导出成文件。
                Button(store.notedCardTotal > 0
                       ? "导出全部有备注待确认清单为 Markdown 文件（\(store.notedCardTotal) 张）…"
                       : "导出全部有备注待确认清单为 Markdown 文件…") { exportAllNotedPending() }
                .keyboardShortcut("n", modifiers: [.command, .control, .option, .shift])
                .disabled(store.allNotedPendingMarkdown == nil)
                // 复制当前项目有备注待确认清单（Linear
                // 私人备注按项目收窄的键盘思路）：只想
                // 把手头项目审卡时写下的顾虑贴进复盘
                // 时 ⌃⌥⌘P 直接进剪贴板，不用先开待处
                // 理总览按项目筛完再只看有备注复制；
                // 菜单里写清几张，本项目没有这样的卡
                // 时禁用。⌃⌥⌘N 是全部项目清单，这个
                // 键是当前项目。
                Button(store.currentProjectNotedCount > 0
                       ? "复制当前项目有备注待确认清单（\(store.currentProjectNotedCount) 张）"
                       : "复制当前项目有备注待确认清单") {
                    if let text = store.currentProjectNotedMarkdown {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("p", modifiers: [.command, .control, .option])
                .disabled(store.currentProjectNotedMarkdown == nil)
                // 导出当前项目有备注待确认清单为
                // Markdown 文件（Linear 私人备注按项目
                // 导出归档的键盘思路）：手头项目审卡时
                // 写下的顾虑要存档或发给别人时
                // ⌃⌥⌘⇧P 直接弹保存面板导走，不用先开
                // 待处理总览按项目筛完再只看有备注导
                // 出；菜单里写清几张，本项目没有这样
                // 的卡时禁用。⌃⌥⌘P 是复制清单，多按
                // 一个 ⇧ 是导出成文件。
                Button(store.currentProjectNotedCount > 0
                       ? "导出当前项目有备注待确认清单为 Markdown 文件（\(store.currentProjectNotedCount) 张）…"
                       : "导出当前项目有备注待确认清单为 Markdown 文件…") { exportCurrentProjectNotedPending() }
                .keyboardShortcut("p", modifiers: [.command, .control, .option, .shift])
                .disabled(store.currentProjectNotedMarkdown == nil)
                // 复制当前分支有备注待确认清单（Linear
                // 私人备注按接收方收窄的键盘思路）：只
                // 想把派给这一支、审卡时写下顾虑的卡贴
                // 进复盘时 ⌃⌥⌘B 直接进剪贴板，不用先
                // 开待处理总览按接收分支筛完再只看有
                // 备注复制；菜单里写清几张，这一支没有
                // 这样的卡时禁用。⌃⌥⌘P 是当前项目清
                // 单，这个键是当前分支。
                Button(store.currentRoleNotedCount > 0
                       ? "复制当前分支有备注待确认清单（\(store.currentRoleNotedCount) 张）"
                       : "复制当前分支有备注待确认清单") {
                    if let text = store.currentRoleNotedMarkdown {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("b", modifiers: [.command, .control, .option])
                .disabled(store.currentRoleNotedMarkdown == nil)
                // 导出当前分支有备注待确认清单为
                // Markdown 文件（Linear 私人备注按接收
                // 方导出归档的键盘思路）：派给这一支、
                // 审卡时写下顾虑的卡清单要存档或发给
                // 别人时 ⌃⌥⌘⇧B 直接弹保存面板导走，
                // 不用先开待处理总览按接收分支筛完再
                // 只看有备注导出；菜单里写清几张，这一
                // 支没有这样的卡时禁用。⌃⌥⌘B 是复制
                // 清单，多按一个 ⇧ 是导出成文件。
                Button(store.currentRoleNotedCount > 0
                       ? "导出当前分支有备注待确认清单为 Markdown 文件（\(store.currentRoleNotedCount) 张）…"
                       : "导出当前分支有备注待确认清单为 Markdown 文件…") { exportCurrentRoleNotedPending() }
                .keyboardShortcut("b", modifiers: [.command, .control, .option, .shift])
                .disabled(store.currentRoleNotedMarkdown == nil)
                // 复制全部有附件待确认清单（Slack 搜索
                // 按内容类型筛的键盘思路）：卡跟着截图
                // 或文件一起派的散在几个项目里，复盘时
                // ⌃⌥⌘A 直接进剪贴板，不用先开待处理
                // 总览只看有附件再复制；菜单里写清几
                // 张，没有带了附件的卡时禁用。⌘⌥⇧'
                // 是全部待确认清单，这个键只抄带了附
                // 件的。
                Button(store.attachmentCardTotal > 0
                       ? "复制全部有附件待确认清单（\(store.attachmentCardTotal) 张）"
                       : "复制全部有附件待确认清单") {
                    if let text = store.allAttachmentPendingMarkdown {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("a", modifiers: [.command, .control, .option])
                .disabled(store.allAttachmentPendingMarkdown == nil)
                // 导出全部有附件待确认清单为 Markdown 文
                // 件（Slack 搜索按内容类型筛导出归档的键
                // 盘思路）：跟着截图或文件一起派的卡清单
                // 要存档或发给别人时 ⌃⌥⌘⇧A 直接弹保存
                // 面板导走，不用先开待处理总览只看有附
                // 件再导出；菜单里写清几张，没有带了附
                // 件的卡时禁用。⌃⌥⌘A 是复制清单，多按
                // 一个 ⇧ 是导出成文件。
                Button(store.attachmentCardTotal > 0
                       ? "导出全部有附件待确认清单为 Markdown 文件（\(store.attachmentCardTotal) 张）…"
                       : "导出全部有附件待确认清单为 Markdown 文件…") { exportAllAttachmentPending() }
                .keyboardShortcut("a", modifiers: [.command, .control, .option, .shift])
                .disabled(store.allAttachmentPendingMarkdown == nil)
                // 复制当前项目有附件待确认清单（Slack 搜
                // 索按内容类型筛按项目收窄的键盘思路）：
                // 只想把手头项目跟着截图或文件一起派的
                // 卡贴进复盘时 ⌃⌥⌘C 直接进剪贴板，不
                // 用先开待处理总览按项目筛完再只看有附
                // 件复制；菜单里写清几张，本项目没有带
                // 了附件的卡时禁用。⌃⌥⌘A 是全部项目，
                // 这个键是当前项目。
                Button(store.currentProjectAttachmentPendingCount > 0
                       ? "复制当前项目有附件待确认清单（\(store.currentProjectAttachmentPendingCount) 张）"
                       : "复制当前项目有附件待确认清单") {
                    if let text = store.currentProjectAttachmentPendingMarkdown {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("c", modifiers: [.command, .control, .option])
                .disabled(store.currentProjectAttachmentPendingMarkdown == nil)
                // 导出当前项目有附件待确认清单为 Markdown
                // 文件（Slack 搜索按内容类型筛按项目导出
                // 归档的键盘思路）：手头项目跟着截图或文
                // 件一起派的卡清单要存档或发给别人时
                // ⌃⌥⌘⇧C 直接弹保存面板导走，不用先开
                // 待处理总览按项目筛完再只看有附件导
                // 出；菜单里写清几张，本项目没有带了附
                // 件的卡时禁用。⌃⌥⌘C 是复制清单，多按
                // 一个 ⇧ 是导出成文件。
                Button(store.currentProjectAttachmentPendingCount > 0
                       ? "导出当前项目有附件待确认清单为 Markdown 文件（\(store.currentProjectAttachmentPendingCount) 张）…"
                       : "导出当前项目有附件待确认清单为 Markdown 文件…") { exportCurrentProjectAttachmentPending() }
                .keyboardShortcut("c", modifiers: [.command, .control, .option, .shift])
                .disabled(store.currentProjectAttachmentPendingMarkdown == nil)
                // 复制当前分支有附件待确认清单（Slack 搜
                // 索按内容类型筛按接收方收窄的键盘思
                // 路）：只想把派给这一支、跟着截图或文件
                // 一起派的卡贴进交接说明时 ⌃⌥⌘D 直接
                // 进剪贴板，不用先开待处理总览按接收分
                // 支筛完再只看有附件复制；菜单里写清几
                // 张，这一支没有带了附件的卡时禁用。
                // ⌃⌥⌘C 是当前项目，这个键是当前分支。
                Button(store.currentRoleAttachmentPendingCount > 0
                       ? "复制当前分支有附件待确认清单（\(store.currentRoleAttachmentPendingCount) 张）"
                       : "复制当前分支有附件待确认清单") {
                    if let text = store.currentRoleAttachmentPendingMarkdown {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("d", modifiers: [.command, .control, .option])
                .disabled(store.currentRoleAttachmentPendingMarkdown == nil)
                // 导出当前分支有附件待确认清单为 Markdown
                // 文件（Slack 搜索按内容类型筛按接收方导
                // 出归档的键盘思路）：派给这一支、跟着截
                // 图或文件一起派的卡清单要存档或发给别
                // 人时 ⌃⌥⌘⇧D 直接弹保存面板导走，不用
                // 先开待处理总览按接收分支筛完再只看有
                // 附件导出；菜单里写清几张，这一支没有
                // 带了附件的卡时禁用。⌃⌥⌘D 是复制清
                // 单，多按一个 ⇧ 是导出成文件。
                Button(store.currentRoleAttachmentPendingCount > 0
                       ? "导出当前分支有附件待确认清单为 Markdown 文件（\(store.currentRoleAttachmentPendingCount) 张）…"
                       : "导出当前分支有附件待确认清单为 Markdown 文件…") { exportCurrentRoleAttachmentPending() }
                .keyboardShortcut("d", modifiers: [.command, .control, .option, .shift])
                .disabled(store.currentRoleAttachmentPendingMarkdown == nil)
                // 复制全部收藏清单（Slack Saved Items 导出
                // 的键盘思路）：星标攒的是要点，整份贴进复
                // 盘时 ⌘⇧; 直接进剪贴板，不用先开收藏一览
                // 再点复制；菜单里写清几条，没有收藏时禁
                // 用。⌘⇧S 是打开收藏一览，⌘⇧; 是整份抄走。
                Button(store.starredTotalCount > 0
                       ? "复制全部收藏清单（\(store.starredTotalCount) 条）"
                       : "复制全部收藏清单") {
                    if let text = store.allStarredMarkdown {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut(";", modifiers: [.command, .shift])
                .disabled(store.allStarredMarkdown == nil)
                // 导出全部收藏为 Markdown 文件（Slack Saved
                // Items 导出的键盘思路）：星标要点要存档或
                // 发给别人时 ⌘⇧` 直接弹保存面板整份导走，
                // 不用先开收藏一览再点导出；菜单里写清几
                // 条，没有收藏时禁用。⌘⇧; 是复制清单，⌘⇧`
                // 是导出成文件。
                Button(store.starredTotalCount > 0
                       ? "导出全部收藏为 Markdown 文件（\(store.starredTotalCount) 条）…"
                       : "导出全部收藏为 Markdown 文件…") { exportAllStarred() }
                .keyboardShortcut("`", modifiers: [.command, .shift])
                .disabled(store.allStarredMarkdown == nil)
                // 复制本项目收藏清单（Slack Saved Items 按
                // 项目收窄的键盘思路）：只想把手头项目留的
                // 要点贴进复盘时 ⌘⌥⇧5 直接进剪贴板，不用
                // 先开收藏一览按项目筛完再复制；菜单里写
                // 清几条，本项目没有收藏时禁用。⌘⇧; 是全
                // 部项目清单，这个键是本项目。
                Button(store.currentProjectStarredCount > 0
                       ? "复制本项目收藏清单（\(store.currentProjectStarredCount) 条）"
                       : "复制本项目收藏清单") {
                    if let text = store.currentProjectStarredMarkdown {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("5", modifiers: [.command, .option, .shift])
                .disabled(store.currentProjectStarredMarkdown == nil)
                // 导出本项目收藏清单为 Markdown 文件（Slack
                // Saved Items 按项目导出归档的键盘思路）：
                // 手头项目留的要点要存档或发给别人时
                // ⌘⌥⇧6 直接弹保存面板导走，不用先开收藏
                // 一览按项目筛再点导出；菜单里写清几条，
                // 本项目没有收藏时禁用。⌘⌥⇧5 是复制清单，
                // 这个键是导出成文件。
                Button(store.currentProjectStarredCount > 0
                       ? "导出本项目收藏清单为 Markdown 文件（\(store.currentProjectStarredCount) 条）…"
                       : "导出本项目收藏清单为 Markdown 文件…") { exportCurrentProjectStarred() }
                .keyboardShortcut("6", modifiers: [.command, .option, .shift])
                .disabled(store.currentProjectStarredMarkdown == nil)
                // 复制当前分支收藏清单（Slack Saved Items 按
                // 来源收窄的键盘思路）：只想把这一支留的要
                // 点贴进复盘时 ⌘⌥⇧7 直接进剪贴板，不用先
                // 开收藏一览按分支筛完再复制；菜单里写清
                // 几条，这一支没有收藏时禁用。⌘⌥⇧5 是本
                // 项目清单，这个键是当前分支。
                Button(store.currentRoleStarredCount > 0
                       ? "复制当前分支收藏清单（\(store.currentRoleStarredCount) 条）"
                       : "复制当前分支收藏清单") {
                    if let text = store.currentRoleStarredMarkdown {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("7", modifiers: [.command, .option, .shift])
                .disabled(store.currentRoleStarredMarkdown == nil)
                // 导出当前分支收藏清单为 Markdown 文件
                // （Slack Saved Items 按来源导出归档的键盘
                // 思路）：这一支的要点整份存档或发给别人
                // 时 ⌃⌘S 直接弹保存面板导走，不用先开收藏
                // 一览按分支筛再点导出；菜单里写清几条，
                // 这一支没有收藏时禁用。⌘⌥⇧7 是复制清单，
                // 这个键是导出成文件；⌃⌘ 是新开的一档，
                // S 记收藏（Starred）。
                Button(store.currentRoleStarredCount > 0
                       ? "导出当前分支收藏清单为 Markdown 文件（\(store.currentRoleStarredCount) 条）…"
                       : "导出当前分支收藏清单为 Markdown 文件…") { exportCurrentRoleStarred() }
                .keyboardShortcut("s", modifiers: [.command, .control])
                .disabled(store.currentRoleStarredMarkdown == nil)
                // 删除当前项目（Linear 删除项目的键盘入口）：
                // 项目做完了 ⌘⌥⌫ 直接弹确认框写清分支、消息、
                // 卡数，确认后才删，不用先进项目设置找危险
                // 操作；项目里有分支正在执行时禁用。⌘⇧⌫ 是
                // 删除当前分支，⌘⌥⌫ 是删整个项目。
                Button(store.project.map { "删除当前项目（\($0.roles.count) 个分支）…" }
                       ?? "删除当前项目…") { store.requestDeleteCurrentProject() }
                    .keyboardShortcut(.delete, modifiers: [.command, .option])
                    .disabled(!store.canDeleteCurrentProject)
                Divider()
                // 导出数据备份（Time Machine / Notion 导出工作区的
                // 键盘入口）：换电脑、重装前 ⌘⌥E 直接弹保存面板
                // 导一份 JSON，不用先开“文件”菜单找最后一项；
                // 一个项目都没有时导出来是空的，菜单项禁用。
                Button("导出数据备份…") { exportBackup() }
                    .keyboardShortcut("e", modifiers: [.command, .option])
                    .disabled(!store.canExportBackup)
                // 从备份恢复（Time Machine / Notion 导入工作区的
                // 键盘入口）：换了电脑、重装后 ⌘⌥O 直接弹文件
                // 选择面板把备份导回来，不用先开“文件”菜单找；
                // 没数据时正是要恢复的时候，所以不禁用。选完
                // 文件还有确认框，恢复会替换当前全部数据这件
                // 事不会误触。
                Button("从备份恢复…") { importBackup() }
                    .keyboardShortcut("o", modifiers: [.command, .option])
            }
            CommandMenu("前往") {
                Button("快速切换分支…") { store.showQuickSwitcher = true }
                    .keyboardShortcut("k", modifiers: .command)
                Button("全局搜索…") { store.showGlobalSearch = true }
                    .keyboardShortcut("f", modifiers: [.command, .shift])
                Button("待处理总览…") { store.showPendingOverview = true }
                    .keyboardShortcut("t", modifiers: [.command, .shift])
                // 审下一张待确认卡（Linear 审队列的思路）：全部项目
                // 里最老的一张直接打开详情审，审完再按一次接着审
                // 下一张，不用先开总览再点；菜单里写清还积了几张，
                // 没有待确认卡时禁用。
                Button(store.pendingCardTotal > 0
                       ? "审下一张待确认卡（\(store.pendingCardTotal) 张）"
                       : "审下一张待确认卡") { store.reviewNextPendingCard() }
                    .keyboardShortcut("p", modifiers: [.command, .shift])
                    .disabled(store.nextPendingCardTarget == nil)
                // 审本项目下一张待确认卡（Linear 审队列按
                // 项目收窄的思路）：只想先清完手头这个项目
                // 的卡时 ⌘⌥⇧] 直接打开本项目最老的一张，
                // 不会被别项目更老的卡带走；菜单里写清本
                // 项目还积了几张，没有时禁用。⌘⇧P 是全部
                // 项目，多按一个 ⌥ 只审本项目。
                Button(store.currentProjectPendingCount > 0
                       ? "审本项目下一张待确认卡（\(store.currentProjectPendingCount) 张）"
                       : "审本项目下一张待确认卡") {
                    store.reviewNextPendingCardInCurrentProject()
                }
                    .keyboardShortcut("]", modifiers: [.command, .option, .shift])
                    .disabled(store.currentProjectNextPendingCardTarget == nil)
                // 审下一张超期待确认卡（Linear / Todoist
                // 逾期任务巡视的思路）：放超过一天的卡多
                // 半是被漏了，⌃⌘I 直接打开全部项目里放
                // 最久的一张审，审完再按一次接着审下一
                // 张超期的，不用先开总览只看超期再点；
                // 菜单里写清几张超期，没有时禁用。⌘⇧P
                // 是全部待确认最老的一张，多按一个 ⌃
                // 只审超期的。
                Button(store.overdueCardTotal > 0
                       ? "审下一张超期待确认卡（\(store.overdueCardTotal) 张）"
                       : "审下一张超期待确认卡") { store.reviewNextOverdueCard() }
                    .keyboardShortcut("i", modifiers: [.command, .control])
                    .disabled(store.nextOverdueCardTarget == nil)
                // 审本项目下一张超期待确认卡（Linear /
                // Todoist 逾期任务巡视按项目收窄的思
                // 路）：只想先清完手头项目被漏的卡时
                // ⌃⌘⇧I 直接打开本项目放最久的一张，
                // 不会被别项目更老的卡带走；菜单里写
                // 清本项目几张超期，没有时禁用。⌃⌘I
                // 是全部项目，多按一个 ⇧ 只审本项目。
                Button(store.currentProjectOverdueCount > 0
                       ? "审本项目下一张超期待确认卡（\(store.currentProjectOverdueCount) 张）"
                       : "审本项目下一张超期待确认卡") {
                    store.reviewNextOverdueCardInCurrentProject()
                }
                    .keyboardShortcut("i", modifiers: [.command, .control, .shift])
                    .disabled(store.currentProjectNextOverdueCardTarget == nil)
                // 审下一张验收未完成卡（Linear / GitHub
                // 任务清单未完成项巡视的思路）：验收还
                // 没勾完的卡散在几个项目里时，⌃⌘Z 直
                // 接打开放最久的一张，审完关掉再按接着
                // 审下一张，不用先开待处理总览只看验收
                // 未完成再点；菜单里写清几张，没有时禁
                // 用。⌃⌘I 只审超期的，这个键只审验收
                // 没勾完的。
                Button(store.uncheckedAcceptanceTotal > 0
                       ? "审下一张验收未完成卡（\(store.uncheckedAcceptanceTotal) 张）"
                       : "审下一张验收未完成卡") {
                    store.reviewNextUncheckedAcceptanceCard()
                }
                    .keyboardShortcut("z", modifiers: [.command, .control])
                    .disabled(store.nextUncheckedAcceptanceCardTarget == nil)
                // 审本项目下一张验收未完成卡（Linear /
                // GitHub 任务清单未完成项巡视按项目收
                // 窄的思路）：只想先清完手头项目验收
                // 没勾完的卡时 ⌃⌘⇧Z 直接打开本项目放
                // 最久的一张，不会被别项目更老的卡带
                // 走；菜单里写清本项目几张，没有时禁
                // 用。⌃⌘Z 是全部项目，多按一个 ⇧ 只
                // 审本项目。
                Button(store.currentProjectUncheckedAcceptanceCount > 0
                       ? "审本项目下一张验收未完成卡（\(store.currentProjectUncheckedAcceptanceCount) 张）"
                       : "审本项目下一张验收未完成卡") {
                    store.reviewNextUncheckedAcceptanceCardInCurrentProject()
                }
                    .keyboardShortcut("z", modifiers: [.command, .control, .shift])
                    .disabled(store.currentProjectNextUncheckedAcceptanceCardTarget == nil)
                // 审下一张有备注待确认卡（Linear 私人备
                // 注巡视的思路）：审卡时写下的顾虑散在
                // 几个项目里时，⌃⌥⌘I 直接打开放最久
                // 的一张，审完关掉再按接着审下一张，不
                // 用先开待处理总览只看有备注再点；菜单
                // 里写清几张，没有时禁用。⌃⌘I 只审超
                // 期的，这个键只审写了备注的。
                Button(store.notedCardTotal > 0
                       ? "审下一张有备注待确认卡（\(store.notedCardTotal) 张）"
                       : "审下一张有备注待确认卡") {
                    store.reviewNextNotedCard()
                }
                    .keyboardShortcut("i", modifiers: [.command, .control, .option])
                    .disabled(store.nextNotedCardTarget == nil)
                // 审本项目下一张有备注待确认卡（Linear
                // 私人备注巡视按项目收窄的思路）：只想
                // 先清完手头项目写下顾虑的卡时
                // ⌃⌥⌘⇧I 直接打开本项目放最久的一
                // 张，不会被别项目更老的卡带走；菜单里
                // 写清本项目几张，没有时禁用。⌃⌥⌘I
                // 是全部项目，多按一个 ⇧ 只审本项目。
                Button(store.currentProjectNotedCount > 0
                       ? "审本项目下一张有备注待确认卡（\(store.currentProjectNotedCount) 张）"
                       : "审本项目下一张有备注待确认卡") {
                    store.reviewNextNotedCardInCurrentProject()
                }
                    .keyboardShortcut("i", modifiers: [.command, .control, .option, .shift])
                    .disabled(store.currentProjectNextNotedCardTarget == nil)
                // 审下一张有附件待确认卡（Slack 搜索按内
                // 容类型筛的巡视思路）：卡跟着截图或文件
                // 一起派、散在几个项目里时，⌃⌥⌘E 直接
                // 打开放最久的一张对着原图审，审完关掉
                // 再按接着审下一张，不用先开待处理总览
                // 只看有附件再点；菜单里写清几张，没有
                // 时禁用。⌃⌥⌘I 只审写了备注的，这个键
                // 只审带了附件的。
                Button(store.attachmentCardTotal > 0
                       ? "审下一张有附件待确认卡（\(store.attachmentCardTotal) 张）"
                       : "审下一张有附件待确认卡") {
                    store.reviewNextAttachmentCard()
                }
                    .keyboardShortcut("e", modifiers: [.command, .control, .option])
                    .disabled(store.nextAttachmentCardTarget == nil)
                // 审本项目下一张有附件待确认卡（Slack 按
                // 内容类型筛按项目收窄的思路）：只想先清
                // 完手头项目跟着截图或文件一起派的卡时
                // ⌃⌥⌘⇧E 直接打开本项目放最久的一张，
                // 不会被别项目更老的卡带走；菜单里写清
                // 本项目几张，没有时禁用。⌃⌥⌘E 是全部
                // 项目，多按一个 ⇧ 只审本项目。
                Button(store.currentProjectAttachmentPendingCount > 0
                       ? "审本项目下一张有附件待确认卡（\(store.currentProjectAttachmentPendingCount) 张）"
                       : "审本项目下一张有附件待确认卡") {
                    store.reviewNextAttachmentCardInCurrentProject()
                }
                    .keyboardShortcut("e", modifiers: [.command, .control, .option, .shift])
                    .disabled(store.currentProjectNextAttachmentCardTarget == nil)
                Button("收藏一览…") { store.showStarredOverview = true }
                    .keyboardShortcut("s", modifiers: [.command, .shift])
                // 跳到下一个未读分支（Slack 跳到下一个未读频道的思路）：
                // 未读角标散在几个项目里时，⌘⇧U 一个一个清过去，不用
                // 在侧边栏和项目菜单里翻；没有未读时禁用。
                Button("下一个未读分支") { store.jumpToNextUnread() }
                    .keyboardShortcut("u", modifiers: [.command, .shift])
                    .disabled(store.nextUnreadTarget == nil)
                // 上一个未读分支（Slack 上一个未读频道的思路）：⌘⇧U
                // 清未读跳过头了 ⌘⌥⇧U 直接退回去，不用绕一整圈；
                // 没有未读时同样禁用。
                Button("上一个未读分支") { store.jumpToPreviousUnread() }
                    .keyboardShortcut("u", modifiers: [.command, .option, .shift])
                    .disabled(store.previousUnreadTarget == nil)
                // 下一个正在执行的分支（Slack 跳到下一个未读
                // 频道的同款思路）：几个项目、几个分支同时在
                // 跑时，⌘⌥] 挨个看它们跑到哪了，不用在侧边
                // 栏和项目菜单里翻“执行中”标记；没有别的分
                // 支在跑时禁用。⌘] 是前进，多按一个 ⌥ 是下
                // 一个正在执行的。
                Button("下一个正在执行的分支") { store.jumpToNextRunning() }
                    .keyboardShortcut("]", modifiers: [.command, .option])
                    .disabled(store.nextRunningTarget == nil)
                // 上一个正在执行的分支：⌘⌥] 跳过头了
                // ⌘⌥[ 直接退回去，不用绕一整圈；没有别的
                // 分支在跑时同样禁用。
                Button("上一个正在执行的分支") { store.jumpToPreviousRunning() }
                    .keyboardShortcut("[", modifiers: [.command, .option])
                    .disabled(store.previousRunningTarget == nil)
                // 下一个有草稿的分支（Slack 草稿汇总的跳转
                // 思路）：几个项目、几个分支各留了半句没发
                // 出去的口令时，⌘⇧. 挨个回去接着写，不用
                // 在侧边栏翻草稿标记；没有别的分支留着草稿
                // 时禁用。⌘. 是停止当前轮次，多按一个 ⇧ 是
                // 跳草稿。
                Button("下一个有草稿的分支") { store.jumpToNextDraft() }
                    .keyboardShortcut(".", modifiers: [.command, .shift])
                    .disabled(store.nextDraftTarget == nil)
                // 上一个有草稿的分支：⌘⇧. 跳过头了 ⌘⇧,
                // 直接退回去，不用绕一整圈；没有别的分支留
                // 着草稿时同样禁用。⌘, 是模型设置，多按一
                // 个 ⇧ 是跳草稿。
                Button("上一个有草稿的分支") { store.jumpToPreviousDraft() }
                    .keyboardShortcut(",", modifiers: [.command, .shift])
                    .disabled(store.previousDraftTarget == nil)
                // 下一个有待确认卡的分支（Linear 审队列按分
                // 支走的思路）：待确认卡散在几个项目时，先落
                // 到有卡等着审的分支上看上下文，再决定审哪
                // 张，不用在待处理总览里翻；没有别的分支有
                // 卡时禁用。⌘⌥→ 是下一个项目，多按一个 ⇧
                // 是下一个有待确认卡的分支。
                Button("下一个有待确认卡的分支") { store.jumpToNextPendingRole() }
                    .keyboardShortcut(.rightArrow, modifiers: [.command, .option, .shift])
                    .disabled(store.nextPendingRoleTarget == nil)
                // 上一个有待确认卡的分支：⌘⌥⇧→ 跳过头了
                // ⌘⌥⇧← 直接退回去，不用绕一整圈；没有别的
                // 分支有卡时同样禁用。
                Button("上一个有待确认卡的分支") { store.jumpToPreviousPendingRole() }
                    .keyboardShortcut(.leftArrow, modifiers: [.command, .option, .shift])
                    .disabled(store.previousPendingRoleTarget == nil)
                // 下一个等待回传的分支（Linear 按状态巡视
                // 队列的思路）：派出去的任务还没回传时挨
                // 个落到派单分支上看等了多久，不用在侧边
                // 栏翻“等待回传”标记；没有别的分支在等时
                // 禁用。⌘⌥⇧→ 是下一个有待确认卡的分支，
                // 少按一个 ⌥ 是下一个等待回传的。
                Button("下一个等待回传的分支") { store.jumpToNextAwaitingRole() }
                    .keyboardShortcut(.rightArrow, modifiers: [.command, .shift])
                    .disabled(store.nextAwaitingRoleTarget == nil)
                // 上一个等待回传的分支：⌘⇧→ 跳过头了
                // ⌘⇧← 直接退回去，不用绕一整圈；没有别
                // 的分支在等时同样禁用。
                Button("上一个等待回传的分支") { store.jumpToPreviousAwaitingRole() }
                    .keyboardShortcut(.leftArrow, modifiers: [.command, .shift])
                    .disabled(store.previousAwaitingRoleTarget == nil)
                // 下一个有收藏消息的分支（Slack Saved
                // Items 按来源巡视的思路）：星标要点散在
                // 几个项目时，⌃⌘J 挨个落到有收藏的分支
                // 上连上下文一起看，不用开收藏一览逐条
                // 点；没有别的分支有收藏时禁用。⌘⇧J 是
                // 下一条收藏消息，多按一个 ⌃ 是下一个有
                // 收藏的分支。
                Button("下一个有收藏消息的分支") { store.jumpToNextStarredRole() }
                    .keyboardShortcut("j", modifiers: [.command, .control])
                    .disabled(store.nextStarredRoleTarget == nil)
                // 上一个有收藏消息的分支：⌃⌘J 跳过头了
                // ⌃⌘⇧J 直接退回去，不用绕一整圈；没有别
                // 的分支有收藏时同样禁用。
                Button("上一个有收藏消息的分支") { store.jumpToPreviousStarredRole() }
                    .keyboardShortcut("j", modifiers: [.command, .control, .shift])
                    .disabled(store.previousStarredRoleTarget == nil)
                // 下一个有附件的分支（Slack 文件浏览按来源
                // 巡视的思路）：截图和日志散在几个项目时，
                // ⌃⌘E 挨个落到有附件的分支上连上下文一
                // 起看，不用逐支开附件一览；没有别的分支
                // 有附件时禁用。⌘⇧E 是下一条带附件的消
                // 息，多按一个 ⌃ 是下一个有附件的分支。
                Button("下一个有附件的分支") { store.jumpToNextAttachmentRole() }
                    .keyboardShortcut("e", modifiers: [.command, .control])
                    .disabled(store.nextAttachmentRoleTarget == nil)
                // 上一个有附件的分支：⌃⌘E 跳过头了
                // ⌃⌘⇧E 直接退回去，不用绕一整圈；没有别
                // 的分支有附件时同样禁用。
                Button("上一个有附件的分支") { store.jumpToPreviousAttachmentRole() }
                    .keyboardShortcut("e", modifiers: [.command, .control, .shift])
                    .disabled(store.previousAttachmentRoleTarget == nil)
                // 下一个有超期待确认卡的分支（Linear /
                // Todoist 逾期任务巡视的思路）：卡放超过
                // 一天多半是被漏了，⌃⌘U 挨个落到有超期
                // 卡的接收分支上连上下文一起审，不用开
                // 待处理总览只看超期再逐张点；没有别的
                // 分支有超期卡时禁用。⌘⇧U 是下一个未读
                // 分支，多按一个 ⌃ 是下一个有超期卡的。
                Button("下一个有超期待确认卡的分支") { store.jumpToNextOverdueRole() }
                    .keyboardShortcut("u", modifiers: [.command, .control])
                    .disabled(store.nextOverdueRoleTarget == nil)
                // 上一个有超期待确认卡的分支：⌃⌘U 跳过
                // 头了 ⌃⌘⇧U 直接退回去，不用绕一整圈；
                // 没有别的分支有超期卡时同样禁用。
                Button("上一个有超期待确认卡的分支") { store.jumpToPreviousOverdueRole() }
                    .keyboardShortcut("u", modifiers: [.command, .control, .shift])
                    .disabled(store.previousOverdueRoleTarget == nil)
                // 下一个有备注待确认卡的分支（Linear 私
                // 人备注巡视的思路）：审卡时写下的顾虑散
                // 在几个分支里时，⌃⌥⌘J 挨个落到有备注
                // 卡的接收分支上连上下文一起处理，不用
                // 开待处理总览只看有备注再逐张点；没有
                // 别的分支有备注卡时禁用。⌃⌘U 是下一个
                // 有超期卡的分支，这个键只跳有备注卡的。
                Button("下一个有备注待确认卡的分支") { store.jumpToNextNotedRole() }
                    .keyboardShortcut("j", modifiers: [.command, .control, .option])
                    .disabled(store.nextNotedRoleTarget == nil)
                // 上一个有备注待确认卡的分支：⌃⌥⌘J 跳
                // 过头了 ⌃⌥⌘⇧J 直接退回去，不用绕一整
                // 圈；没有别的分支有备注卡时同样禁用。
                Button("上一个有备注待确认卡的分支") { store.jumpToPreviousNotedRole() }
                    .keyboardShortcut("j", modifiers: [.command, .control, .option, .shift])
                    .disabled(store.previousNotedRoleTarget == nil)
                // 下一个验收未完成卡的分支（Linear /
                // GitHub 任务清单未完成项巡视的思路）：
                // 验收没勾完的卡散在几个分支里时，
                // ⌃⌥⌘K 挨个落到有未完成卡的接收分支
                // 上连上下文一起处理，不用开待处理总览
                // 只看验收未完成再逐张点；没有别的分支
                // 有验收没勾完的卡时禁用。⌃⌥⌘J 是下一
                // 个有备注卡的分支，这个键只跳验收没勾
                // 完的。
                Button("下一个验收未完成卡的分支") { store.jumpToNextUncheckedRole() }
                    .keyboardShortcut("k", modifiers: [.command, .control, .option])
                    .disabled(store.nextUncheckedRoleTarget == nil)
                // 上一个验收未完成卡的分支：⌃⌥⌘K 跳过
                // 头了 ⌃⌥⌘⇧K 直接退回去，不用绕一整
                // 圈；没有别的分支有验收没勾完的卡时同
                // 样禁用。
                Button("上一个验收未完成卡的分支") { store.jumpToPreviousUncheckedRole() }
                    .keyboardShortcut("k", modifiers: [.command, .control, .option, .shift])
                    .disabled(store.previousUncheckedRoleTarget == nil)
                // 下一个有附件待确认卡的分支（Slack 搜
                // 索按内容类型筛的思路）：跟着截图或文
                // 件一起派的卡散在几个分支里时，⌃⌥⌘L
                // 挨个落到有附件卡的接收分支上连上下
                // 文一起处理，不用开待处理总览只看有
                // 附件再逐张点；没有别的分支有带附件
                // 的待确认卡时禁用。⌃⌘E 是下一个有附
                // 件消息的分支，这个键只跳有附件待确
                // 认卡的。
                Button("下一个有附件待确认卡的分支") { store.jumpToNextAttachmentPendingRole() }
                    .keyboardShortcut("l", modifiers: [.command, .control, .option])
                    .disabled(store.nextAttachmentPendingRoleTarget == nil)
                // 上一个有附件待确认卡的分支：⌃⌥⌘L
                // 跳过头了 ⌃⌥⌘⇧L 直接退回去，不用绕
                // 一整圈；没有别的分支有带附件的待确
                // 认卡时同样禁用。
                Button("上一个有附件待确认卡的分支") { store.jumpToPreviousAttachmentPendingRole() }
                    .keyboardShortcut("l", modifiers: [.command, .control, .option, .shift])
                    .disabled(store.previousAttachmentPendingRoleTarget == nil)
                // 下一个置顶分支（Slack 钉选频道巡视的
                // 思路）：置顶就是标了「这几支最重
                // 要」，⌃⌥⌘M 挨个落到各项目置顶的分
                // 支上巡视，不用 ⌘K 只看置顶再敲字
                // 选；没有别的分支置顶时禁用。
                Button("下一个置顶分支") { store.jumpToNextPinnedRole() }
                    .keyboardShortcut("m", modifiers: [.command, .control, .option])
                    .disabled(store.nextPinnedRoleTarget == nil)
                // 上一个置顶分支：⌃⌥⌘M 跳过头了
                // ⌃⌥⌘⇧M 直接退回去，不用绕一整圈；
                // 没有别的分支置顶时同样禁用。
                Button("上一个置顶分支") { store.jumpToPreviousPinnedRole() }
                    .keyboardShortcut("m", modifiers: [.command, .control, .option, .shift])
                    .disabled(store.previousPinnedRoleTarget == nil)
                // 下一个已归档分支（Slack / Linear 归
                // 档巡视的思路）：做完收起来的分支散
                // 在几个项目里时，⌃⌥⌘O 挨个落过去
                // 巡视，看完决定恢复还是删掉，不用
                // ⌘K 只看已归档再敲字选；没有别的分
                // 支已归档时禁用。
                Button("下一个已归档分支") { store.jumpToNextArchivedRole() }
                    .keyboardShortcut("o", modifiers: [.command, .control, .option])
                    .disabled(store.nextArchivedRoleTarget == nil)
                // 上一个已归档分支：⌃⌥⌘O 跳过头了
                // ⌃⌥⌘⇧O 直接退回去，不用绕一整圈；
                // 没有别的分支已归档时同样禁用。
                Button("上一个已归档分支") { store.jumpToPreviousArchivedRole() }
                    .keyboardShortcut("o", modifiers: [.command, .control, .option, .shift])
                    .disabled(store.previousArchivedRoleTarget == nil)
                // 下一个有分支备注的分支（Linear /
                // Notion 分支说明巡视的思路）：备注
                // 写了「这支负责什么」，⌃⌥⌘R 挨个
                // 落到各项目写了备注的分支上巡视，
                // 不用 ⌘K 按备注过滤再敲字选；没有
                // 别的分支写了备注时禁用。⌃⌥⌘J 是
                // 下一个有备注待确认卡的分支，这个
                // 键只跳分支本身写了备注的。
                Button("下一个有分支备注的分支") { store.jumpToNextBranchNoteRole() }
                    .keyboardShortcut("r", modifiers: [.command, .control, .option])
                    .disabled(store.nextBranchNoteRoleTarget == nil)
                // 上一个有分支备注的分支：⌃⌥⌘R 跳
                // 过头了 ⌃⌥⌘⇧R 直接退回去，不用绕
                // 一整圈；没有别的分支写了备注时同
                // 样禁用。
                Button("上一个有分支备注的分支") { store.jumpToPreviousBranchNoteRole() }
                    .keyboardShortcut("r", modifiers: [.command, .control, .option, .shift])
                    .disabled(store.previousBranchNoteRoleTarget == nil)
                // 下一个有已中止消息的分支（GitHub
                // Actions 失败运行巡视的思路）：中
                // 止过的轮次多半还欠一个交代，
                // ⌃⌥⌘S 挨个落到各项目有已中止消
                // 息的分支上巡视，不用全局搜索只看
                // 已中止逐条点；没有别的分支有已中
                // 止消息时禁用。⌘⇧= 是下一条已中
                // 止消息，这个键跳的是分支。
                Button("下一个有已中止消息的分支") { store.jumpToNextCancelledRole() }
                    .keyboardShortcut("s", modifiers: [.command, .control, .option])
                    .disabled(store.nextCancelledRoleTarget == nil)
                // 上一个有已中止消息的分支：⌃⌥⌘S 跳
                // 过头了 ⌃⌥⌘⇧S 直接退回去，不用绕
                // 一整圈；没有别的分支有已中止消息时
                // 同样禁用。
                Button("上一个有已中止消息的分支") { store.jumpToPreviousCancelledRole() }
                    .keyboardShortcut("s", modifiers: [.command, .control, .option, .shift])
                    .disabled(store.previousCancelledRoleTarget == nil)
                // 下一个已绑会话的分支（Slack 已连外
                // 部频道的巡视思路）：绑了 Codex /
                // Claude 原生会话的分支散在几个项目
                // 里时，⌃⌥⌘T 挨个落过去巡视，确认
                // 绑的还是想要的那段对话；没有别的
                // 分支绑了会话时禁用。
                Button("下一个已绑会话的分支") { store.jumpToNextBoundSessionRole() }
                    .keyboardShortcut("t", modifiers: [.command, .control, .option])
                    .disabled(store.nextBoundSessionRoleTarget == nil)
                // 上一个已绑会话的分支：⌃⌥⌘T 跳过
                // 头了 ⌃⌥⌘⇧T 直接退回去，不用绕一
                // 整圈；没有别的分支绑了会话时同样
                // 禁用。
                Button("上一个已绑会话的分支") { store.jumpToPreviousBoundSessionRole() }
                    .keyboardShortcut("t", modifiers: [.command, .control, .option, .shift])
                    .disabled(store.previousBoundSessionRoleTarget == nil)
                // 下一个有排队消息的分支（Slack 待发
                // 队列巡视的思路）：几支分支都排了等
                // 着发的口令时，⌃⌥⌘U 挨个落过去巡
                // 视，决定撤回还是调序；没有别的分
                // 支排了消息时禁用。
                Button("下一个有排队消息的分支") { store.jumpToNextQueuedRole() }
                    .keyboardShortcut("u", modifiers: [.command, .control, .option])
                    .disabled(store.nextQueuedRoleTarget == nil)
                // 上一个有排队消息的分支：⌃⌥⌘U 跳
                // 过头了 ⌃⌥⌘⇧U 直接退回去，不用绕
                // 一整圈；没有别的分支排了消息时同
                // 样禁用。
                Button("上一个有排队消息的分支") { store.jumpToPreviousQueuedRole() }
                    .keyboardShortcut("u", modifiers: [.command, .control, .option, .shift])
                    .disabled(store.previousQueuedRoleTarget == nil)
                // 下一个最近一轮失败的分支（GitHub
                // Actions 失败运行巡视的思路）：几支
                // 分支最近一轮跑挂了时，⌃⌥⌘V 挨个
                // 落过去巡视，决定重新生成还是改口
                // 令；没有别的分支最近一轮失败时禁
                // 用。失败后又跑成功的不算。
                Button("下一个最近一轮失败的分支") { store.jumpToNextFailedTurnRole() }
                    .keyboardShortcut("v", modifiers: [.command, .control, .option])
                    .disabled(store.nextFailedTurnRoleTarget == nil)
                // 上一个最近一轮失败的分支：⌃⌥⌘V 跳
                // 过头了 ⌃⌥⌘⇧V 直接退回去，不用绕
                // 一整圈；没有别的分支最近一轮失败时
                // 同样禁用。
                Button("上一个最近一轮失败的分支") { store.jumpToPreviousFailedTurnRole() }
                    .keyboardShortcut("v", modifiers: [.command, .control, .option, .shift])
                    .disabled(store.previousFailedTurnRoleTarget == nil)
                // 下一个子需求分支（Linear 子任务巡视
                // 的思路）：子需求分支散在几个项目里
                // 时，⌃⌥⌘W 挨个落过去巡视，看子
                // PRD 讨论到哪了；没有别的子需求分
                // 支时禁用。
                Button("下一个子需求分支") { store.jumpToNextRequirementRole() }
                    .keyboardShortcut("w", modifiers: [.command, .control, .option])
                    .disabled(store.nextRequirementRoleTarget == nil)
                // 上一个子需求分支：⌃⌥⌘W 跳过头了
                // ⌃⌥⌘⇧W 直接退回去，不用绕一整圈；
                // 没有别的子需求分支时同样禁用。
                Button("上一个子需求分支") { store.jumpToPreviousRequirementRole() }
                    .keyboardShortcut("w", modifiers: [.command, .control, .option, .shift])
                    .disabled(store.previousRequirementRoleTarget == nil)
                // 下一个空对话分支（Slack 空频道清理
                // 巡视的思路）：新建了没开聊、或清过
                // 对话的分支散在几个项目里时，⌃⌥⌘X
                // 挨个落过去巡视，决定开场还是归档
                // 删掉；没有别的空对话分支时禁用。
                Button("下一个空对话分支") { store.jumpToNextEmptyConversationRole() }
                    .keyboardShortcut("x", modifiers: [.command, .control, .option])
                    .disabled(store.nextEmptyConversationRoleTarget == nil)
                // 上一个空对话分支：⌃⌥⌘X 跳过头了
                // ⌃⌥⌘⇧X 直接退回去，不用绕一整圈；
                // 没有别的空对话分支时同样禁用。
                Button("上一个空对话分支") { store.jumpToPreviousEmptyConversationRole() }
                    .keyboardShortcut("x", modifiers: [.command, .control, .option, .shift])
                    .disabled(store.previousEmptyConversationRoleTarget == nil)
                // 下一个开发分支（Linear 按角色巡视的思
                // 路）：开发分支散在几个项目里时，
                // ⌃⌥⌘Y 挨个落过去巡视；没有别的
                // 开发分支时禁用。
                Button("下一个开发分支") { store.jumpToNextDeveloperRole() }
                    .keyboardShortcut("y", modifiers: [.command, .control, .option])
                    .disabled(store.nextDeveloperRoleTarget == nil)
                // 上一个开发分支（Linear 按角色巡视的思
                // 路）：开发分支散在几个项目里时，
                // ⌃⌥⌘⇧Y 挨个落过去巡视；没有别的
                // 开发分支时禁用。
                Button("上一个开发分支") { store.jumpToPreviousDeveloperRole() }
                    .keyboardShortcut("y", modifiers: [.command, .control, .option, .shift])
                    .disabled(store.previousDeveloperRoleTarget == nil)
                // 下一个测试分支（Linear 按角色巡视的思
                // 路）：测试分支散在几个项目里时，
                // ⌃⌥⌘Z 挨个落过去巡视；没有别的
                // 测试分支时禁用。
                Button("下一个测试分支") { store.jumpToNextTesterRole() }
                    .keyboardShortcut("z", modifiers: [.command, .control, .option])
                    .disabled(store.nextTesterRoleTarget == nil)
                // 上一个测试分支（Linear 按角色巡视的思
                // 路）：测试分支散在几个项目里时，
                // ⌃⌥⌘⇧Z 挨个落过去巡视；没有别的
                // 测试分支时禁用。
                Button("上一个测试分支") { store.jumpToPreviousTesterRole() }
                    .keyboardShortcut("z", modifiers: [.command, .control, .option, .shift])
                    .disabled(store.previousTesterRoleTarget == nil)
                // 下一个主业务分支（Linear 按角色巡视的思路，主业务是各项目的派单中枢）：⌃⌥⌘; 挨个落过去巡视；没有别的主业务分支时禁用。
                Button("下一个主业务分支") { store.jumpToNextBusinessRole() }
                    .keyboardShortcut(";", modifiers: [.command, .control, .option])
                    .disabled(store.nextBusinessRoleTarget == nil)
                // 上一个主业务分支（Linear 按角色巡视的思路）：⌃⌥⌘⇧; 挨个落过去巡视；没有别的主业务分支时禁用。
                Button("上一个主业务分支") { store.jumpToPreviousBusinessRole() }
                    .keyboardShortcut(";", modifiers: [.command, .control, .option, .shift])
                    .disabled(store.previousBusinessRoleTarget == nil)
                // 下一个改 Bug 分支（Linear 按角色巡视的思路，改 Bug 是五种角色里最后一个没巡视入口的）：⌃⌥⌘, 挨个落过去巡视；没有别的改 Bug 分支时禁用。
                Button("下一个改 Bug 分支") { store.jumpToNextFixerRole() }
                    .keyboardShortcut(",", modifiers: [.command, .control, .option])
                    .disabled(store.nextFixerRoleTarget == nil)
                // 上一个改 Bug 分支（Linear 按角色巡视的思路）：⌃⌥⌘⇧, 挨个落过去巡视；没有别的改 Bug 分支时禁用。
                Button("上一个改 Bug 分支") { store.jumpToPreviousFixerRole() }
                    .keyboardShortcut(",", modifiers: [.command, .control, .option, .shift])
                    .disabled(store.previousFixerRoleTarget == nil)
                // 下一个 Claude 分支（Slack 按来源巡视的思路，用 Claude 的分支散在几个项目里时挨个落过去确认会话与模型）：⌃⌥⌘. 挨个落过去巡视；没有别的 Claude 分支时禁用。
                Button("下一个 Claude 分支") { store.jumpToNextClaudeRole() }
                    .keyboardShortcut(".", modifiers: [.command, .control, .option])
                    .disabled(store.nextClaudeRoleTarget == nil)
                // 上一个 Claude 分支（Slack 按来源巡视的思路）：⌃⌥⌘⇧. 挨个落过去巡视；没有别的 Claude 分支时禁用。
                Button("上一个 Claude 分支") { store.jumpToPreviousClaudeRole() }
                    .keyboardShortcut(".", modifiers: [.command, .control, .option, .shift])
                    .disabled(store.previousClaudeRoleTarget == nil)
                // 下一个 Codex 分支（Slack 按来源巡视的思路）：⌃⌥⌘/ 挨个落过去巡视；没有别的 Codex 分支时禁用。
                Button("下一个 Codex 分支") { store.jumpToNextCodexRole() }
                    .keyboardShortcut("/", modifiers: [.command, .control, .option])
                    .disabled(store.nextCodexRoleTarget == nil)
                // 上一个 Codex 分支（Slack 按来源巡视的思路）：⌃⌥⌘⇧/ 挨个落过去巡视；没有别的 Codex 分支时禁用。
                Button("上一个 Codex 分支") { store.jumpToPreviousCodexRole() }
                    .keyboardShortcut("/", modifiers: [.command, .control, .option, .shift])
                    .disabled(store.previousCodexRoleTarget == nil)
                // 下一个自配模型分支（Slack 按来源巡视的思路）：⌃⌥⌘' 挨个落过去巡视；没有别的自配模型分支时禁用。
                Button("下一个自配模型分支") { store.jumpToNextCompatibleRole() }
                    .keyboardShortcut("'", modifiers: [.command, .control, .option])
                    .disabled(store.nextCompatibleRoleTarget == nil)
                // 上一个自配模型分支（Slack 按来源巡视的思路）：⌃⌥⌘⇧' 挨个落过去巡视；没有别的自配模型分支时禁用。
                Button("上一个自配模型分支") { store.jumpToPreviousCompatibleRole() }
                    .keyboardShortcut("'", modifiers: [.command, .control, .option, .shift])
                    .disabled(store.previousCompatibleRoleTarget == nil)
                Divider()
                // 后退 / 前进到看过的分支（浏览器 / VS Code 的思路）：
                // 在几个项目、几个分支之间来回跳着看时 ⌘[ 直接退回
                // 刚才那个，⌘] 再前进回来，不用重新翻侧边栏；没有
                // 可退 / 可进的时禁用。
                Button("后退到上一个看过的分支") { store.goBack() }
                    .keyboardShortcut("[", modifiers: .command)
                    .disabled(!store.canGoBack)
                Button("前进到下一个看过的分支") { store.goForward() }
                    .keyboardShortcut("]", modifiers: .command)
                    .disabled(!store.canGoForward)
                // 回到主业务分支（Slack 回到主频道的思路）：在
                // 开发、测试之间看完一圈，⌘⌥0 直接回主业务
                // 接着派单、审回传，不用翻侧边栏找那一行；
                // 已经在主业务时禁用。⌘1–⌘9 是按序号切项目，
                // ⌘⌥0 是回本项目的主业务。
                Button("回到主业务分支") { store.goToBusinessRole() }
                    .keyboardShortcut("0", modifiers: [.command, .option])
                    .disabled(!store.canGoToBusiness)
                Divider()
                // 上下切分支（Slack 上下切频道的思路）：本项目分支
                // 之间来回看时 ⌘⌥↑ / ⌘⌥↓ 按侧边栏顺序循环，不用
                // 每次都去侧边栏点、也不用开 ⌘K 敲字；只有一个
                // 没归档的分支时禁用。
                Button("上一个分支") { store.selectAdjacentRole(step: -1) }
                    .keyboardShortcut(.upArrow, modifiers: [.command, .option])
                    .disabled(!store.canSelectAdjacentRole)
                Button("下一个分支") { store.selectAdjacentRole(step: 1) }
                    .keyboardShortcut(.downArrow, modifiers: [.command, .option])
                    .disabled(!store.canSelectAdjacentRole)
                // 按序号切分支（Slack 频道 / VS Code 标签页序号
                // 快捷键的思路）：本项目分支按侧边栏顺序列前 9
                // 支，⌘⌥1、⌘⌥2 直接跳，当前分支打勾；已归档
                // 的不列，和上下切分支同一口径。
                if !store.switchableRoles.isEmpty {
                    Divider()
                    ForEach(Array(store.switchableRoles.prefix(9).enumerated()), id: \.offset) { index, role in
                        Button { store.selectRole(at: index) } label: {
                            if store.selectedRoleID == role.id {
                                Label(role.name, systemImage: "checkmark")
                            } else {
                                Text(role.name)
                            }
                        }
                        .keyboardShortcut(KeyEquivalent(Character("\(index + 1)")),
                                          modifiers: [.command, .option])
                    }
                }
                Divider()
                Button("上一个项目") { store.selectAdjacentProject(step: -1) }
                    .keyboardShortcut(.leftArrow, modifiers: [.command, .option])
                    .disabled(store.data.projects.count < 2)
                Button("下一个项目") { store.selectAdjacentProject(step: 1) }
                    .keyboardShortcut(.rightArrow, modifiers: [.command, .option])
                    .disabled(store.data.projects.count < 2)
                // 按序号切项目（Slack 工作区 / VS Code 标签页序号快捷键的
                // 思路）：项目排好序后 ⌘1、⌘2 直接跳，不用在项目菜单里
                // 翻；只列前 9 个，当前项目打勾。
                if !store.data.projects.isEmpty {
                    Divider()
                    ForEach(Array(store.data.projects.prefix(9).enumerated()), id: \.offset) { index, project in
                        Button { store.selectProject(at: index) } label: {
                            if store.selectedProjectID == project.id {
                                Label(project.name, systemImage: "checkmark")
                            } else {
                                Text(project.name)
                            }
                        }
                        .keyboardShortcut(KeyEquivalent(Character("\(index + 1)")), modifiers: .command)
                    }
                }
            }
            CommandMenu("显示") {
                // 外观切换（ChatGPT / Linear / VS Code 的外观设置思路）：默认跟随系统，
                // 白天用浅色、晚上切深色，不用去系统设置里改；调色板本来就是深浅两套色。
                Picker("外观", selection: $appearance) {
                    ForEach(AppearancePreference.allCases) { option in
                        Text(option.title).tag(option)
                    }
                }
                .onChange(of: appearance) { _, value in AppearancePreference.save(value) }
                // 循环切换外观（ChatGPT / Linear 外观切换的键盘
                // 入口）：白天浅色、晚上深色来回切时 ⌘⌥D 一档
                // 一档往下走，不用开菜单在三档里点；菜单里写
                // 当前是哪一档。⌘⇧D 是诊断日志，多按一个 ⌥
                // 是外观。
                Button("切换外观（当前：\(appearance.title)）") { appearance = appearance.next }
                    .keyboardShortcut("d", modifiers: [.command, .option])
                Divider()
                // 隐藏/显示左侧边栏（VS Code / Slack 的侧边栏开关）：14 英寸屏幕上
                // 对话区窄了就把侧边栏藏起来专心看对话，⌘K、⌘⌥←/→ 还能切项目；
                // 偏好存在 UserDefaults。
                Button(store.showSidebar ? "隐藏侧边栏" : "显示侧边栏") { store.toggleSidebar() }
                    .keyboardShortcut("b", modifiers: .command)
                // 隐藏/显示右侧交接面板（VS Code / Slack 的面板开关）：14 英寸屏幕上
                // 对话区窄了就把面板藏起来，要审卡时再打开；偏好存在 UserDefaults。
                Button(store.showHandoffPane ? "隐藏交接面板" : "显示交接面板") { store.toggleHandoffPane() }
                    .keyboardShortcut("i", modifiers: [.command, .option])
                    .disabled(store.project == nil)
                // 切换交接面板页签（Linear 页签切换的键盘入口）：
                // 审完待处理想翻记录、或在记录页想回待处理时
                // ⌘⌥H 直接切，不用摸到面板顶部的分段选择；
                // 菜单里写当前是哪一页，面板藏着时先打开再切。
                // 没选项目时禁用。
                Button(store.showHandoffHistory
                       ? "交接面板切到待处理"
                       : "交接面板切到记录") { store.toggleHandoffTab() }
                    .keyboardShortcut("h", modifiers: [.command, .option])
                    .disabled(!store.canToggleHandoffTab)
                // 重置面板宽度（VS Code 重置布局的键盘思路）：
                // 侧边栏和交接面板拖来拖去、对话区被挤窄时
                // ⌘⌥= 一下回到默认宽，不用分别拖两条分隔线
                // 对半天；已经是默认宽时禁用。
                Button("重置侧边栏与交接面板宽度") { store.requestResetPaneWidths() }
                    .keyboardShortcut("=", modifiers: [.command, .option])
                    .disabled(!store.canResetPaneWidths)
                Divider()
                // 轮次完成时发系统通知（Slack / Mail 的后台通知思路）：Dock 跳一下
                // 容易错过，横幅写着哪个分支跑完了、成功还是失败；默认开着，关掉后
                // 连 Dock 提醒也不受影响，只是不再发横幅。
                // 发送键偏好（Slack / Telegram 的发送键设置思路）：默认回车
                // 发送，关掉后回车只换行、⌘+回车发送，写长口令怕误发时用。
                Toggle("回车发送消息", isOn: Binding(
                    get: { store.enterSends },
                    set: { store.setEnterSends($0) }))
                // 切换回车发送（Slack / Telegram 发送键设置的
                // 键盘入口）：写长口令怕误发时 ⌘⌥↩ 切到
                // ⌘+回车发送，写完再按切回来，不用开菜单
                // 找开关；菜单里写当前是哪一档。
                Button(store.enterSends
                       ? "切换发送键（当前：回车发送）"
                       : "切换发送键（当前：⌘+回车发送）") { store.toggleEnterSends() }
                    .keyboardShortcut(.return, modifiers: [.command, .option])
                Toggle("轮次完成时发系统通知", isOn: $turnNotificationsEnabled)
                    .onChange(of: turnNotificationsEnabled) { _, value in
                        TurnNotificationPreference.save(value)
                    }
                // 切换轮次完成通知（Slack 通知开关的键盘入口）：
                // 开着会议、切出去干别的时 ⌘⇧I 直接关掉横幅，
                // 忙完再按打开，不用开“显示”菜单找开关；菜单
                // 里写当前是开是关。⌘⌥I 是交接面板，多按一个
                // ⇧ 是通知。
                Button(turnNotificationsEnabled
                       ? "切换轮次通知（当前：开）"
                       : "切换轮次通知（当前：关）") {
                    turnNotificationsEnabled = TurnNotificationPreference.toggle()
                }
                .keyboardShortcut("i", modifiers: [.command, .shift])
                // 只在失败时发（Slack 只提醒要紧事的思路）：成功轮次多时
                // 横幅一条接一条，真正要人处理的是失败；通知总开关关着
                // 时这一项禁用，免得以为开了就有横幅。
                Toggle("只在失败时发通知", isOn: $turnNotificationsFailureOnly)
                    .onChange(of: turnNotificationsFailureOnly) { _, value in
                        TurnNotificationPreference.saveFailureOnly(value)
                    }
                    .disabled(!turnNotificationsEnabled)
                // 切换只在失败时发通知（Slack 只提醒要紧事的
                // 键盘入口）：成功轮次多时 ⌘⇧Q 切到只报失败，
                // 想盯着每轮结果时再按切回来，不用开“显示”
                // 菜单找开关；菜单里写当前是哪一档，通知总
                // 开关关着时禁用，和上面的开关同一口径。
                Button(turnNotificationsFailureOnly
                       ? "切换失败通知（当前：只在失败时发）"
                       : "切换失败通知（当前：成功失败都发）") {
                    turnNotificationsFailureOnly = TurnNotificationPreference.toggleFailureOnly()
                }
                .keyboardShortcut("q", modifiers: [.command, .shift])
                .disabled(!turnNotificationsEnabled)
            }
            CommandMenu("对话") {
                // 新建对话分支（Raycast / Linear 的键盘建分支）：不用摸到侧边栏
                // 点加号，⌘N 直接开表单；没有项目时禁用。
                Button("新建对话分支…") { store.showNewRole = true }
                    .keyboardShortcut("n", modifiers: .command)
                    .disabled(store.data.projects.isEmpty)
                // 聚焦输入框（Raycast / Linear 的回到输入框）：看完历史、点完
                // 菜单后不用鼠标点回输入框，⌘L 直接把键盘焦点交回去接着打字。
                Button("聚焦输入框") { store.focusComposerRequest += 1 }
                    .keyboardShortcut("l", modifiers: .command)
                    .disabled(store.selectedRoleID == nil)
                // 附件一览（Slack / Linear 的文件浏览快捷键）：本分支
                // 发过的截图和文件集中看，不用摸到对话头的回形针；
                // 没选分支时禁用。
                Button("附件一览…") { store.showAttachments = true }
                    .keyboardShortcut("a", modifiers: [.command, .shift])
                    .disabled(store.selectedRoleID == nil)
                // 跳到对话顶部 / 底部（Slack / Telegram 的翻历史思路）：长对话
                // 翻到底看最新、翻到顶看开头，不用一直滚滚轮。
                Button("跳到对话顶部") { store.scrollConversationTopRequest += 1 }
                    .keyboardShortcut(.upArrow, modifiers: .command)
                    .disabled(store.selectedRoleID == nil)
                Button("跳到对话底部") { store.scrollConversationBottomRequest += 1 }
                    .keyboardShortcut(.downArrow, modifiers: .command)
                    .disabled(store.selectedRoleID == nil)
                // 按天跳转（Slack 按日期跳转的键盘入口）：长对话
                // 跨了好几天时 ⌘⇧[ / ⌘⇧] 一天一天跳到那天
                // 第一条消息，不用开按日期跳转菜单再选哪天；
                // 消息不到两天时禁用。⌘[ / ⌘] 是后退前进到
                // 看过的分支，多按一个 ⇧ 是按天跳。
                Button("跳到上一天的消息") { store.jumpToPreviousDay() }
                    .keyboardShortcut("[", modifiers: [.command, .shift])
                    .disabled(!store.canJumpToAdjacentDay)
                Button("跳到下一天的消息") { store.jumpToNextDay() }
                    .keyboardShortcut("]", modifiers: [.command, .shift])
                    .disabled(!store.canJumpToAdjacentDay)
                // 跳到下一条收藏（Slack 跳到下一条收藏的思路）：只看收藏
                // 筛选会把上下文一起筛掉，⌘⇧J 一条一条跳过去看，最后
                // 一条之后绕回第一条；没有收藏时禁用。
                Button("下一条收藏消息") { store.jumpToNextStarred() }
                    .keyboardShortcut("j", modifiers: [.command, .shift])
                    .disabled(!store.canJumpToNextStarred)
                // 上一条收藏（Slack 上一条收藏、⇧⌘G 上一个匹配的思路）：
                // ⌘⇧J 跳过头了 ⌘⌥⇧J 直接退回去，不用绕一整圈；
                // 没有收藏时同样禁用。
                Button("上一条收藏消息") { store.jumpToPreviousStarred() }
                    .keyboardShortcut("j", modifiers: [.command, .option, .shift])
                    .disabled(!store.canJumpToNextStarred)
                // 跳到下一条自己发的口令（Telegram 跳到下一条自己发的
                // 思路）：复盘自己这一路下过什么口令时 ⌘⇧M 一条一条
                // 跳，不用逐条滚过长回复；没发过口令时禁用。
                Button("下一条自己发的口令") { store.jumpToNextOwn() }
                    .keyboardShortcut("m", modifiers: [.command, .shift])
                    .disabled(!store.canJumpToNextOwn)
                // 上一条自己发的口令（Telegram 上一条自己发的思路）：
                // 复盘时从最近的口令往回翻，不用绕一整圈；
                // 没发过口令时同样禁用。
                Button("上一条自己发的口令") { store.jumpToPreviousOwn() }
                    .keyboardShortcut("m", modifiers: [.command, .option, .shift])
                    .disabled(!store.canJumpToNextOwn)
                // 跳到下一条交接消息（Linear 跳到下一条关联议题的
                // 思路）：派出去、收回来的卡在对话里散着，⌘⇧H 一条
                // 一条跳过去连上下文一起看；没有交接消息时禁用。
                Button("下一条交接消息") { store.jumpToNextHandoff() }
                    .keyboardShortcut("h", modifiers: [.command, .shift])
                    .disabled(!store.canJumpToNextHandoff)
                // 上一条交接消息（Linear 上一条关联议题的思路）：从
                // 最近一次派单/回传往回翻这条链，不用绕一整圈；
                // 没有交接消息时同样禁用。
                Button("上一条交接消息") { store.jumpToPreviousHandoff() }
                    .keyboardShortcut("h", modifiers: [.command, .option, .shift])
                    .disabled(!store.canJumpToNextHandoff)
                // 跳到下一条带附件的消息（Slack 跳到下一条带文件的
                // 思路）：截图和日志散在长对话里，附件一览只列文件、
                // 看不到上下文；⌘⇧E 一条一条跳过去连上下文一起看；
                // 没有带附件的消息时禁用。
                Button("下一条带附件的消息") { store.jumpToNextAttachment() }
                    .keyboardShortcut("e", modifiers: [.command, .shift])
                    .disabled(!store.canJumpToNextAttachment)
                // 上一条带附件的消息（Slack 上一条带文件的思路）：从
                // 最近一张截图/日志往回翻，不用绕一整圈；没有带附件
                // 的消息时同样禁用。
                Button("上一条带附件的消息") { store.jumpToPreviousAttachment() }
                    .keyboardShortcut("e", modifiers: [.command, .option, .shift])
                    .disabled(!store.canJumpToNextAttachment)
                // 跳到下一条已中止的消息（GitHub Actions 跳
                // 到下一条被取消运行的思路）：几轮跑太久手动
                // 停掉后想回头看停在哪，⌘⇧= 一条一条跳过
                // 去连上下文一起看；没有已中止的消息时禁用。
                Button("下一条已中止的消息") { store.jumpToNextCancelled() }
                    .keyboardShortcut("=", modifiers: [.command, .shift])
                    .disabled(!store.canJumpToNextCancelled)
                // 上一条已中止的消息：从最近一次停掉的往回
                // 翻，⌘⇧- 一条一条退，不用绕一整圈；没有
                // 已中止的消息时同样禁用。
                Button("上一条已中止的消息") { store.jumpToPreviousCancelled() }
                    .keyboardShortcut("-", modifiers: [.command, .shift])
                    .disabled(!store.canJumpToNextCancelled)
                Divider()
                // 管理常用口令模板（Raycast Snippets 管理的思路）：模板
                // 以前只能从输入框旁的菜单进管理页，键盘流敲 ⌘⇧L 直接
                // 打开；没选分支时对话视图不在，菜单项跟着禁用。
                Button("管理口令模板…") { store.showTemplates = true }
                    .keyboardShortcut("l", modifiers: [.command, .shift])
                    .disabled(store.selectedRoleID == nil)
                // 复制全部口令模板清单（Raycast Snippets
                // 复制清单的键盘思路）：模板整份贴进文档或
                // 发给同事看时 ⌘⌥⇧. 直接进剪贴板，不用先
                // 开模板管理一条一条抄；菜单里写清几条，
                // 一条模板都没有时禁用。⌘⇧L 是管理模板，
                // ⌘⌥⇧. 是整份抄走。
                Button(store.templateCount > 0
                       ? "复制全部口令模板清单（\(store.templateCount) 条）"
                       : "复制全部口令模板清单") {
                    if let text = store.allTemplatesMarkdown {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut(".", modifiers: [.command, .option, .shift])
                .disabled(store.allTemplatesMarkdown == nil)
                // 导出全部口令模板清单为 Markdown 文件
                // （Raycast Snippets 导出归档的键盘思路）：
                // 模板要存档或发给同事时 ⌘⌥⇧8 直接弹保
                // 存面板整份导走，不用先开模板管理再点导
                // 出；菜单里写清几条，一条模板都没有时禁
                // 用。⌘⌥⇧. 是复制清单，这个键是导出成文
                // 件。
                Button(store.templateCount > 0
                       ? "导出全部口令模板清单为 Markdown 文件（\(store.templateCount) 条）…"
                       : "导出全部口令模板清单为 Markdown 文件…") { exportAllTemplates() }
                .keyboardShortcut("8", modifiers: [.command, .option, .shift])
                .disabled(store.allTemplatesMarkdown == nil)
                // 复制最后一条 AI 回复（ChatGPT 复制回复的键盘入口）：
                // 方案答完想整段贴进文档时 ⌘⇧C 直接进剪贴板，不用
                // 滚到那条回复上找悬停按钮；还没有回复时禁用。
                Button("复制最后一条 AI 回复") {
                    if let text = store.lastAssistantReplyText { copyMessageText(text) }
                }
                .keyboardShortcut("c", modifiers: [.command, .shift])
                .disabled(store.lastAssistantReplyText == nil)
                // 复制最后一条 AI 回复为纯文本（ChatGPT 复制为
                // 纯文本的键盘入口）：回复要贴到不支持 Markdown
                // 的地方时 ⌘⌥Y 直接去掉标记进剪贴板，不用滚到
                // 那条回复上右键；还没有回复时禁用。⌘⇧C 是
                // 复制 Markdown 原文，多按一个 ⌥ 是纯文本。
                Button("复制最后一条 AI 回复为纯文本") {
                    if let text = store.lastAssistantReplyPlainText { copyMessageText(text) }
                }
                .keyboardShortcut("y", modifiers: [.command, .option])
                .disabled(store.lastAssistantReplyPlainText == nil)
                // 复制最后一条自己发的口令（Telegram 复制自己消息
                // 的键盘入口）：刚下的口令想原样贴到别的分支时
                // ⌘⌥⇧C 直接进剪贴板，不用滚上去右键复制；还没
                // 发过口令时禁用。
                Button("复制最后一条自己发的口令") {
                    if let text = store.lastOwnPromptText { copyMessageText(text) }
                }
                .keyboardShortcut("c", modifiers: [.command, .option, .shift])
                .disabled(store.lastOwnPromptText == nil)
                // 收藏最后一条 AI 回复（Slack 星标消息的键盘入口）：
                // 方案答完想星标留着时 ⌘⌥⇧S 直接切换，不用滚到
                // 那条回复上找星标按钮；已经收藏时菜单写取消收藏，
                // 还没有回复时禁用。
                Button(store.lastAssistantReply?.starred == true
                       ? "取消收藏最后一条 AI 回复"
                       : "收藏最后一条 AI 回复") { store.toggleStarLastReply() }
                    .keyboardShortcut("s", modifiers: [.command, .option, .shift])
                    .disabled(store.lastAssistantReply == nil)
                // 收藏最后一条自己发的口令（Slack 星标消息的键盘
                // 入口）：刚下的口令想星标留着复盘时 ⌘⌥F 直接
                // 切换，不用滚上去找那条消息的星标按钮；已经
                // 收藏时菜单写取消收藏，还没发过口令时禁用。
                Button(store.lastOwnPrompt?.starred == true
                       ? "取消收藏最后一条自己发的口令"
                       : "收藏最后一条自己发的口令") { store.toggleStarLastPrompt() }
                    .keyboardShortcut("f", modifiers: [.command, .option])
                    .disabled(store.lastOwnPrompt == nil)
                // 引用最后一条 AI 回复（Slack / ChatGPT 引用回复的
                // 键盘入口）：接着上一条回复往下问时 ⌘⌥⇧Q 把引用
                // 块插进输入框，不用滚到那条回复上点引用按钮；
                // 还没有回复时禁用。
                Button("引用最后一条 AI 回复") { store.quoteLastReplyRequest += 1 }
                    .keyboardShortcut("q", modifiers: [.command, .option, .shift])
                    .disabled(store.lastAssistantReply == nil)
                // 引用最后一条自己发的口令（Slack / ChatGPT 引用
                // 消息的键盘入口）：接着自己刚下的口令补一句时
                // ⌘⌥Q 把引用块插进输入框，不用滚上去点那条
                // 消息的引用按钮；还没发过口令时禁用。
                Button("引用最后一条自己发的口令") { store.requestQuoteLastPrompt() }
                    .keyboardShortcut("q", modifiers: [.command, .option])
                    .disabled(store.lastOwnPrompt == nil)
                // 编辑最后一条自己发的口令（Slack / ChatGPT 改
                // 口令的键盘入口）：口令里有个错别字或想换个
                // 说法时 ⌘⌥L 把原文填回输入框改几个字就能
                // 发，不用滚上去右键；带附件或没发过口令时
                // 禁用。填回会覆盖现有草稿。
                Button("编辑最后一条自己发的口令") { store.requestEditLastPrompt() }
                    .keyboardShortcut("l", modifiers: [.command, .option])
                    .disabled(!store.canEditLastPrompt)
                // 存最后一条口令为常用口令（Raycast Snippets 从
                // 现成文本存的键盘入口）：这句口令以后还要反复
                // 发时 ⌘⌥K 直接存成模板，不用滚上去右键；
                // 已经存过或只剩引用块时禁用。
                Button("把最后一条口令存为常用口令") { store.saveLastPromptAsTemplate() }
                    .keyboardShortcut("k", modifiers: [.command, .option])
                    .disabled(!store.canSaveLastPromptAsTemplate)
                // 导出当前对话为 Markdown（ChatGPT / Slack 导出对话
                // 的键盘入口）：整份对话存文件归档不用摸到对话头的
                // 导出菜单；没选分支时禁用。
                Button("导出对话为 Markdown…") { store.exportConversationRequest += 1 }
                    .keyboardShortcut("x", modifiers: [.command, .shift])
                    .disabled(store.selectedRoleID == nil)
                // 导出当前对话为 PDF（Notion / ChatGPT 导出 PDF
                // 的键盘入口）：整份对话要发给别人看或归档成
                // 定版时 ⌘⌥⇧Y 直接弹保存面板，不用摸到对话头
                // 的导出菜单再选格式；没选分支时禁用。⌘⇧X
                // 是导出 Markdown，多按一个 ⌥ 是 PDF。
                Button("导出对话为 PDF…") { store.requestExportConversationPDF() }
                    .keyboardShortcut("y", modifiers: [.command, .option, .shift])
                    .disabled(store.selectedRoleID == nil)
                // 导出当前对话为 HTML（Notion / ChatGPT 导出
                // 网页版的键盘入口）：整份对话要发给没装
                // DevRelay 的人、浏览器双击就能看时 ⌘⇧W
                // 直接弹保存面板，不用摸到对话头的导出菜单
                // 再选格式；没选分支时禁用。⌘⇧X 是导出
                // Markdown，⌘⇧W 是网页版 HTML。
                Button("导出对话为 HTML…") { store.requestExportConversationHTML() }
                    .keyboardShortcut("w", modifiers: [.command, .shift])
                    .disabled(store.selectedRoleID == nil)
                // 导出当前对话为纯文本（Slack / Telegram 导出
                // 聊天记录的键盘入口）：整份对话要贴进工单、
                // 邮件这类不认 Markdown 的地方时 ⌘⇧V 直接
                // 弹保存面板，不用摸到对话头的导出菜单再选
                // 格式；没选分支时禁用。⌘⇧X 是导出
                // Markdown，⌘⇧V 是去掉标记的纯文本。
                Button("导出对话为纯文本…") { store.requestExportConversationPlainText() }
                    .keyboardShortcut("v", modifiers: [.command, .shift])
                    .disabled(store.selectedRoleID == nil)
                // 导出当前对话为 JSON（ChatGPT / Linear 导出
                // 结构化数据的键盘入口）：整份对话要喂给脚本
                // 或别的工具处理时 ⌘⇧K 直接弹保存面板，不用
                // 摸到对话头的导出菜单再选格式；没选分支时
                // 禁用。导出五档到此都有键。
                Button("导出对话为 JSON…") { store.requestExportConversationJSON() }
                    .keyboardShortcut("k", modifiers: [.command, .shift])
                    .disabled(store.selectedRoleID == nil)
                // 导出全部交接记录（Linear / GitHub 导出的
                // 键盘入口）：汇报或归档时 ⌘⇧O 直接弹保存
                // 面板，不用先打开交接面板再点导出菜单，
                // 面板藏着时也能导；菜单里写清几张，一张
                // 都没有时禁用。
                Button(store.handoffRecordCount > 0
                       ? "导出全部交接记录（\(store.handoffRecordCount) 张）…"
                       : "导出全部交接记录…") { store.requestExportHandoffRecords() }
                    .keyboardShortcut("o", modifiers: [.command, .shift])
                    .disabled(store.handoffRecordCount == 0)
                // 复制当前项目交接记录（Linear / GitHub 导
                // 出的键盘思路）：整份交接记录贴进周报时
                // ⌘⌥⇧[ 直接进剪贴板，不用先导出成文件再打
                // 开抄；菜单里写清几张，一张卡都没有时禁
                // 用。⌘⇧O 是导出成文件，⌘⌥⇧[ 是直接抄走。
                Button(store.handoffRecordCount > 0
                       ? "复制当前项目交接记录（\(store.handoffRecordCount) 张）"
                       : "复制当前项目交接记录") {
                    if let text = store.currentProjectHandoffMarkdown {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("[", modifiers: [.command, .option, .shift])
                .disabled(store.currentProjectHandoffMarkdown == nil)
                // 复制全部项目交接记录（Linear / GitHub 导
                // 出的键盘思路）：周报里一口气写几个项目
                // 各自派过什么时 ⌃⌘H 直接进剪贴板，一个
                // 项目一段，不用逐个切项目复制；菜单里写
                // 清几张，一张卡都没有时禁用。⌘⌥⇧[ 是当
                // 前项目，这个键是全部项目；H 记交接
                // （Handoff）。
                Button(store.allProjectsHandoffCount > 0
                       ? "复制全部项目交接记录（\(store.allProjectsHandoffCount) 张）"
                       : "复制全部项目交接记录") {
                    if let text = store.allProjectsHandoffMarkdown {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("h", modifiers: [.command, .control])
                .disabled(store.allProjectsHandoffMarkdown == nil)
                // 导出全部项目交接记录为 Markdown 文件
                // （Linear / GitHub 导出归档的键盘思路）：
                // 几个项目各自派过什么整份存档或发给别
                // 人时 ⌃⌘⇧H 直接弹保存面板导走，一个项
                // 目一段，不用先复制再粘到文档里；菜单
                // 里写清几张，一张卡都没有时禁用。⌃⌘H
                // 是复制记录，多按一个 ⇧ 是导出成文件。
                Button(store.allProjectsHandoffCount > 0
                       ? "导出全部项目交接记录为 Markdown 文件（\(store.allProjectsHandoffCount) 张）…"
                       : "导出全部项目交接记录为 Markdown 文件…") { exportAllHandoffRecords() }
                .keyboardShortcut("h", modifiers: [.command, .control, .shift])
                .disabled(store.allProjectsHandoffMarkdown == nil)
                // 复制当前分支交接记录（Linear / GitHub 导
                // 出的键盘思路）：只想把这一支派过什么、
                // 收到什么贴进周报时 ⌃⌘C 直接进剪贴板，
                // 不用复制整份项目记录再删别的分支的卡；
                // 菜单里写清几张，一张有关的卡都没有时禁
                // 用。⌘⌥⇧[ 是当前项目，这个键是当前分
                // 支；C 记卡片（Card）。
                Button(store.currentRoleHandoffCount > 0
                       ? "复制当前分支交接记录（\(store.currentRoleHandoffCount) 张）"
                       : "复制当前分支交接记录") {
                    if let text = store.currentRoleHandoffMarkdown {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("c", modifiers: [.command, .control])
                .disabled(store.currentRoleHandoffMarkdown == nil)
                // 导出当前分支交接记录为 Markdown 文件
                // （Linear / GitHub 导出归档的键盘思路）：
                // 这一支派过什么、收到什么整份存档或发给
                // 别人时 ⌃⌘⇧C 直接弹保存面板导走，不用
                // 先复制再粘到文档里；菜单里写清几张，一
                // 张有关的卡都没有时禁用。⌃⌘C 是复制记
                // 录，多按一个 ⇧ 是导出成文件。
                Button(store.currentRoleHandoffCount > 0
                       ? "导出当前分支交接记录为 Markdown 文件（\(store.currentRoleHandoffCount) 张）…"
                       : "导出当前分支交接记录为 Markdown 文件…") { exportCurrentRoleHandoffRecords() }
                .keyboardShortcut("c", modifiers: [.command, .control, .shift])
                .disabled(store.currentRoleHandoffMarkdown == nil)
                // 清理已完成交接卡（Linear 清理已完成议题的键盘
                // 入口）：已回传和已撤销的卡攒多了记录越来越长，
                // ⌘⌥Z 直接弹确认框一次清掉，菜单里写清几张；
                // 一张已完成的都没有时禁用。确认后才清，不
                // 直接删，待处理和等待回传的不动。
                Button(store.finishedCardCount > 0
                       ? "清理已完成交接卡（\(store.finishedCardCount) 张）…"
                       : "清理已完成交接卡…") { store.requestClearFinishedCards() }
                    .keyboardShortcut("z", modifiers: [.command, .option])
                    .disabled(store.finishedCardCount == 0)
                // 保存最后一条 AI 回复为文件（ChatGPT / Notion 把
                // 回复带走的键盘入口）：整段方案想留一份到项目
                // 文档里时 ⌘⌥X 直接弹保存面板，不用滚到那条
                // 回复上右键；还没有回复时禁用。
                Button("保存最后一条 AI 回复为文件…") { store.requestSaveLastReply() }
                    .keyboardShortcut("x", modifiers: [.command, .option])
                    .disabled(store.lastAssistantReply == nil)
                // 只看收藏（Slack 星标筛选的键盘入口）：长对话里
                // 只想看星标过的要点时 ⌘⌥⇧F 直接切换，不用摸到
                // 对话头的星标按钮；⌘⇧F 是全局搜索，多按一个
                // ⌥ 是本对话的收藏筛选。没选分支时禁用。
                Button("只看收藏的消息") { store.requestToggleStarredOnly() }
                    .keyboardShortcut("f", modifiers: [.command, .option, .shift])
                    .disabled(!store.canToggleStarredOnly)
                // 按发言人筛选循环（Slack 筛选循环的键盘入口）：
                // 全部、我的、AI 回复、交接一档一档往下切，
                // 不用开对话头的筛选菜单；没选分支时禁用。
                Button("切换发言人筛选") { store.requestCycleSpeakerFilter() }
                    .keyboardShortcut("v", modifiers: [.command, .option, .shift])
                    .disabled(!store.canCycleSpeakerFilter)
                // 展开全部长消息（ChatGPT 展开全部的键盘入口）：
                // 翻旧对话复盘时一次全展开、再按收回，不用摸到
                // 对话头按钮；没有长消息时禁用。
                Button("展开/收起全部长消息") { store.requestToggleExpandLongMessages() }
                    .keyboardShortcut("l", modifiers: [.command, .option, .shift])
                    .disabled(!store.canExpandLongMessages)
                // 折起全部旧日子（Notion 折叠分区的键盘入口）：
                // 长对话跨了好几天时一次全折起来只留今天，再按
                // 全展开；只有今天一天时禁用。
                Button("折起/展开全部旧日子") { store.requestToggleCollapseOldDays() }
                    .keyboardShortcut("d", modifiers: [.command, .option, .shift])
                    .disabled(!store.canCollapseOldDays)
                // 复制当前对话全文（ChatGPT 复制对话的键盘
                // 入口）：整段贴进周报或复盘时直接进剪贴板，
                // 不用摸到对话头的复制按钮；没有消息时禁用。
                Button("复制当前对话全文") { store.requestCopyConversation() }
                    .keyboardShortcut("w", modifiers: [.command, .option, .shift])
                    .disabled(!store.canCopyConversation)
                // 添加附件（Slack / ChatGPT 添加附件的键盘入口）：
                // 截图和日志贴进任务卡是每天的事，⌘⌥⇧B 直接弹
                // 文件选择面板，不用摸到输入框旁的回形针；草稿
                // 附件满 8 个或没选分支时禁用。
                Button("添加附件…") { store.requestAddAttachment() }
                    .keyboardShortcut("b", modifiers: [.command, .option, .shift])
                    .disabled(!store.canAddAttachment)
                // 预览输入框 Markdown（GitHub 评论框预览的键盘
                // 入口）：口令里的代码块和列表发出前 ⌘⌥V 看
                // 一眼渲染效果，再按回到编辑；没选分支或已
                // 归档时禁用。
                Button("预览/编辑输入框 Markdown") { store.requestToggleComposerPreview() }
                    .keyboardShortcut("v", modifiers: [.command, .option])
                    .disabled(!store.canToggleComposerPreview)
                // 移除全部草稿附件（Slack 清空待发附件的键盘
                // 入口）：贴了多张截图又都不想要时 ⌘⌥⇧⌫
                // 一次清掉，菜单里写清几张；没有草稿附件时
                // 禁用。
                Button(store.draftAttachmentCount > 0
                       ? "移除全部草稿附件（\(store.draftAttachmentCount) 张）"
                       : "移除全部草稿附件") { store.requestClearDraftAttachments() }
                    .keyboardShortcut(.delete, modifiers: [.command, .option, .shift])
                    .disabled(!store.canClearDraftAttachments)
                // 清空当前草稿（Slack 丢弃草稿的键盘入口）：
                // 口令写了一半发现方向不对时 ⌘⌥⇧; 一次清
                // 掉输入框，不用点进去全选删除；草稿附件和
                // 排队消息不受影响，没有草稿时禁用。⌘⌥;
                // 是复制全部排队消息，多按一个 ⇧ 是清空
                // 草稿。
                Button("清空当前草稿") { store.requestClearCurrentDraft() }
                    .keyboardShortcut(";", modifiers: [.command, .option, .shift])
                    .disabled(!store.canClearCurrentDraft)
                // 清空排队消息（Slack / Telegram 撤回排队消息
                // 的键盘入口）：排了几句发现方向不对时
                // ⌘⌥⇧K 一次全撤回，菜单里写清几条；没有
                // 排队时禁用。
                Button(store.currentQueuedCount > 0
                       ? "撤回全部排队消息（\(store.currentQueuedCount) 条）…"
                       : "撤回全部排队消息…") { store.clearQueueRequest += 1 }
                    .keyboardShortcut("k", modifiers: [.command, .option, .shift])
                    .disabled(!store.canClearQueue)
                // 复制全部排队消息（Slack 复制待发队列的键盘
                // 入口）：排了几句想留一份到别处、或清队列前
                // 先备份时 ⌘⌥; 一次抄走，一行一条按发送
                // 顺序，菜单里写清几条；没排队或排的全是纯
                // 附件时禁用。复制没有已复制反馈，和其它
                // 复制项同一口径。
                Button(store.currentQueuedCount > 0
                       ? "复制全部排队消息（\(store.currentQueuedCount) 条）"
                       : "复制全部排队消息") {
                    if let text = store.currentQueuedText { copyMessageText(text) }
                }
                    .keyboardShortcut(";", modifiers: [.command, .option])
                    .disabled(store.currentQueuedText == nil)
                // 刷新当前分支会话（VS Code 刷新视图的键盘
                // 入口）：在终端里接着这个会话聊了几句时
                // ⌘⌥R 重新读一遍原生历史，不用摸到对话头
                // 的刷新按钮；没绑原生会话或正在执行时禁用。
                Button("刷新当前分支会话") { store.requestRefreshSession() }
                    .keyboardShortcut("r", modifiers: [.command, .option])
                    .disabled(!store.canRefreshSession)
                // 选择当前分支已有会话（VS Code 切换会话的键盘
                // 入口）：在终端里新开的 Codex / Claude 会话想
                // 接到这一支上时 ⌘⌥/ 直接弹选择器，选完直接
                // 落盘，不用先进分支设置再点“选择会话…”；
                // 自配模型、已归档或正在执行时禁用。
                Button("选择当前分支已有会话…") { store.requestSessionPicker() }
                    .keyboardShortcut("/", modifiers: [.command, .option])
                    .disabled(!store.canOpenSessionPicker)
                // 解除当前分支会话绑定（VS Code 断开会话的键盘
                // 入口）：绑错会话、或会话在 CLI 里删了时
                // ⌘⌥\\ 直接解掉，不用先进会话选择器再点
                // “解除绑定”；没绑会话或正在执行时禁用。
                Button("解除当前分支会话绑定") { store.unbindCurrentSession() }
                    .keyboardShortcut("\\", modifiers: [.command, .option])
                    .disabled(!store.canUnbindCurrentSession)
                Divider()
                // 置顶当前分支（Slack 钉选频道的键盘入口）：正在看
                // 的这支想钉到侧边栏前面时 ⌘⌥⇧T 直接切换，不用回
                // 侧边栏右键找；已经置顶时菜单写取消置顶，没选
                // 分支或当前是已归档分支时禁用。
                Button(store.role?.pinned == true ? "取消置顶当前分支" : "置顶当前分支") {
                    store.togglePinCurrentRole()
                }
                .keyboardShortcut("t", modifiers: [.command, .option, .shift])
                .disabled(store.role == nil || store.role?.archived == true)
                // 当前分支上移 / 下移（Linear / Slack 侧边栏排序
                // 的键盘入口）：顺序决定侧边栏列法、上下切换和
                // 序号走法，⌘⇧↑ / ⌘⇧↓ 直接挪一位，不用拖拽；
                // 只在同组内挪，已经在同组最前 / 最后时对应
                // 菜单项禁用。⌘⌥↑/↓ 是上下切分支，多按一个
                // ⇧ 是挪当前分支本身。
                Button("当前分支上移") { store.moveCurrentRole(offset: -1) }
                    .keyboardShortcut(.upArrow, modifiers: [.command, .shift])
                    .disabled(!store.canMoveCurrentRole(offset: -1))
                Button("当前分支下移") { store.moveCurrentRole(offset: 1) }
                    .keyboardShortcut(.downArrow, modifiers: [.command, .shift])
                    .disabled(!store.canMoveCurrentRole(offset: 1))
                // 本项目全部标为已读（Slack 全部标为已读的键盘
                // 入口）：回来一看好几个分支都有未读角标时
                // ⌘⌥⇧R 一次清掉，菜单里写清几条；没有未读时
                // 禁用。只清本项目，别的项目的提醒留着。
                Button(store.currentProjectUnreadCount > 0
                       ? "本项目全部标为已读（\(store.currentProjectUnreadCount) 条）"
                       : "本项目全部标为已读") { store.markAllRead() }
                    .keyboardShortcut("r", modifiers: [.command, .option, .shift])
                    .disabled(store.currentProjectUnreadCount == 0)
                // 全部项目全部标为已读（Slack / Telegram 跨
                // 工作区清未读的键盘入口）：几个项目都有未读
                // 角标、又都看过了时 ⌘⇧Y 一次清掉全部项目
                // 的，菜单里写清几条；没有未读时禁用。
                // ⌘⌥⇧R 只清本项目，⌘⇧Y 清全部项目。
                Button(store.totalUnreadCount > 0
                       ? "全部项目全部标为已读（\(store.totalUnreadCount) 条）"
                       : "全部项目全部标为已读") { store.markAllProjectsRead() }
                    .keyboardShortcut("y", modifiers: [.command, .shift])
                    .disabled(store.totalUnreadCount == 0)
                // 复制当前分支（VS Code 复制文件的键盘思路）：
                // 照着这支的配置再开一支时 ⌘⌥⇧N 直接复制并落
                // 到副本上；主业务、已归档、正在执行的禁用，
                // 和侧边栏右键同一口径。
                Button("复制当前分支") { store.duplicateCurrentRole() }
                    .keyboardShortcut("n", modifiers: [.command, .option, .shift])
                    .disabled(!store.canDuplicateCurrentRole)
                // 归档 / 恢复当前分支（Linear 归档任务的键盘
                // 思路）：这支做完了 ⌘⌥⇧A 直接收起来，归档错
                // 了再按一次恢复；已经归档时菜单写恢复当前
                // 分支，主业务和正在执行的禁用。
                Button(store.role?.archived == true ? "恢复当前分支" : "归档当前分支") {
                    store.toggleArchiveCurrentRole()
                }
                .keyboardShortcut("a", modifiers: [.command, .option, .shift])
                .disabled(!store.canToggleArchiveCurrentRole)
                // 打开当前分支设置（VS Code 打开当前文件设置的
                // 键盘思路）：改模型、提示词、备注时 ⌘⌥, 直接
                // 弹表单，不用回侧边栏右键找；没选分支时禁用。
                // ⌘, 是模型设置，多按一个 ⌥ 是这一支的设置。
                Button("当前分支设置…") { store.requestRoleSettings() }
                    .keyboardShortcut(",", modifiers: [.command, .option])
                    .disabled(store.role == nil)
                // 清空当前对话（Slack / Telegram 清空记录的
                // 键盘入口）：对话太长想从头开始时 ⌘⌥⇧Z
                // 直接弹确认框（写清条数与收藏数、可保留
                // 收藏），不用先进分支设置找；菜单里写清
                // 几条，没消息或正在执行时禁用。确认后才
                // 清，不直接删。
                Button(store.canClearCurrentConversation
                       ? "清空当前对话（\(store.role?.messages.count ?? 0) 条）…"
                       : "清空当前对话…") { store.requestClearCurrentConversation() }
                    .keyboardShortcut("z", modifiers: [.command, .option, .shift])
                    .disabled(!store.canClearCurrentConversation)
                // 清空当前分支轮次记录（Linear 清空统计的键盘
                // 入口）：换了模型想从干净基线重新算耗时时
                // ⌘⇧0 直接弹确认框，不用先进分支设置找；
                // 统计和最近记录都已经是空的时禁用。确认后
                // 才清，之后跑的新轮次照常记。
                Button("清空当前分支轮次记录…") { store.requestClearCurrentTurnHistory() }
                    .keyboardShortcut("0", modifiers: [.command, .shift])
                    .disabled(!store.canClearCurrentTurnHistory)
                // 删除当前分支（Slack / Linear 删除频道的键盘
                // 入口）：子需求讨论完、临时分支用完了 ⌘⇧⌫
                // 直接弹确认框（写清条数），不用回侧边栏右键
                // 找、也不用先进分支设置；菜单里写清几条，
                // 主业务、正在执行或有交接发送中时禁用。
                // 确认后才删，不直接删。
                Button(store.canDeleteCurrentRole
                       ? "删除当前分支（\(store.role?.messages.count ?? 0) 条）…"
                       : "删除当前分支…") { store.requestDeleteCurrentRole() }
                    .keyboardShortcut(.delete, modifiers: [.command, .shift])
                    .disabled(!store.canDeleteCurrentRole)
                // 复制当前分支名（Finder / VS Code 复制名称的键盘
                // 思路）：写文档、汇报里提这个分支时 ⌘⌥B 直接进
                // 剪贴板，不用回侧边栏右键找；没选分支时禁用。
                // ⌘B 是隐藏/显示侧边栏，多按一个 ⌥ 是分支名。
                Button("复制当前分支名") {
                    if let name = store.currentRoleName {
                        _ = copyMessageText(name)
                    }
                }
                .keyboardShortcut("b", modifiers: [.command, .option])
                .disabled(store.currentRoleName == nil)
                // 复制当前分支配置（VS Code 复制设置的键盘思路）：
                // 同配置要在别的项目里再建一条时 ⌘⌥C 整段进
                // 剪贴板，不用回侧边栏右键找；没选分支时禁用。
                Button("复制当前分支配置") {
                    if let text = store.currentRoleConfigText() {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("c", modifiers: [.command, .option])
                .disabled(store.role == nil)
                // 导出当前分支配置为文件（VS Code 导出设置的
                // 键盘入口）：配置要留档、发给别人照着建分支
                // 时 ⌘⌥` 直接弹保存面板，不用先进分支设置
                // 点“导出配置…”；没选分支时禁用。⌘⌥C 是
                // 复制配置进剪贴板，这个是存成文件。
                Button("导出当前分支配置…") { store.requestExportCurrentRoleConfig() }
                    .keyboardShortcut("`", modifiers: [.command, .option])
                    .disabled(store.role == nil)
                // 复制当前分支角色提示词（VS Code 复制设置
                // 的键盘思路）：只想把这一支的提示词贴到别
                // 的分支或文档里时 ⌘⌥⇧` 直接进剪贴板，不
                // 用先进分支设置点“复制提示词”；没选分支
                // 或提示词只有空白时禁用。⌘⌥` 是导出整份
                // 配置，多按一个 ⇧ 是只抄提示词。
                Button("复制当前分支角色提示词") {
                    if let text = store.currentRolePromptText {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("`", modifiers: [.command, .option, .shift])
                .disabled(store.currentRolePromptText == nil)
                // 复制当前分支会话 ID（VS Code 复制会话标识的
                // 键盘思路）：去终端里按 ID 恢复会话时 ⌘⌥S
                // 直接进剪贴板，不用回侧边栏右键找；还没绑
                // 会话时禁用。
                Button("复制当前分支会话 ID") {
                    if let sessionID = store.currentRoleSessionID {
                        _ = copyMessageText(sessionID)
                    }
                }
                .keyboardShortcut("s", modifiers: [.command, .option])
                .disabled(store.currentRoleSessionID == nil)
                // 标当前分支未读（Slack 标为未读的键盘入口）：
                // 看完回复想留着提醒自己回头处理时 ⌘⌥U 把
                // 最后一条重新标成未读，不用回侧边栏右键找；
                // 一条消息都没有或本来就有未读时禁用。
                Button("把当前分支标为未读") { store.markCurrentUnread() }
                    .keyboardShortcut("u", modifiers: [.command, .option])
                    .disabled(!store.canMarkCurrentUnread)
                // 标当前分支已读（Slack 标为已读的键盘入口）：
                // 看完了想把角标清掉、又不想切走再切回来时
                // ⌘⌥⇧I 直接清，只清这一支；菜单里写清几条
                // 未读，没有未读时禁用。
                Button(store.canMarkCurrentRead
                       ? "把当前分支标为已读（\(store.role?.unreadCount ?? 0) 条）"
                       : "把当前分支标为已读") { store.markCurrentRead() }
                    .keyboardShortcut("i", modifiers: [.command, .option, .shift])
                    .disabled(!store.canMarkCurrentRead)
                // 跳到第一条未读（Slack / Telegram 回到未读的
                // 键盘入口）：往下看完或上翻看上下文之后想再
                // 回到未读开头时 ⌘⌥J 直接滚回去，不用逐条
                // 往回滚；菜单里写清几条未读，没有可跳的时
                // 禁用。
                Button(store.unreadDividerCount > 0
                       ? "跳到第一条未读消息（\(store.unreadDividerCount) 条）"
                       : "跳到第一条未读消息") { store.jumpToFirstUnread() }
                    .keyboardShortcut("j", modifiers: [.command, .option])
                    .disabled(!store.canJumpToFirstUnread)
                // 复制当前分支备注（Notion 复制页面说明的键盘
                // 思路）：备注里写着这个分支负责什么，贴进
                // 汇报时 ⌘⌥A 直接进剪贴板，不用回侧边栏
                // 右键找；没写备注时禁用。⌘⇧A 是附件一览，
                // 多按一个 ⌥ 是分支备注。
                Button("复制当前分支备注") {
                    if let note = store.currentRoleNote {
                        _ = copyMessageText(note)
                    }
                }
                .keyboardShortcut("a", modifiers: [.command, .option])
                .disabled(store.currentRoleNote == nil)
                // 复制当前分支模型名（VS Code 复制模型标识的
                // 键盘思路）：汇报里写这一支用的什么模型时
                // ⌘⇧B 直接进剪贴板，不用回侧边栏右键找；
                // 模型为空时禁用。⌘⌥M 是切换到下一个模型，
                // ⌘⇧B 直接复制当前这个。
                Button("复制当前分支模型名") {
                    if let model = store.currentRoleModelName {
                        _ = copyMessageText(model)
                    }
                }
                .keyboardShortcut("b", modifiers: [.command, .shift])
                .disabled(store.currentRoleModelName == nil)
                // 复制当前分支对话概览（Linear / GitHub 统计
                // 行的键盘思路）：汇报里写这一支多少条消息、
                // 多少个附件时 ⌘⌥' 直接进剪贴板，不用先进
                // 分支设置点；一条消息都没有时禁用。菜单点完
                // 即关、没有已复制反馈，和复制模型名同一
                // 口径。
                Button("复制当前分支对话概览") {
                    if let overview = store.currentRoleOverviewText {
                        _ = copyMessageText(overview)
                    }
                }
                .keyboardShortcut("'", modifiers: [.command, .option])
                .disabled(store.currentRoleOverviewText == nil)
                // 复制当前分支轮次耗时（GitHub Actions 运行
                // 耗时复制的键盘思路）：汇报里写这一支跑了
                // 几轮、平均多久时 ⌘⌥⇧= 直接进剪贴板，不
                // 用先进分支设置右键复制；还没跑完过一轮时
                // 禁用。⌘⌥= 是重置面板宽度，多按一个 ⇧ 是
                // 复制耗时。
                Button("复制当前分支轮次耗时") {
                    if let text = store.currentRoleTurnStatsText {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("=", modifiers: [.command, .option, .shift])
                .disabled(store.currentRoleTurnStatsText == nil)
                // 复制当前项目轮次耗时（GitHub Actions 运
                // 行耗时按项目汇总的键盘思路）：汇报里写
                // 这个项目各支跑了几轮、平均多久时 ⌃⌘W
                // 直接进剪贴板，一支一行，不用逐支切过
                // 去进分支设置右键复制；一支都没跑完过
                // 一轮时禁用。⌘⌥⇧= 是当前分支，这个键
                // 是整个项目；W 记耗时（Wait）。
                Button("复制当前项目轮次耗时") {
                    if let text = store.currentProjectTurnStatsText {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("w", modifiers: [.command, .control])
                .disabled(store.currentProjectTurnStatsText == nil)
                // 导出当前项目轮次耗时为 Markdown 文件
                // （GitHub Actions 运行耗时按项目导出归档
                // 的键盘思路）：这个项目各支跑了几轮、平
                // 均多久整份存档或发给别人时 ⌃⌘⇧W 直
                // 接弹保存面板导走，一支一行，不用先复制
                // 再粘到文档里；一支都没跑完过一轮时禁
                // 用。⌃⌘W 是复制耗时，多按一个 ⇧ 是导
                // 出成文件。
                Button("导出当前项目轮次耗时为 Markdown 文件…") { exportProjectTurnStats() }
                .keyboardShortcut("w", modifiers: [.command, .control, .shift])
                .disabled(store.currentProjectTurnStatsText == nil)
                // 复制全部项目轮次耗时（GitHub Actions 运
                // 行耗时跨仓库汇总的键盘思路）：周报里一
                // 口气写几个项目各支跑了几轮、平均多久时
                // ⌃⌘Y 直接进剪贴板，一个项目一段，不用
                // 逐个切项目复制；菜单里写清几支，一支都
                // 没跑完过一轮时禁用。⌃⌘W 是当前项目，
                // 这个键是全部项目。
                Button(store.allProjectsTurnStatsCount > 0
                       ? "复制全部项目轮次耗时（\(store.allProjectsTurnStatsCount) 支）"
                       : "复制全部项目轮次耗时") {
                    if let text = store.allProjectsTurnStatsText {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("y", modifiers: [.command, .control])
                .disabled(store.allProjectsTurnStatsText == nil)
                // 导出全部项目轮次耗时为 Markdown 文件
                // （GitHub Actions 运行耗时跨仓库导出归档
                // 的键盘思路）：几个项目各支跑了几轮、平
                // 均多久整份存档或发给别人时 ⌃⌘⇧Y 直
                // 接弹保存面板导走，一个项目一段，不用先
                // 复制再粘到文档里；菜单里写清几支，一支
                // 都没跑完过一轮时禁用。⌃⌘Y 是复制耗
                // 时，多按一个 ⇧ 是导出成文件。
                Button(store.allProjectsTurnStatsCount > 0
                       ? "导出全部项目轮次耗时为 Markdown 文件（\(store.allProjectsTurnStatsCount) 支）…"
                       : "导出全部项目轮次耗时为 Markdown 文件…") { exportAllTurnStats() }
                .keyboardShortcut("y", modifiers: [.command, .control, .shift])
                .disabled(store.allProjectsTurnStatsText == nil)
                // 复制全部最近轮次记录（GitHub Actions 运行
                // 列表复制的键盘思路）：这一支最近稳不稳要
                // 整份贴进汇报时 ⌘⌥⇧- 直接进剪贴板，不用
                // 先进分支设置点“复制全部”；菜单里写清几
                // 条，一条记录都没有时禁用。⌘⌥- 是切换到
                // 上一个模型，多按一个 ⇧ 是复制最近轮次。
                Button(store.currentRoleRecentTurnCount > 0
                       ? "复制全部最近轮次记录（\(store.currentRoleRecentTurnCount) 条）"
                       : "复制全部最近轮次记录") {
                    if let text = store.currentRoleRecentTurnsText {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("-", modifiers: [.command, .option, .shift])
                .disabled(store.currentRoleRecentTurnsText == nil)
                // 导出当前分支最近轮次记录为 Markdown 文件
                // （GitHub Actions 运行列表导出归档的键盘
                // 思路）：这一支最近稳不稳整份存档或发给
                // 别人时 ⌃⌘T 直接弹保存面板导走，不用先
                // 复制再粘到文档里；菜单里写清几条，一条
                // 记录都没有时禁用。⌘⌥⇧- 是复制记录，这
                // 个键是导出成文件；T 记轮次（Turn）。
                Button(store.currentRoleRecentTurnCount > 0
                       ? "导出当前分支最近轮次记录为 Markdown 文件（\(store.currentRoleRecentTurnCount) 条）…"
                       : "导出当前分支最近轮次记录为 Markdown 文件…") { exportRecentTurns() }
                .keyboardShortcut("t", modifiers: [.command, .control])
                .disabled(store.currentRoleRecentTurnsText == nil)
                // 复制当前项目最近轮次记录（GitHub
                // Actions 运行列表按项目收窄的键盘思
                // 路）：汇报里写这个项目各支最近稳不稳
                // 时 ⌃⌘R 直接进剪贴板，一支一段，不用逐
                // 支切过去进分支设置点“复制全部”；菜单
                // 里写清几条，一条记录都没有时禁用。⌘⌥
                // ⇧- 是当前分支，这个键是整个项目；R 记
                // 轮次记录（Record）。
                Button(store.currentProjectRecentTurnCount > 0
                       ? "复制当前项目最近轮次记录（\(store.currentProjectRecentTurnCount) 条）"
                       : "复制当前项目最近轮次记录") {
                    if let text = store.currentProjectRecentTurnsText {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("r", modifiers: [.command, .control])
                .disabled(store.currentProjectRecentTurnsText == nil)
                // 导出当前项目最近轮次记录为 Markdown 文
                // 件（GitHub Actions 运行列表按项目导出归
                // 档的键盘思路）：这个项目各支最近稳不稳
                // 整份存档或发给别人时 ⌃⌘⇧R 直接弹保存
                // 面板导走，一支一段，不用先复制再粘到文
                // 档里；菜单里写清几条，一条记录都没有时
                // 禁用。⌃⌘R 是复制记录，多按一个 ⇧ 是导
                // 出成文件。
                Button(store.currentProjectRecentTurnCount > 0
                       ? "导出当前项目最近轮次记录为 Markdown 文件（\(store.currentProjectRecentTurnCount) 条）…"
                       : "导出当前项目最近轮次记录为 Markdown 文件…") { exportProjectRecentTurns() }
                .keyboardShortcut("r", modifiers: [.command, .control, .shift])
                .disabled(store.currentProjectRecentTurnsText == nil)
                // 复制全部项目最近轮次记录（GitHub
                // Actions 运行列表跨仓库汇总的键盘思
                // 路）：周报里一口气写几个项目各支最近
                // 稳不稳时 ⌃⌘L 直接进剪贴板，一个项目
                // 一段，不用逐个切项目复制；菜单里写清
                // 几条，一条记录都没有时禁用。⌃⌘R 是当
                // 前项目，这个键是全部项目；L 记记录
                // （Log）。
                Button(store.allProjectsRecentTurnCount > 0
                       ? "复制全部项目最近轮次记录（\(store.allProjectsRecentTurnCount) 条）"
                       : "复制全部项目最近轮次记录") {
                    if let text = store.allProjectsRecentTurnsText {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("l", modifiers: [.command, .control])
                .disabled(store.allProjectsRecentTurnsText == nil)
                // 导出全部项目最近轮次记录为 Markdown 文
                // 件（GitHub Actions 运行列表跨仓库导出归
                // 档的键盘思路）：几个项目各支最近稳不稳
                // 整份存档或发给别人时 ⌃⌘⇧L 直接弹保存
                // 面板导走，一个项目一段，不用先复制再粘
                // 到文档里；菜单里写清几条，一条记录都没
                // 有时禁用。⌃⌘L 是复制记录，多按一个 ⇧
                // 是导出成文件。
                Button(store.allProjectsRecentTurnCount > 0
                       ? "导出全部项目最近轮次记录为 Markdown 文件（\(store.allProjectsRecentTurnCount) 条）…"
                       : "导出全部项目最近轮次记录为 Markdown 文件…") { exportAllRecentTurns() }
                .keyboardShortcut("l", modifiers: [.command, .control, .shift])
                .disabled(store.allProjectsRecentTurnsText == nil)
                // 复制当前分支附件清单（Slack 文件浏览复制
                // 清单的键盘思路）：汇报里列这一支发过哪些
                // 文件时 ⌘⇧\ 直接进剪贴板，不用先开附件一
                // 览再点复制；菜单里写清几个，一个附件都没
                // 有时禁用。⌘⇧A 是打开附件一览，⌘⇧\ 是整
                // 份清单抄走。
                Button(store.currentRoleAttachmentCount > 0
                       ? "复制当前分支附件清单（\(store.currentRoleAttachmentCount) 个）"
                       : "复制当前分支附件清单") {
                    if let text = store.currentRoleAttachmentsMarkdown {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("\\", modifiers: [.command, .shift])
                .disabled(store.currentRoleAttachmentsMarkdown == nil)
                // 导出当前分支附件清单为 Markdown 文件
                // （Slack 文件浏览导出清单的键盘思路）：清
                // 单要存档或发给别人时 ⌘⌥⇧4 直接弹保存
                // 面板导走，不用先开附件一览再点复制粘到
                // 文档里；菜单里写清几个，一个附件都没有
                // 时禁用。⌘⇧\ 是复制清单，这个键是导出成
                // 文件。
                Button(store.currentRoleAttachmentCount > 0
                       ? "导出当前分支附件清单为 Markdown 文件（\(store.currentRoleAttachmentCount) 个）…"
                       : "导出当前分支附件清单为 Markdown 文件…") { exportRoleAttachments() }
                .keyboardShortcut("4", modifiers: [.command, .option, .shift])
                .disabled(store.currentRoleAttachmentsMarkdown == nil)
                // 复制当前项目附件清单（Slack 文件浏览按项
                // 目收窄的键盘思路）：汇报里列这个项目各
                // 支发过哪些文件时 ⌃⌘A 直接进剪贴板，一
                // 支一段，不用逐支切过去开附件一览复制；
                // 菜单里写清几个，一个附件都没有时禁用。
                // ⌘⇧\ 是当前分支，这个键是整个项目；A 记
                // 附件（Attachment）。
                Button(store.currentProjectAttachmentCount > 0
                       ? "复制当前项目附件清单（\(store.currentProjectAttachmentCount) 个）"
                       : "复制当前项目附件清单") {
                    if let text = store.currentProjectAttachmentsMarkdown {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("a", modifiers: [.command, .control])
                .disabled(store.currentProjectAttachmentsMarkdown == nil)
                // 导出当前项目附件清单为 Markdown 文件
                // （Slack 文件浏览按项目导出清单的键盘思
                // 路）：这个项目各支发过哪些文件整份存档
                // 或发给别人时 ⌃⌘⇧A 直接弹保存面板导
                // 走，一支一段，不用先复制再粘到文档
                // 里；菜单里写清几个，一个附件都没有时
                // 禁用。⌃⌘A 是复制清单，多按一个 ⇧ 是
                // 导出成文件。
                Button(store.currentProjectAttachmentCount > 0
                       ? "导出当前项目附件清单为 Markdown 文件（\(store.currentProjectAttachmentCount) 个）…"
                       : "导出当前项目附件清单为 Markdown 文件…") { exportProjectAttachments() }
                .keyboardShortcut("a", modifiers: [.command, .control, .shift])
                .disabled(store.currentProjectAttachmentsMarkdown == nil)
                // 复制全部项目附件清单（Slack 文件浏览跨工
                // 作区汇总的键盘思路）：汇报里列几个项目
                // 各支发过哪些文件时 ⌃⌘B 直接进剪贴
                // 板，一个项目一段，不用逐个切项目复制；
                // 菜单里写清几个，一个附件都没有时禁用。
                // ⌃⌘A 是当前项目，这个键是全部项目。
                Button(store.allProjectsAttachmentCount > 0
                       ? "复制全部项目附件清单（\(store.allProjectsAttachmentCount) 个）"
                       : "复制全部项目附件清单") {
                    if let text = store.allProjectsAttachmentsMarkdown {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("b", modifiers: [.command, .control])
                .disabled(store.allProjectsAttachmentsMarkdown == nil)
                // 导出全部项目附件清单为 Markdown 文件
                // （Slack 文件浏览跨工作区导出清单的键盘
                // 思路）：几个项目各支发过哪些文件整份存
                // 档或发给别人时 ⌃⌘⇧B 直接弹保存面板
                // 导走，一个项目一段，不用先复制再粘到文
                // 档里；菜单里写清几个，一个附件都没有时
                // 禁用。⌃⌘B 是复制清单，多按一个 ⇧ 是
                // 导出成文件。
                Button(store.allProjectsAttachmentCount > 0
                       ? "导出全部项目附件清单为 Markdown 文件（\(store.allProjectsAttachmentCount) 个）…"
                       : "导出全部项目附件清单为 Markdown 文件…") { exportAllAttachments() }
                .keyboardShortcut("b", modifiers: [.command, .control, .shift])
                .disabled(store.allProjectsAttachmentsMarkdown == nil)
                // 复制当前分支草稿（Slack 草稿汇总的键盘
                // 思路）：写了一半的口令想贴到别的分支或
                // 文档里接着写时 ⌘⌥⇧G 直接进剪贴板，不用
                // 先点进输入框全选复制；没草稿时禁用。
                Button("复制当前分支草稿") {
                    if let draft = store.currentDraftText {
                        _ = copyMessageText(draft)
                    }
                }
                .keyboardShortcut("g", modifiers: [.command, .option, .shift])
                .disabled(store.currentDraftText == nil)
                // 把当前草稿存为常用口令（Raycast Snippets 从
                // 现成文本存的键盘入口）：口令写到一半发现这句
                // 以后还要反复发时 ⌘⇧G 直接存成模板，不用先发
                // 出去再右键存；没草稿、只剩引用块或已经存过
                // 时禁用。⌘⌥⇧G 是复制草稿，少按一个 ⌥ 是存
                // 模板。
                Button("把当前草稿存为常用口令") { store.saveCurrentDraftAsTemplate() }
                    .keyboardShortcut("g", modifiers: [.command, .shift])
                    .disabled(!store.canSaveCurrentDraftAsTemplate)
                Divider()
                // 重新生成（ChatGPT 重新生成的键盘入口）：回复不满意
                // 时 ⌘⇧R 直接再跑一次，不用摸鼠标找回复旁的小按钮；
                // 没发过普通口令或正在执行时禁用。
                Button("重新生成最后一条回复") { store.retryCurrentTurn() }
                    .keyboardShortcut("r", modifiers: [.command, .shift])
                    .disabled(!store.canRetryCurrentTurn)
                // 停止当前轮次（macOS 里 ⌘. 是通用的“取消”）：轮次跑太久时
                // 键盘上直接停，不用摸到鼠标点“停止”。
                Button("停止当前轮次") { store.cancelCurrentTurn() }
                    .keyboardShortcut(".", modifiers: .command)
                    .disabled(store.selectedRoleID.map { !store.isRunning($0) } ?? true)
                // 停止全部轮次（Linear / Slack 批量停止的思路）：好几个
                // 分支、甚至好几个项目同时在跑时一键全停，菜单里写清
                // 会停掉几个；⌘⌥. 是 ⌘. 停当前轮次的放大版；没在跑
                // 时禁用。
                Button(store.runningTotalCount > 0
                       ? "停止全部轮次（\(store.runningTotalCount) 个）"
                       : "停止全部轮次") { store.cancelAllTurns() }
                    .keyboardShortcut(".", modifiers: [.command, .option])
                    .disabled(store.runningTotalCount == 0)
            }
            CommandMenu("模型") {
                // 直接选模型（VS Code 的模型选择器思路）：只靠 ⌘⌥M 循环切是盲切，
                // 切到第几个、列表里还有谁都看不到；菜单里把当前提供方的可用模型
                // 都列出来，当前用的打勾，点一下就换，不用先进分支设置。
                if let role = store.role {
                    ForEach(store.modelCatalog.choices(for: role.provider)) { choice in
                        Button { store.switchModel(choice.selection, for: role.id) } label: {
                            if role.modelSelection == choice.selection {
                                Label(choice.title, systemImage: "checkmark")
                            } else {
                                Text(choice.title)
                            }
                        }
                        .disabled(store.isRunning(role.id))
                    }
                    Divider()
                }
                Button("下一个模型") { store.cycleModel() }
                    .keyboardShortcut("m", modifiers: [.command, .option])
                    .disabled(store.role == nil || store.role.map { store.isRunning($0.id) } == true)
                // 上一个模型（Raycast 循环切换的反方向）：⌘⌥M
                // 切过头、想回到刚才那个模型时 ⌘⌥- 直接退
                // 回来，不用再绕一整圈；正在执行或没选分支
                // 时禁用，和下一个模型同一口径。
                Button("上一个模型") { store.cycleModelPrevious() }
                    .keyboardShortcut("-", modifiers: [.command, .option])
                    .disabled(store.role == nil || store.role.map { store.isRunning($0.id) } == true)
                // 模型设置 ⌘,（macOS 设置快捷键的惯例）：换模型、加接入
                // 是高频操作，不用每次都点开“模型”菜单再找最后一项。
                Button("模型设置…") { store.showModels = true }
                    .keyboardShortcut(",", modifiers: .command)
            }
            CommandMenu("帮助") {
                // 快捷键一览 ⌘/（VS Code 快捷键表的思路）、诊断日志
                // ⌘⇧D：查键和查日志都是键盘流的事，不用先点开菜单。
                Button("快捷键一览…") { store.showShortcuts = true }
                    .keyboardShortcut("/", modifiers: .command)
                // 复制快捷键一览（Raycast 命令面板复制清单
                // 的键盘思路）：快捷键攒了一百多条，整份贴
                // 进笔记或发给同事时 ⌘⌥⇧/ 直接进剪贴板，
                // 不用先开一览再点复制；菜单里写清几条。
                // ⌘/ 是打开一览，多按 ⌥⇧ 是整份抄走。
                Button("复制快捷键一览（\(store.shortcutCount) 条）") {
                    _ = copyMessageText(store.shortcutsText)
                }
                .keyboardShortcut("/", modifiers: [.command, .option, .shift])
                // 导出快捷键一览为 Markdown 文件（Raycast 命
                // 令面板导出归档的键盘思路）：一百多条要存
                // 档或发给同事时 ⌘⌥⇧9 直接弹保存面板整份
                // 导走，不用先开一览再点复制；菜单里写清
                // 几条。⌘⌥⇧/ 是复制一览，这个键是导出成
                // 文件。
                Button("导出快捷键一览为 Markdown 文件（\(store.shortcutCount) 条）…") {
                    exportShortcuts()
                }
                .keyboardShortcut("9", modifiers: [.command, .option, .shift])
                Button("诊断日志…") { store.showDiagnostics = true }
                    .keyboardShortcut("d", modifiers: [.command, .shift])
                // 复制全部诊断日志（Xcode 控制台复制日志的
                // 键盘思路）：适配器遇到读不懂的内容、要把
                // 日志贴进 issue 时 ⌘⌥⇧\ 直接进剪贴板，不
                // 用先开诊断日志再点复制；菜单里写清几条，
                // 一条记录都没有时禁用。⌘⇧D 是打开诊断日
                // 志，⌘⌥⇧\ 是整份抄走。
                Button(store.diagnosticCount > 0
                       ? "复制全部诊断日志（\(store.diagnosticCount) 条）"
                       : "复制全部诊断日志") {
                    if let text = store.diagnosticsText {
                        _ = copyMessageText(text)
                    }
                }
                .keyboardShortcut("\\", modifiers: [.command, .option, .shift])
                .disabled(store.diagnosticsText == nil)
                // 导出全部诊断日志为 Markdown 文件（Xcode
                // 控制台导出日志的键盘思路）：日志要存档或
                // 作为附件发出去时 ⌘⌥⇧1 直接弹保存面板整
                // 份导走，不用先开诊断日志再点导出；菜单
                // 里写清几条，一条记录都没有时禁用。
                // ⌘⌥⇧\ 是复制日志，这个键是导出成文件。
                Button(store.diagnosticCount > 0
                       ? "导出全部诊断日志为 Markdown 文件（\(store.diagnosticCount) 条）…"
                       : "导出全部诊断日志为 Markdown 文件…") { exportDiagnostics() }
                .keyboardShortcut("1", modifiers: [.command, .option, .shift])
                .disabled(store.diagnosticsText == nil)
            }
        }
    }

    /// 导出当前分支附件清单为 Markdown 文件：和附件
    /// 一览“复制当前清单”同一份内容，默认文件名带日
    /// 期，和对话导出同一口径。
    private func exportRoleAttachments() {
        guard let text = store.currentRoleAttachmentsMarkdown else { return }
        exportMarkdown(text, base: "附件清单")
    }

    /// 导出当前项目轮次耗时为 Markdown 文件：和复制
    /// 当前项目轮次耗时同一份文本，一支一行、只含有
    /// 跑完过一轮的支，默认文件名带日期，和对话导出
    /// 同一口径。
    private func exportProjectTurnStats() {
        guard let text = store.currentProjectTurnStatsText else { return }
        exportMarkdown(text, base: "轮次耗时")
    }

    /// 导出全部项目轮次耗时为 Markdown 文件：和复制
    /// 全部项目轮次耗时同一份文本，一个项目一段、只
    /// 含有跑完过一轮的支和项目，默认文件名带日
    /// 期，和对话导出同一口径。
    private func exportAllTurnStats() {
        guard let text = store.allProjectsTurnStatsText else { return }
        exportMarkdown(text, base: "轮次耗时")
    }

    /// 导出当前项目附件清单为 Markdown 文件：和复制
    /// 当前项目附件清单同一份内容，一支一段、只含有
    /// 附件的支；默认文件名带日期，和对话导出同一口
    /// 径。
    private func exportProjectAttachments() {
        guard let text = store.currentProjectAttachmentsMarkdown else { return }
        exportMarkdown(text, base: "附件清单")
    }

    /// 导出全部项目附件清单为 Markdown 文件：和复制
    /// 全部项目附件清单同一份内容，一个项目一段、只
    /// 含有附件的支和项目；默认文件名带日期，和对话
    /// 导出同一口径。
    private func exportAllAttachments() {
        guard let text = store.allProjectsAttachmentsMarkdown else { return }
        exportMarkdown(text, base: "附件清单")
    }

    /// 导出当前项目概览为 Markdown 文件：和复制当前
    /// 项目概览同一份内容；默认文件名带日期，和对话
    /// 导出同一口径。
    private func exportCurrentProjectOverview() {
        guard let text = store.currentProjectOverviewText else { return }
        exportMarkdown(text, base: "项目概览")
    }

    /// 导出全部项目交接记录为 Markdown 文件：和复制
    /// 全部项目交接记录同一份内容，一个项目一段，只
    /// 含有一张卡以上的项目；默认文件名带日期，和对
    /// 话导出同一口径。
    private func exportAllHandoffRecords() {
        guard let text = store.allProjectsHandoffMarkdown else { return }
        exportMarkdown(text, base: "交接记录")
    }

    /// 导出当前分支交接记录为 Markdown 文件：和复制
    /// 当前分支交接记录同一份内容，只含和这一支有关
    /// 的卡；默认文件名带日期，和对话导出同一口径。
    private func exportCurrentRoleHandoffRecords() {
        guard let text = store.currentRoleHandoffMarkdown else { return }
        exportMarkdown(text, base: "交接记录")
    }

    /// 导出全部诊断日志为 Markdown 文件：和诊断日志
    /// 页“导出”同一份内容，只是导全部记录，不带日志
    /// 页的来源/关键字筛选；默认文件名带日期，和对话
    /// 导出同一口径。
    private func exportDiagnostics() {
        guard let text = store.diagnosticsText else { return }
        exportMarkdown(text, base: "诊断日志")
    }

    /// 导出全部收藏为 Markdown 文件：和收藏一览“导出
    /// 为 Markdown”同一份内容，只是导全部项目的，不带
    /// 一览里的筛选；默认文件名和一览导出同一口径。
    private func exportAllStarred() {
        guard let text = store.allStarredMarkdown else { return }
        exportMarkdown(text, base: "收藏一览")
    }

    /// 导出本项目收藏清单为 Markdown 文件：和收藏一
    /// 览按项目筛后导出同一份内容，只含当前项目的
    /// 一段，不带一览里的其它筛选。
    private func exportCurrentProjectStarred() {
        guard let text = store.currentProjectStarredMarkdown else { return }
        exportMarkdown(text, base: "收藏一览")
    }

    /// 导出当前分支收藏清单为 Markdown 文件：和收藏一
    /// 览按分支筛后导出同一份内容，只含当前分支一
    /// 段，不带一览里的其它筛选。
    private func exportCurrentRoleStarred() {
        guard let text = store.currentRoleStarredMarkdown else { return }
        exportMarkdown(text, base: "收藏一览")
    }

    /// 导出全部项目概览为 Markdown 文件：和复制全部
    /// 项目概览同一份文本，一行一个项目，默认文件名
    /// 带日期，和对话导出同一口径。
    private func exportAllProjectsOverview() {
        guard let text = store.allProjectsOverviewText else { return }
        exportMarkdown(text, base: "项目概览")
    }

    /// 导出当前分支最近轮次记录为 Markdown 文件：和
    /// 复制全部最近轮次记录同一份文本，一行一条、最
    /// 新在上，默认文件名带日期，和对话导出同一口径。
    private func exportRecentTurns() {
        guard let text = store.currentRoleRecentTurnsText else { return }
        exportMarkdown(text, base: "最近轮次")
    }

    /// 导出当前项目最近轮次记录为 Markdown 文件：和
    /// 复制当前项目最近轮次记录同一份文本，一支一
    /// 段、只含有一条记录以上的支，默认文件名带日
    /// 期，和对话导出同一口径。
    private func exportProjectRecentTurns() {
        guard let text = store.currentProjectRecentTurnsText else { return }
        exportMarkdown(text, base: "最近轮次")
    }

    /// 导出全部项目最近轮次记录为 Markdown 文件：和
    /// 复制全部项目最近轮次记录同一份文本，一个项目
    /// 一段、只含有一条记录以上的支和项目，默认文件
    /// 名带日期，和对话导出同一口径。
    private func exportAllRecentTurns() {
        guard let text = store.allProjectsRecentTurnsText else { return }
        exportMarkdown(text, base: "最近轮次")
    }

    /// 导出全部项目待确认清单为 Markdown 文件：和待处
    /// 理总览“导出为 Markdown”同一份内容，只是导全部
    /// 项目的，不带总览里的筛选。
    private func exportAllPending() {
        guard let text = store.allPendingMarkdown else { return }
        exportMarkdown(text, base: "待确认清单")
    }

    /// 导出本项目待确认清单为 Markdown 文件：和待处
    /// 理总览按项目筛后导出同一份内容，只含当前项目
    /// 的一段，不带总览里的其它筛选。
    private func exportCurrentProjectPending() {
        guard let text = store.currentProjectPendingMarkdown else { return }
        exportMarkdown(text, base: "待确认清单")
    }

    /// 导出当前分支待确认清单为 Markdown 文件：和待
    /// 处理总览按接收分支筛后导出同一份内容，只含发
    /// 给当前分支的卡，不带总览里的其它筛选。
    private func exportCurrentRolePending() {
        guard let text = store.currentRolePendingMarkdown else { return }
        exportMarkdown(text, base: "待确认清单")
    }

    /// 导出全部超期待确认清单为 Markdown 文件：和待
    /// 处理总览只看超期后导出同一份内容，全部项目
    /// 的超期卡都写，不带总览里的其它筛选。
    private func exportAllOverduePending() {
        guard let text = store.allOverduePendingMarkdown else { return }
        exportMarkdown(text, base: "超期待确认清单")
    }

    /// 导出当前项目超期待确认清单为 Markdown 文件：
    /// 和待处理总览按项目筛后只看超期导出同一份内
    /// 容，只含当前项目的一段，不带总览里的其它筛
    /// 选。
    private func exportCurrentProjectOverduePending() {
        guard let text = store.currentProjectOverdueMarkdown else { return }
        exportMarkdown(text, base: "超期待确认清单")
    }

    /// 导出当前分支超期待确认清单为 Markdown 文件：
    /// 和待处理总览按接收分支筛后只看超期导出同一份
    /// 内容，只含发给当前分支的超期卡，不带总览里的
    /// 其它筛选。
    private func exportCurrentRoleOverduePending() {
        guard let text = store.currentRoleOverdueMarkdown else { return }
        exportMarkdown(text, base: "超期待确认清单")
    }

    /// 导出全部验收未完成清单为 Markdown 文件：和待
    /// 处理总览只看验收未完成导出同一份内容，全部项
    /// 目的验收未完成卡都写，不带总览里的其它筛选。
    private func exportAllUncheckedAcceptance() {
        guard let text = store.allUncheckedAcceptanceMarkdown else { return }
        exportMarkdown(text, base: "验收未完成清单")
    }

    /// 导出当前项目验收未完成清单为 Markdown 文件
    /// （Linear / GitHub 任务清单未完成项按项目导出
    /// 归档的键盘思路）：和 ⌃⌘G 复制的是同一份清
    /// 单，只含当前项目一段、只留验收没勾完的卡；
    /// 默认文件名带日期，本项目没有这样的卡时菜单
    /// 项禁用，走不到这里。
    private func exportCurrentProjectUncheckedAcceptance() {
        guard let text = store.currentProjectUncheckedAcceptanceMarkdown else { return }
        exportMarkdown(text, base: "验收未完成清单")
    }

    /// 导出当前分支验收未完成清单为 Markdown 文件
    /// （Linear / GitHub 任务清单未完成项按接收方导
    /// 出归档的键盘思路）：和 ⌃⌘X 复制的是同一份
    /// 清单，只留派给这一支且验收没勾完的卡；默认
    /// 文件名带日期，这一支没有这样的卡时菜单项禁
    /// 用，走不到这里。
    private func exportCurrentRoleUncheckedAcceptance() {
        guard let text = store.currentRoleUncheckedAcceptanceMarkdown else { return }
        exportMarkdown(text, base: "验收未完成清单")
    }

    /// 导出全部有备注待确认清单为 Markdown 文件
    /// （Linear 私人备注导出归档的键盘思路）：和
    /// ⌃⌥⌘N 复制的是同一份清单，全部项目写了备
    /// 注的卡都写，不带总览里的其它筛选；默认文件
    /// 名带日期，没有写了备注的卡时菜单项禁用，走
    /// 不到这里。
    private func exportAllNotedPending() {
        guard let text = store.allNotedPendingMarkdown else { return }
        exportMarkdown(text, base: "有备注待确认清单")
    }

    /// 导出当前项目有备注待确认清单为 Markdown 文
    /// 件（Linear 私人备注按项目导出归档的键盘思
    /// 路）：和 ⌃⌥⌘P 复制的是同一份清单，只含当
    /// 前项目一段、只留写了备注的卡；默认文件名带
    /// 日期，本项目没有这样的卡时菜单项禁用，走不
    /// 到这里。
    private func exportCurrentProjectNotedPending() {
        guard let text = store.currentProjectNotedMarkdown else { return }
        exportMarkdown(text, base: "有备注待确认清单")
    }

    /// 导出当前分支有备注待确认清单为 Markdown 文
    /// 件（Linear 私人备注按接收方导出归档的键盘
    /// 思路）：和 ⌃⌥⌘B 复制的是同一份清单，只留
    /// 派给这一支且写了备注的卡；默认文件名带日
    /// 期，这一支没有这样的卡时菜单项禁用，走不
    /// 到这里。
    private func exportCurrentRoleNotedPending() {
        guard let text = store.currentRoleNotedMarkdown else { return }
        exportMarkdown(text, base: "有备注待确认清单")
    }

    /// 导出全部有附件待确认清单为 Markdown 文件
    /// （Slack 搜索按内容类型筛导出归档的键盘思
    /// 路）：和 ⌃⌥⌘A 复制的是同一份清单，全部项
    /// 目带了附件的卡都写，不带总览里的其它筛
    /// 选；默认文件名带日期，没有带了附件的卡时菜
    /// 单项禁用，走不到这里。
    private func exportAllAttachmentPending() {
        guard let text = store.allAttachmentPendingMarkdown else { return }
        exportMarkdown(text, base: "有附件待确认清单")
    }

    /// 导出当前项目有附件待确认清单为 Markdown 文
    /// 件（Slack 搜索按内容类型筛按项目导出归档的
    /// 键盘思路）：和 ⌃⌥⌘C 复制的是同一份清单，
    /// 只含当前项目一段、只留带了附件的卡；默认文
    /// 件名带日期，本项目没有这样的卡时菜单项禁
    /// 用，走不到这里。
    private func exportCurrentProjectAttachmentPending() {
        guard let text = store.currentProjectAttachmentPendingMarkdown else { return }
        exportMarkdown(text, base: "有附件待确认清单")
    }

    /// 导出当前分支有附件待确认清单为 Markdown 文
    /// 件（Slack 搜索按内容类型筛按接收方导出归档
    /// 的键盘思路）：和 ⌃⌥⌘D 复制的是同一份清
    /// 单，只留派给这一支且带了附件的卡；默认文件
    /// 名带日期，这一支没有这样的卡时菜单项禁用，
    /// 走不到这里。
    private func exportCurrentRoleAttachmentPending() {
        guard let text = store.currentRoleAttachmentPendingMarkdown else { return }
        exportMarkdown(text, base: "有附件待确认清单")
    }

    /// 导出全部口令模板清单为 Markdown 文件：和复制
    /// 全部口令模板清单同一份内容，标题正文都写，
    /// 只导标题正文都有效的。
    private func exportAllTemplates() {
        guard let text = store.allTemplatesMarkdown else { return }
        exportMarkdown(text, base: "口令模板")
    }

    /// 导出快捷键一览为 Markdown 文件：和复制快捷键
    /// 一览同一份文本，一行一条。
    private func exportShortcuts() {
        exportMarkdown(store.shortcutsText, base: "快捷键一览")
    }

    /// 把一份 Markdown 文本弹保存面板写成文件：全部收
    /// 藏、全部待确认清单这类整份导出共用，默认文件名
    /// 带日期，和对话导出同一口径；写失败走错误提示。
    private func exportMarkdown(_ text: String, base: String) {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = ConversationExport.filename(
            base: base, fileExtension: "md")
        panel.allowedContentTypes = [UTType(filenameExtension: "md") ?? .plainText]
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try text.write(to: url, atomically: true, encoding: .utf8)
        } catch {
            store.errorMessage = "导出失败：\(error.localizedDescription)"
        }
    }

    /// 导出数据备份：整份项目、分支、卡片和模板写成一个 JSON 文件，
    /// 换电脑、重装前先导一份，比只靠 .bak 多一道保险。
    private func exportBackup() {
        let panel = NSSavePanel()
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        panel.nameFieldStringValue = "DevRelay 备份 \(formatter.string(from: Date())).json"
        panel.allowedContentTypes = [.json]
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try store.exportBackup().write(to: url, options: .atomic)
        } catch {
            store.errorMessage = "导出备份失败：\(error.localizedDescription)"
        }
    }

    /// 从备份恢复：先弹确认框，恢复会把当前全部数据替换成备份里的内容；
    /// 恢复前 apply 会把现有数据留一份 .bak，恢复错了还能再导回来。
    private func importBackup() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        guard panel.runModal() == .OK, let url = panel.url else { return }
        let alert = NSAlert()
        alert.messageText = "从备份恢复数据？"
        alert.informativeText = "当前全部项目、分支和交接卡会被备份文件里的内容替换。恢复前会把现有数据留一份 .bak。"
        alert.addButton(withTitle: "恢复")
        alert.addButton(withTitle: "取消")
        guard alert.runModal() == .alertFirstButtonReturn else { return }
        do {
            try store.importBackup(Data(contentsOf: url))
        } catch {
            store.errorMessage = "恢复备份失败：\(error.localizedDescription)"
        }
    }
}

// 配色往 Grokbot 的风格靠：近白画布、近黑墨色、单灰辅助、发丝线、
// 暖橙只做点缀（待确认、主操作），深色模式保持现有的近黑。
enum RelayPalette {
    static let paper = adaptive(light: 0xFCFCFC, dark: 0x171717)
    static let sidebar = adaptive(light: 0xFCFCFC, dark: 0x1E1D1C)
    static let pane = adaptive(light: 0xF4F4F3, dark: 0x1E1D1C)
    static let rowHighlight = adaptive(light: 0xF1F1F0, dark: 0x292826)
    static let slip = adaptive(light: 0xFFFFFF, dark: 0x292826)
    static let line = adaptive(light: 0xE6E5E3, dark: 0x3A3835)
    static let ink = adaptive(light: 0x050505, dark: 0xF5F3EF)
    static let muted = adaptive(light: 0x636363, dark: 0xB4B0A8)
    static let accent = adaptive(light: 0xE85A24, dark: 0xFFC0A3)
    static let accentWash = adaptive(light: 0xFDEEE6, dark: 0x3F2C26)
    static let warning = adaptive(light: 0x8C401B, dark: 0xF4B188)
    static let sent = adaptive(light: 0x236551, dark: 0x94CFBC)

    private static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let supportsDark = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
            let hex = supportsDark ? dark : light
            return NSColor(
                srgbRed: Double((hex >> 16) & 255) / 255,
                green: Double((hex >> 8) & 255) / 255,
                blue: Double(hex & 255) / 255,
                alpha: 1
            )
        })
    }
}

extension CardKind {
    var title: String {
        switch self {
        case .task: "派单"
        case .result: "回传"
        case .requirements: "子需求合并"
        }
    }
}

/// 系统通知的代理（Slack / Mail 点通知进对话的思路）：横幅只打开应用等于
/// 白点，点一下要直接落在跑完的那个分支上。通知的 userInfo 里带项目和
/// 分支 id，点通知时记下来、同时发一条应用内通知；工作台出现时取走目标
/// 切过去。应用还没启动时被点进来，目标先写进 UserDefaults，工作台出现
/// 时再取，两种时机同一条路。
final class AppDelegate: NSObject, NSApplicationDelegate, UNUserNotificationCenterDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        UNUserNotificationCenter.current().delegate = self
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        if let target = TurnNotification.target(from: response.notification.request.content.userInfo) {
            TurnNotification.savePendingTarget(projectID: target.projectID, roleID: target.roleID)
            NotificationCenter.default.post(name: TurnNotification.didReceiveNotification, object: nil)
        }
        completionHandler()
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        // 通知是应用不在前台时才发的，刚好在发完、还没弹出来这会儿切回来，
        // 横幅照样弹出来，别静默吞掉。
        completionHandler([.banner, .sound])
    }
}
