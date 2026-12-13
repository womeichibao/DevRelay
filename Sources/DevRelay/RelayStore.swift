import Foundation
import Observation

/// 交接面板显隐偏好的持久化：只记一个 Bool，默认显示，重启后还在。
enum HandoffPaneVisibility {
    static let defaultsKey = "DevRelay.showHandoffPane"

    static func load() -> Bool {
        UserDefaults.standard.object(forKey: defaultsKey) as? Bool ?? true
    }

    static func save(_ visible: Bool) {
        UserDefaults.standard.set(visible, forKey: defaultsKey)
    }
}

/// 侧边栏显隐偏好的持久化：和交接面板同一套做法，只记一个 Bool，
/// 默认显示，重启后还在；藏起来专心看对话时切项目走 ⌘K 或 ⌘⌥←/→。
enum SidebarVisibility {
    static let defaultsKey = "DevRelay.showSidebar"

    static func load() -> Bool {
        UserDefaults.standard.object(forKey: defaultsKey) as? Bool ?? true
    }

    static func save(_ visible: Bool) {
        UserDefaults.standard.set(visible, forKey: defaultsKey)
    }
}

/// 发送键偏好（Slack / Telegram 的发送键设置思路）：默认回车发送，
/// 和一直以来的行为一致；写长口令多、怕回车误发的人可以关掉，
/// 关掉后回车只换行、⌘+回车发送。偏好存在 UserDefaults，重启后
/// 还在；没存过或存的值读不懂时回默认的回车发送。
enum SendKeyPreference {
    static let defaultsKey = "DevRelay.enterSends"

    static func decode(_ raw: String?) -> Bool { raw != "commandEnter" }

    static func load() -> Bool {
        decode(UserDefaults.standard.string(forKey: defaultsKey))
    }

    static func save(_ enterSends: Bool) {
        UserDefaults.standard.set(enterSends ? "enter" : "commandEnter", forKey: defaultsKey)
    }
}

/// 轮次完成时要不要提醒（Slack / Mail 的后台提醒思路）：轮次跑完应用
/// 不在前台时 Dock 图标跳一下，免得切出去干别的就忘了回来看；应用
/// 在前台时不用提醒，人正看着。纯函数，方便测试；真正跳 Dock 的
/// NSApp.requestUserAttention 由界面层调。
enum TurnAttention {
    /// 轮次结束的信号是“上次用时 / 失败原因”里多了一条新记录：新一轮
    /// 开始时会先把旧记录清掉（条数变少），跑完才记一条新的（条数变多）。
    static func shouldNudge(oldCount: Int, newCount: Int, appActive: Bool) -> Bool {
        !appActive && newCount > oldCount
    }
}

/// 对话头操作（Slack / ChatGPT 对话头按钮的键盘入口）：只看收藏、
/// 按发言人筛选这类状态在对话视图里，菜单快捷键只能经 store 发
/// 请求；五项共用一个请求通道，对话视图只多一个 onChange 分发，
/// 不把已经很长的修饰链再拉长。counter 每请求一次加一，同一
/// 动作连按两次也能触发；action 为 nil 表示还没请求过。
enum ConversationHeaderAction: Equatable, Sendable {
    case starredOnly
    case speakerFilter
    case expandLongMessages
    case collapseOldDays
    case copyConversation
}

struct ConversationHeaderRequest: Equatable, Sendable {
    var counter: Int
    var action: ConversationHeaderAction?

    init(counter: Int = 0, action: ConversationHeaderAction? = nil) {
        self.counter = counter
        self.action = action
    }
}

/// 输入框与会话操作（Slack / ChatGPT 输入框按钮的键盘入口）：
/// 添加附件、预览 Markdown 这类状态和动作在对话视图里，菜单
/// 快捷键只能经 store 发请求；几项共用一个请求通道，对话视图
/// 只多一个 onChange 分发，不把已经很长的修饰链再拉长。
/// counter 每请求一次加一，同一动作连按两次也能触发；
/// action 为 nil 表示还没请求过。
enum ComposerAction: Equatable, Sendable {
    case addAttachment
    case composerPreview
    case clearDraftAttachments
    case clearDraft
    case refreshSession
}

struct ComposerRequest: Equatable, Sendable {
    var counter: Int
    var action: ComposerAction?

    init(counter: Int = 0, action: ComposerAction? = nil) {
        self.counter = counter
        self.action = action
    }
}

/// 最后一条消息操作（Slack / ChatGPT 最后一条消息动作的键盘
/// 入口）：引用口令、编辑口令、保存回复这类动作要碰输入框
/// 或保存面板，状态在对话视图里，菜单快捷键只能经 store
/// 发请求；几项共用一个请求通道，对话视图只多一个
/// onChange 分发。counter 每请求一次加一，同一动作连按
/// 两次也能触发；action 为 nil 表示还没请求过。
enum LastMessageAction: Equatable, Sendable {
    case quoteLastPrompt
    case saveLastReply
    case editLastPrompt
}

struct LastMessageRequest: Equatable, Sendable {
    var counter: Int
    var action: LastMessageAction?

    init(counter: Int = 0, action: LastMessageAction? = nil) {
        self.counter = counter
        self.action = action
    }
}

@MainActor @Observable
final class RelayStore {
    private(set) var data = RelayData()
    private(set) var selectedProjectID: UUID?
    var selectedRoleID: UUID?
    var errorMessage: String?
    private var runningRoles: Set<UUID> = []
    // 正在执行中的会话的活动阶段，如“AI 正在思考…”，轮次结束即清空，活动随回复存进消息里。
    private(set) var turnActivity: [UUID: [String]] = [:]
    // 正在执行中的会话已流出的部分回复文本，轮次结束或中止时清空；中止后已流出的部分会存进消息里。
    private(set) var streamingText: [UUID: String] = [:]
    /// 各分支本轮开始执行的时间：执行中显示“已用几秒”，轮次结束即清掉。
    private(set) var turnStartedAt: [UUID: Date] = [:]
    /// 各分支上一轮成功跑完用了多久（只记内存，不进磁盘）：回复旁写“用时几秒”，
    /// 下次同样口令等多久心里有数；新一轮开始时清掉，失败和中止不记。
    private(set) var lastTurnDuration: [UUID: TimeInterval] = [:]
    /// 各分支最近一次轮次失败的原因（只记内存，不进磁盘）：失败只弹一次 alert
    /// 很容易错过，原因留在对话里，下一轮开始时清掉。
    private(set) var lastTurnError: [UUID: String] = [:]
    private var runningTasks: [UUID: Task<Void, Never>] = [:]
    private var cancelTokens: [UUID: TurnCancellation] = [:]
    /// 各分支排队等着发的消息（只记内存，不进磁盘）：轮次执行中发出去的
    /// 消息先排在这里，本轮结束自动接着发。附件在入队时已存到磁盘，
    /// 草稿随之清掉，用户能接着加新附件。
    private(set) var queuedMessages: [UUID: [QueuedMessage]] = [:]
    /// 分支访问历史（浏览器 / VS Code 后退前进的思路）：⌘[ 退回
    /// 刚才看的分支、⌘] 再前进回来，只记内存。后退/前进本身不
    /// 记新的一步，靠 suppressVisitRecording 挡住 selectRole /
    /// selectProject 里的记录。
    private var visitHistory = VisitHistory()
    private var suppressVisitRecording = false
    /// ⌘K 快速切换面板是否打开：由应用菜单的快捷键和侧边栏按钮共同控制。
    var showQuickSwitcher = false
    /// 新建项目表单是否打开：由应用“文件”菜单的 ⇧⌘N 控制，工作台看到就弹表单。
    var showNewProject = false
    /// 新建分支表单是否打开：由应用“对话”菜单的 ⌘N 控制，工作台看到就弹表单。
    var showNewRole = false
    /// 模型配置是否打开：由应用“模型”菜单的“模型设置…”控制，工作台看到就弹表单。
    var showModels = false
    /// 快捷键一览是否打开：由应用的“帮助”菜单控制。
    var showShortcuts = false
    /// 诊断日志是否打开：由应用的“帮助”菜单控制。
    var showDiagnostics = false
    /// 全局搜索是否打开：由应用的“前往”菜单和 ⌘⇧F 控制。
    var showGlobalSearch = false
    /// 待处理总览是否打开：由侧边栏按钮和“前往”菜单的 ⌘⇧T 控制。
    var showPendingOverview = false
    /// 收藏一览是否打开：由侧边栏按钮和“前往”菜单的 ⌘⇧S 控制。
    var showStarredOverview = false
    /// 附件一览是否打开：由对话头按钮和“对话”菜单的 ⌘⇧A 控制，
    /// 打开的是当前分支发过的所有附件。
    var showAttachments = false
    /// 常用口令模板管理是否打开：由输入框旁的模板菜单和“对话”
    /// 菜单的 ⌘⇧L 控制，模板是全局的，不绑某个分支。
    var showTemplates = false
    /// 右侧交接面板是否显示（VS Code / Slack 的面板开关思路）：14 英寸屏幕上
    /// 302 宽的面板一直占着，对话区就窄了；藏起来专心看对话，要审卡时再打开。
    /// 偏好存在 UserDefaults，重启后还在。
    var showHandoffPane = HandoffPaneVisibility.load()

    func toggleHandoffPane() {
        showHandoffPane.toggle()
        HandoffPaneVisibility.save(showHandoffPane)
    }
    /// 交接面板现在看的是不是“记录”页（Linear 页签切换的
    /// 键盘入口）：状态放在 store 里，菜单快捷键 ⌘⌥H 能直接
    /// 切，面板里的分段选择也绑同一份；只记内存，重启回到
    /// “待处理”。切项目不重置，和面板原来 @State 的行为一样。
    var showHandoffHistory = false

    /// 当前项目能不能切换交接面板页签：没选项目时面板不在，
    /// 菜单项跟着禁用。
    var canToggleHandoffTab: Bool { project != nil }

    /// 切换交接面板待处理 / 记录（Linear 页签切换的键盘
    /// 入口）：审完待处理想翻记录、或在记录页想回待处理时
    /// ⌘⌥H 直接切，不用摸到面板顶部的分段选择；面板藏着
    /// 时先把它打开再切，按下去看得见切到哪页。没选项目
    /// 时什么都不做、返回 false。
    @discardableResult
    func toggleHandoffTab() -> Bool {
        guard canToggleHandoffTab else { return false }
        if !showHandoffPane {
            showHandoffPane = true
            HandoffPaneVisibility.save(true)
        }
        showHandoffHistory.toggle()
        return true
    }
    /// 左侧边栏是否显示（VS Code / Slack 的侧边栏开关思路）：14 英寸屏幕上
    /// 对话区窄了就把侧边栏也藏起来，只留对话和交接面板；切项目、切分支
    /// 走 ⌘K、⌘⌥←/→ 或待处理总览。偏好存在 UserDefaults，重启后还在。
    /// 面板宽度是不是已经是默认的：侧边栏和交接面板都
    /// 拖回默认宽时重置菜单项禁用，不用点了才发现什么
    /// 都不发生。读的是存下来的宽度，和拖拽松手存盘
    /// 同一份。
    var canResetPaneWidths: Bool {
        SidebarWidth.load() != SidebarWidth.default
            || HandoffPaneWidth.load() != HandoffPaneWidth.default
    }
    /// 重置面板宽度的请求次数（只记内存）：由应用“显示”
    /// 菜单的 ⌘⌥= 控制，工作台看到次数变了就把侧边栏
    /// 和交接面板宽度都设回默认。
    var resetPaneWidthsRequest = 0

    /// 请求重置面板宽度（VS Code 重置布局的键盘思路）：
    /// 两个面板拖来拖去、对话区被挤得没地方时 ⌘⌥= 一下
    /// 回到默认宽，不用分别拖两条分隔线对半天；已经是
    /// 默认宽时什么都不做、返回 false。存盘在这里做，
    /// 界面状态由工作台看到请求后同步。
    @discardableResult
    func requestResetPaneWidths() -> Bool {
        guard canResetPaneWidths else { return false }
        SidebarWidth.save(SidebarWidth.default)
        HandoffPaneWidth.save(HandoffPaneWidth.default)
        resetPaneWidthsRequest += 1
        return true
    }

    var showSidebar = SidebarVisibility.load()

    func toggleSidebar() {
        showSidebar.toggle()
        SidebarVisibility.save(showSidebar)
    }
    /// 回车是否发送（Slack / Telegram 的发送键设置思路）：默认回车发送；
    /// 关掉后回车只换行、⌘+回车发送，写长口令怕误发时用。偏好存在
    /// UserDefaults，重启后还在；“显示”菜单里切。
    var enterSends = SendKeyPreference.load()

    func setEnterSends(_ value: Bool) {
        enterSends = value
        SendKeyPreference.save(value)
    }

    /// 切换回车发送（Slack / Telegram 发送键设置的键盘入口）：
    /// 写长口令怕误发时 ⌘⌥↩ 切到 ⌘+回车发送，写完再按切
    /// 回来，不用开“显示”菜单找开关；偏好照常存 UserDefaults。
    @discardableResult
    func toggleEnterSends() -> Bool {
        setEnterSends(!enterSends)
        return enterSends
    }
    /// 聚焦输入框的请求次数（只记内存）：由应用“对话”菜单的 ⌘L 控制，
    /// 对话视图看到次数变了就把键盘焦点交回输入框，不用鼠标点回去。
    var focusComposerRequest = 0
    /// 跳到对话顶部 / 底部的请求次数（只记内存）：由应用“对话”菜单的
    /// ⌘↑ / ⌘↓ 控制，对话视图看到次数变了就滚到第一条 / 最后一条消息；
    /// 输入框获焦时 NSTextView 可能先吃掉 ⌘↑/⌘↓（移到文首/文末），
    /// 那时点菜单项或先把焦点移到对话区再按。
    var scrollConversationTopRequest = 0
    var scrollConversationBottomRequest = 0
    /// 导出当前对话为 Markdown 的请求次数（只记内存）：由应用
    /// “对话”菜单的 ⌘⇧X 控制，对话视图看到次数变了就走现成的
    /// 导出保存面板，不用摸到对话头的导出菜单。
    var exportConversationRequest = 0
    var clearQueueRequest = 0
    /// 导出当前对话为 PDF 的请求次数（只记内存）：由应用
    /// “对话”菜单的 ⌘⌥⇧Y 控制，对话视图看到次数变了就走
    /// 现成的导出保存面板（PDF 档），不用摸到对话头的
    /// 导出菜单再选格式。
    var exportConversationPDFRequest = 0

    /// 请求导出当前对话为 PDF（Notion / ChatGPT 导出 PDF 的
    /// 键盘入口）：整份对话要发给别人看或归档成定版时
    /// ⌘⌥⇧Y 直接弹保存面板；没选分支时什么都不做、返回
    /// false。⌘⇧X 是导出 Markdown，多按一个 ⌥ 是 PDF。
    @discardableResult
    func requestExportConversationPDF() -> Bool {
        guard selectedRoleID != nil else { return false }
        exportConversationPDFRequest += 1
        return true
    }
    /// 导出当前对话为 HTML 的请求次数（只记内存）：由应用
    /// “对话”菜单的 ⌘⇧W 控制，对话视图看到次数变了就走
    /// 现成的导出保存面板（HTML 档），不用摸到对话头的
    /// 导出菜单再选格式。
    var exportConversationHTMLRequest = 0

    /// 请求导出当前对话为 HTML（Notion / ChatGPT 导出网页
    /// 版的键盘入口）：整份对话要发给没装 DevRelay 的人
    /// 浏览器双击就能看时 ⌘⇧W 直接弹保存面板；没选分支
    /// 时什么都不做、返回 false。⌘⇧X 是导出 Markdown，
    /// ⌘⇧W 是网页版 HTML。
    @discardableResult
    func requestExportConversationHTML() -> Bool {
        guard selectedRoleID != nil else { return false }
        exportConversationHTMLRequest += 1
        return true
    }
    /// 导出当前对话为纯文本的请求次数（只记内存）：由应用
    /// “对话”菜单的 ⌘⇧V 控制，对话视图看到次数变了就走
    /// 现成的导出保存面板（纯文本档），不用摸到对话头的
    /// 导出菜单再选格式。
    var exportConversationPlainTextRequest = 0

    /// 请求导出当前对话为纯文本（Slack / Telegram 导出聊天
    /// 记录的键盘入口）：整份对话要贴进工单、邮件这类不
    /// 认 Markdown 的地方时 ⌘⇧V 直接弹保存面板；没选
    /// 分支时什么都不做、返回 false。⌘⇧X 是导出
    /// Markdown，⌘⇧V 是去掉标记的纯文本。
    @discardableResult
    func requestExportConversationPlainText() -> Bool {
        guard selectedRoleID != nil else { return false }
        exportConversationPlainTextRequest += 1
        return true
    }
    /// 导出当前对话为 JSON 的请求次数（只记内存）：由应用
    /// “对话”菜单的 ⌘⇧K 控制，对话视图看到次数变了就走
    /// 现成的导出保存面板（JSON 档），不用摸到对话头的
    /// 导出菜单再选格式。
    var exportConversationJSONRequest = 0

    /// 请求导出当前对话为 JSON（ChatGPT / Linear 导出结构化
    /// 数据的键盘入口）：整份对话要喂给脚本或别的工具处理
    /// 时 ⌘⇧K 直接弹保存面板；没选分支时什么都不做、
    /// 返回 false。导出五档里 JSON 是最后一档没键的，
    /// ⌘⇧K 和 ⌘⇧X / ⌘⇧W / ⌘⇧V 同属 ⇧ 一档导出键。
    @discardableResult
    func requestExportConversationJSON() -> Bool {
        guard selectedRoleID != nil else { return false }
        exportConversationJSONRequest += 1
        return true
    }
    /// 当前项目交接卡总数（Linear / GitHub 导出的键盘
    /// 入口）：菜单里写清几张，一张都没有时导出项禁用，
    /// 不用打开交接面板数。
    var handoffRecordCount: Int { project?.cards.count ?? 0 }
    /// 导出全部交接记录的请求次数（只记内存）：由应用
    /// “对话”菜单的 ⌘⇧O 控制，对话视图看到次数变了
    /// 就弹保存面板，和交接面板“导出全部交接记录”
    /// 同一份内容；面板藏着时也能导。
    var exportHandoffRecordsRequest = 0

    /// 请求导出全部交接记录：汇报或归档时 ⌘⇧O 直接
    /// 弹保存面板，不用先打开交接面板再点导出菜单；
    /// 没选项目或一张卡都没有时什么都不做、返回 false。
    @discardableResult
    func requestExportHandoffRecords() -> Bool {
        guard handoffRecordCount > 0 else { return false }
        exportHandoffRecordsRequest += 1
        return true
    }
    /// 当前分支能不能清空对话：没选分支、一条消息都没
    /// 有、或正在执行时菜单项禁用，和分支设置里“清空
    /// 对话”同一口径（执行中 clearMessages 本来就拦）。
    /// 菜单里写清几条消息。
    var canClearCurrentConversation: Bool {
        guard let role else { return false }
        return !role.messages.isEmpty && !isRunning(role.id)
    }
    /// 清空当前对话的请求次数（只记内存）：由应用“对话”
    /// 菜单的 ⌘⌥⇧Z 控制，对话视图看到次数变了就弹确认
    /// 框（写清条数与收藏数、可保留收藏），确认后才清，
    /// 不直接删。
    var clearCurrentConversationRequest = 0

    /// 请求清空当前对话（Slack / Telegram 清空记录的
    /// 键盘入口）：对话太长想从头开始时 ⌘⌥⇧Z 直接弹
    /// 确认框，不用先进分支设置找“清空对话”；不能清
    /// 时什么都不做、返回 false。
    @discardableResult
    func requestClearCurrentConversation() -> Bool {
        guard canClearCurrentConversation else { return false }
        clearCurrentConversationRequest += 1
        return true
    }
    /// 当前分支能不能删除：没选分支、当前是主业务、正在
    /// 执行、或有交接正在发送中时菜单项禁用，和侧边栏
    /// 右键、分支设置里“删除分支”同一口径（deleteRole
    /// 本来就拦这几样）。菜单里写清几条消息。
    var canDeleteCurrentRole: Bool {
        guard let project, let role, role.kind != .business,
              !isRunning(role.id) else { return false }
        return !project.cards.contains {
            ($0.source == role.id || $0.target == role.id) && $0.status == .sending
        }
    }
    /// 删除当前分支的请求次数（只记内存）：由应用“对话”
    /// 菜单的 ⌘⇧⌫ 控制，工作台看到次数变了就弹确认框
    /// （写清条数），确认后才删，不直接删。
    var deleteCurrentRoleRequest = 0

    /// 请求删除当前分支（Slack / Linear 删除频道的键盘
    /// 入口）：子需求讨论完、临时分支用完了 ⌘⇧⌫ 直接
    /// 弹确认框，不用回侧边栏右键找、也不用先进分支
    /// 设置；不能删时什么都不做、返回 false。⌘⌥⇧⌫
    /// 是移除草稿附件，少按一个 ⌥ 是删整个分支，所以
    /// 一定先弹确认框。
    @discardableResult
    func requestDeleteCurrentRole() -> Bool {
        guard canDeleteCurrentRole else { return false }
        deleteCurrentRoleRequest += 1
        return true
    }
    /// 当前项目能不能删除：没选项目、或项目里有分支正在
    /// 执行时菜单项禁用，和项目设置里“删除项目”同一口径
    /// （deleteProject 本来就拦正在执行的）。菜单里写清
    /// 几个分支。
    var canDeleteCurrentProject: Bool {
        guard let project else { return false }
        return !project.roles.contains { isRunning($0.id) }
    }
    /// 删除当前项目的请求次数（只记内存）：由应用“文件”
    /// 菜单的 ⌘⌥⌫ 控制，工作台看到次数变了就弹确认框
    /// （写清分支、消息、卡数），确认后才删，不直接删。
    var deleteCurrentProjectRequest = 0

    /// 请求删除当前项目（Linear 删除项目的键盘入口）：
    /// 项目做完了、临时项目不用了 ⌘⌥⌫ 直接弹确认框，
    /// 不用先进项目设置找危险操作；不能删时什么都不
    /// 做、返回 false。⌘⇧⌫ 是删除当前分支，⌘⌥⌫ 是
    /// 删整个项目，所以一定先弹确认框写清要删多少。
    @discardableResult
    func requestDeleteCurrentProject() -> Bool {
        guard canDeleteCurrentProject else { return false }
        deleteCurrentProjectRequest += 1
        return true
    }
    /// 当前项目已完成的交接卡张数（Linear 清理已完成议题的
    /// 键盘入口）：已回传和已撤销的卡攒多了记录越来越长，
    /// 菜单里写清几张，一张都没有时清理项禁用，不用打开
    /// 交接面板翻到记录页数。和面板“清理已完成”同一口径。
    var finishedCardCount: Int {
        project?.cards.filter { [.returned, .cancelled].contains($0.status) }.count ?? 0
    }
    /// 清理已完成交接卡的请求次数（只记内存）：由应用“对话”
    /// 菜单的 ⌘⌥Z 控制，工作台看到次数变了就弹确认框
    /// （写清张数），确认后才清，不直接删。
    var clearFinishedCardsRequest = 0

    /// 请求清理当前项目已完成的交接卡（Linear 清理已完成
    /// 议题的键盘入口）：记录攒长了 ⌘⌥Z 直接弹确认框，
    /// 不用打开交接面板、切到记录页再点“清理已完成”；
    /// 一张已完成的都没有时什么都不做、返回 false。
    /// ⌘⌥⇧Z 是清空当前对话，少按一个 ⇧ 是清理已完成卡。
    @discardableResult
    func requestClearFinishedCards() -> Bool {
        guard finishedCardCount > 0 else { return false }
        clearFinishedCardsRequest += 1
        return true
    }
    /// 当前分支能不能清空轮次记录：没选分支、或耗时统计
    /// 和最近轮次记录都已经是空的时菜单项禁用，和分支
    /// 设置里“清空轮次记录”同一口径。
    var canClearCurrentTurnHistory: Bool {
        guard let role else { return false }
        return role.turnStats != nil || !role.recentTurns.isEmpty
    }
    /// 清空当前分支轮次记录的请求次数（只记内存）：由应用
    /// “对话”菜单的 ⌘⇧0 控制，工作台看到次数变了就弹
    /// 确认框，确认后才清，不直接删。
    var clearCurrentTurnHistoryRequest = 0

    /// 请求清空当前分支轮次记录（Linear 清空统计的键盘
    /// 入口）：换了模型、换了做法想从干净基线重新算时
    /// ⌘⇧0 直接弹确认框，不用先进分支设置找“清空轮次
    /// 记录”；已经是空的时什么都不做、返回 false。
    /// 0 是清零，⌘⌥0 是回主业务，多按一个 ⇧ 是清记录。
    @discardableResult
    func requestClearCurrentTurnHistory() -> Bool {
        guard canClearCurrentTurnHistory else { return false }
        clearCurrentTurnHistoryRequest += 1
        return true
    }
    /// 引用最后一条 AI 回复的请求次数（只记内存）：由应用“对话”
    /// 菜单的 ⌘⌥⇧Q 控制，对话视图看到次数变了就把最后一条回复
    /// 按引用块插进输入框，和点回复旁的引用按钮同一条路。
    var quoteLastReplyRequest = 0
    /// 最后一条消息操作的请求（只记内存）：由应用“对话”菜单的
    /// ⌘⌥Q 等快捷键控制，对话视图看到请求变了就做对应动作，
    /// 和点消息旁的按钮同一条路。
    var lastMessageRequest = LastMessageRequest()
    /// 对话头操作的请求（只记内存）：由应用“对话”菜单的
    /// ⌘⌥⇧F 等快捷键控制，对话视图看到请求变了就切换对应
    /// 状态，和点对话头按钮同一条路。
    var conversationHeaderRequest = ConversationHeaderRequest()

    /// 当前分支能不能切换只看收藏：没选分支时对话视图不在，
    /// 菜单项跟着禁用。
    var canToggleStarredOnly: Bool { role != nil }

    /// 请求切换只看收藏（Slack 星标筛选的键盘入口）：长对话
    /// 里只想看星标过的要点时 ⌘⌥⇧F 直接切换，不用摸到对话
    /// 头的星标按钮；⌘⇧F 是全局搜索，多按一个 ⌥ 是本对话
    /// 的收藏筛选。没选分支时什么都不做、返回 false。
    @discardableResult
    func requestToggleStarredOnly() -> Bool {
        guard canToggleStarredOnly else { return false }
        conversationHeaderRequest = ConversationHeaderRequest(
            counter: conversationHeaderRequest.counter + 1, action: .starredOnly)
        return true
    }

    /// 当前分支能不能循环切换发言人筛选：同只看收藏，没选
    /// 分支时菜单项禁用。
    var canCycleSpeakerFilter: Bool { role != nil }

    /// 请求循环切换发言人筛选（Slack 筛选循环的键盘入口）：
    /// 只看我的口令、只看 AI 回复、只看交接来回切时
    /// ⌘⌥⇧V 一档一档往下走，不用开对话头的筛选菜单；
    /// 没选分支时什么都不做、返回 false。
    @discardableResult
    func requestCycleSpeakerFilter() -> Bool {
        guard canCycleSpeakerFilter else { return false }
        conversationHeaderRequest = ConversationHeaderRequest(
            counter: conversationHeaderRequest.counter + 1, action: .speakerFilter)
        return true
    }

    /// 当前分支有没有需要折叠的长消息：没有时展开全部没有
    /// 意义，菜单项跟着禁用，和对话头按钮同一口径（对话头
    /// 按筛选后的消息算，这里按本分支全部消息算，被筛选藏
    /// 起来的长消息也算有，按下去切换状态不丢）。
    var canExpandLongMessages: Bool {
        role.map { MessageFold.anyNeedsFold($0.messages.map(\.text)) } ?? false
    }

    /// 请求展开 / 收起全部长消息（ChatGPT 展开全部的键盘
    /// 入口）：翻旧对话复盘时 ⌘⌥⇧L 一次全展开、再按收回，
    /// 不用摸到对话头按钮；⌘⇧L 是口令模板，多按一个 ⌥
    /// 是长消息。没有长消息时什么都不做、返回 false。
    @discardableResult
    func requestToggleExpandLongMessages() -> Bool {
        guard canExpandLongMessages else { return false }
        conversationHeaderRequest = ConversationHeaderRequest(
            counter: conversationHeaderRequest.counter + 1, action: .expandLongMessages)
        return true
    }

    /// 当前分支有没有今天以前的日子：只有今天一天时一键
    /// 折起没有意义，菜单项跟着禁用，和对话头按钮同一
    /// 口径（对话头按筛选后的消息算，这里按本分支全部
    /// 消息算）。
    var canCollapseOldDays: Bool {
        role.map { DayCollapse.hasOldDay(in: $0.messages) } ?? false
    }

    /// 请求折起 / 展开全部旧日子（Notion 折叠分区的键盘
    /// 入口）：长对话跨了好几天时 ⌘⌥⇧D 一次把旧日子全
    /// 折起来只留今天，再按全展开，不用摸到对话头按钮；
    /// ⌘⇧D 是诊断日志，多按一个 ⌥ 是旧日子。没有旧日子
    /// 时什么都不做、返回 false。
    @discardableResult
    func requestToggleCollapseOldDays() -> Bool {
        guard canCollapseOldDays else { return false }
        conversationHeaderRequest = ConversationHeaderRequest(
            counter: conversationHeaderRequest.counter + 1, action: .collapseOldDays)
        return true
    }

    /// 当前对话有没有可复制的全文：一条消息都没有时复制
    /// 出来只有标题，菜单项跟着禁用。
    var canCopyConversation: Bool {
        role.map { !$0.messages.isEmpty } ?? false
    }

    /// 请求复制当前对话全文（ChatGPT 复制对话的键盘入口）：
    /// 整段对话贴进周报或复盘时 ⌘⌥⇧W 直接进剪贴板，
    /// 不用摸到对话头的复制按钮；复制的就是导出 Markdown
    /// 同一份内容，复制后对话头按钮短暂变“已复制”和点
    /// 按钮同一反馈。没有消息时什么都不做、返回 false。
    @discardableResult
    func requestCopyConversation() -> Bool {
        guard canCopyConversation else { return false }
        conversationHeaderRequest = ConversationHeaderRequest(
            counter: conversationHeaderRequest.counter + 1, action: .copyConversation)
        return true
    }
    /// 输入框与会话操作的请求（只记内存）：由应用“对话”菜单的
    /// ⌘⌥⇧B 等快捷键控制，对话视图看到请求变了就做对应动作，
    /// 和点输入框旁的按钮同一条路。
    var composerRequest = ComposerRequest()

    /// 当前分支还能不能添加附件：没选分支、已归档（输入框
    /// 不在）或草稿附件已满 8 个时菜单项禁用，和输入框旁
    /// 回形针按钮同一口径；正在发送附件时对话视图还会再拦。
    var canAddAttachment: Bool {
        guard let role, !role.archived else { return false }
        return (attachmentDrafts[role.id]?.count ?? 0) < AttachmentDraft.maximumCount
    }

    /// 请求添加附件（Slack / ChatGPT 添加附件的键盘入口）：
    /// 截图和日志贴进任务卡是每天的事，⌘⌥⇧B 直接弹文件
    /// 选择面板，不用摸到输入框旁的回形针；⌘⇧A 是附件
    /// 一览，多按一个 ⌥ 换成 B 是往输入框里加。不能添加
    /// 时什么都不做、返回 false。
    @discardableResult
    func requestAddAttachment() -> Bool {
        guard canAddAttachment else { return false }
        composerRequest = ComposerRequest(
            counter: composerRequest.counter + 1, action: .addAttachment)
        return true
    }
    /// 当前分支能不能切换输入框 Markdown 预览：没选分支或
    /// 已归档（输入框不在）时菜单项禁用；正在发送附件时
    /// 对话视图还会再拦，和预览按钮同一口径。
    var canToggleComposerPreview: Bool {
        guard let role else { return false }
        return !role.archived
    }

    /// 请求切换输入框 Markdown 预览（GitHub 评论框预览的
    /// 键盘入口）：口令里的代码块和列表发出前 ⌘⌥V 看一眼
    /// 渲染效果，再按回到编辑，不用摸到输入框旁的预览
    /// 按钮；⌘⌥⇧V 是发言人筛选，少按一个 ⇧ 是预览。
    /// 不能切换时什么都不做、返回 false。
    @discardableResult
    func requestToggleComposerPreview() -> Bool {
        guard canToggleComposerPreview else { return false }
        composerRequest = ComposerRequest(
            counter: composerRequest.counter + 1, action: .composerPreview)
        return true
    }
    /// 当前分支草稿附件有几张：「对话」菜单里写出来，
    /// 清之前知道会清掉几张；没选分支时是 0。
    var draftAttachmentCount: Int {
        role.map { attachmentDrafts[$0.id]?.count ?? 0 } ?? 0
    }

    /// 当前分支有没有可移除的草稿附件：一张都没有时
    /// 菜单项禁用，和草稿附件条的“全部移除”同一口径。
    var canClearDraftAttachments: Bool { draftAttachmentCount > 0 }

    /// 请求移除全部草稿附件（Slack 清空待发附件的键盘
    /// 入口）：贴了多张截图又都不想要时 ⌘⌥⇧⌫ 一次清掉，
    /// 不用一张张点 ×、也不用摸到草稿条尾的“全部移除”；
    /// 只清草稿，已发出去的附件不受影响。正在发送附件
    /// 时对话视图会拦住，免得发送失败后草稿也没了。
    /// 没有草稿时什么都不做、返回 false。
    @discardableResult
    func requestClearDraftAttachments() -> Bool {
        guard canClearDraftAttachments else { return false }
        composerRequest = ComposerRequest(
            counter: composerRequest.counter + 1, action: .clearDraftAttachments)
        return true
    }
    /// 当前分支有没有可清空的草稿文本：没选分支、已
    /// 归档（输入框不在）或草稿只有空白时菜单项禁用，
    /// 和复制当前分支草稿同一口径。
    var canClearCurrentDraft: Bool {
        guard let role, !role.archived else { return false }
        return currentDraftText != nil
    }

    /// 请求清空当前草稿（Slack 丢弃草稿的键盘入口）：
    /// 口令写了一半发现方向不对、或引用错了原文时
    /// ⌘⌥⇧; 一次清掉输入框，不用点进输入框全选删除；
    /// 草稿附件和排队消息不受影响。正在发送附件时对
    /// 话视图会拦住。没有草稿时什么都不做、返回
    /// false。⌘⌥; 是复制全部排队消息，多按一个 ⇧
    /// 是清空草稿。
    @discardableResult
    func requestClearCurrentDraft() -> Bool {
        guard canClearCurrentDraft else { return false }
        composerRequest = ComposerRequest(
            counter: composerRequest.counter + 1, action: .clearDraft)
        return true
    }
    /// 当前分支能不能刷新原生会话：绑了 Codex / Claude
    /// 会话、且没在执行时才有可刷的，和对话头刷新按钮
    /// 同一口径；自配模型没有原生会话历史，不给刷。
    var canRefreshSession: Bool {
        guard let role, role.provider != .compatible,
              role.sessionID?.trimmed.isEmpty == false else { return false }
        return !isRunning(role.id)
    }

    /// 请求刷新当前分支会话（VS Code 刷新视图的键盘
    /// 入口）：在终端里接着这个会话聊了几句、或怀疑
    /// 历史没同步时，⌘⌥R 重新读一遍原生历史，不用
    /// 摸到对话头的刷新按钮；正在执行或正在刷新时
    /// 对话视图会拦住。不能刷新时什么都不做、返回
    /// false。
    @discardableResult
    func requestRefreshSession() -> Bool {
        guard canRefreshSession else { return false }
        composerRequest = ComposerRequest(
            counter: composerRequest.counter + 1, action: .refreshSession)
        return true
    }
    /// 当前分支能不能打开会话选择器：Codex / Claude 分支
    /// 才有已有会话可绑，自配模型没有原生会话；已归档或
    /// 正在执行时不给换，保存分支本来就拦正在执行的。
    var canOpenSessionPicker: Bool {
        guard let role, role.provider != .compatible, !role.archived else { return false }
        return !isRunning(role.id)
    }
    /// 打开会话选择器的请求次数（只记内存）：由应用“对话”
    /// 菜单的 ⌘⌥/ 控制，工作台看到次数变了就弹当前分支
    /// 的会话选择器，和分支设置里“选择会话…”同一张表。
    var showSessionPickerRequest = 0

    /// 请求打开当前分支的会话选择器（VS Code 切换会话的
    /// 键盘入口）：在终端里新开的 Codex / Claude 会话想
    /// 接到这一支上时 ⌘⌥/ 直接弹选择器，不用先进分支
    /// 设置再点“选择会话…”；不能打开时什么都不做、返回
    /// false。⌘/ 是快捷键一览，多按一个 ⌥ 是选会话。
    @discardableResult
    func requestSessionPicker() -> Bool {
        guard canOpenSessionPicker else { return false }
        showSessionPickerRequest += 1
        return true
    }

    /// 把一个分支绑到已有会话上（传 nil 是解除绑定）：会话
    /// 选择器里选完直接落盘，不用再回分支设置点“保存”；
    /// 走 saveRole 同一条路，会话已被别的分支绑了、正在
    /// 执行等情况照常拦下并报错。绑的还是原来那个会话时
    /// 什么都不做、返回 false。
    @discardableResult
    func bindSession(_ sessionID: String?, for roleID: UUID) -> Bool {
        guard var role = project?.role(roleID) else { return false }
        let next = sessionID?.trimmed
        let normalized = (next?.isEmpty == false) ? next : nil
        guard role.sessionID != normalized else { return false }
        role.sessionID = normalized
        return saveRole(role)
    }
    /// 当前分支能不能解除会话绑定：绑着 Codex / Claude
    /// 会话、且没在执行时才有可解的，和会话选择器里
    /// “解除绑定”同一口径；没绑会话时菜单项是灰的。
    var canUnbindCurrentSession: Bool {
        guard let role, role.sessionID?.trimmed.isEmpty == false else { return false }
        return !isRunning(role.id)
    }

    /// 解除当前分支的会话绑定（VS Code 断开会话的键盘
    /// 入口）：绑错会话、或这个会话在 CLI 里已经删了时
    /// ⌘⌥\\ 直接解掉，不用先进会话选择器再点“解除
    /// 绑定”；解完下一条消息会新建会话。没绑或正在
    /// 执行时什么都不做、返回 false。
    @discardableResult
    func unbindCurrentSession() -> Bool {
        guard canUnbindCurrentSession, let role else { return false }
        return bindSession(nil, for: role.id)
    }
    /// 导出当前分支配置的请求次数（只记内存）：由应用
    /// “对话”菜单的 ⌘⌥` 控制，工作台看到次数变了就弹
    /// 保存面板写配置文本文件。
    var exportRoleConfigRequest = 0

    /// 请求导出当前分支配置为文件（VS Code 导出设置的
    /// 键盘入口）：配置要留档、发给别人照着建分支时
    /// ⌘⌥` 直接弹保存面板，不用先进分支设置点“导出
    /// 配置…”；没选分支时什么都不做、返回 false。
    @discardableResult
    func requestExportCurrentRoleConfig() -> Bool {
        guard role != nil else { return false }
        exportRoleConfigRequest += 1
        return true
    }
    /// 打开当前分支设置的请求次数（只记内存）：由应用“对话”
    /// 菜单的 ⌘⌥, 控制，工作台看到次数变了就弹当前分支的
    /// 设置表单，和侧边栏右键“分支设置…”同一张表单。
    var showRoleSettingsRequest = 0

    /// 请求打开当前分支设置（VS Code 打开当前文件设置的键盘
    /// 思路）：改模型、提示词、备注时 ⌘⌥, 直接弹表单，不用
    /// 回侧边栏右键找；没选分支时什么都不做、返回 false，
    /// 菜单项跟着禁用。
    @discardableResult
    func requestRoleSettings() -> Bool {
        guard role != nil else { return false }
        showRoleSettingsRequest += 1
        return true
    }
    /// 当前项目工作目录的 URL（VS Code 在 Finder 中打开的键盘
    /// 思路）：项目目录是每天都要打开的地方，⌘⌥⇧O 直接在
    /// Finder 里打开，不用先开项目菜单再点；没选项目或目录
    /// 为空时为 nil，菜单项跟着禁用。真正打开由界面层调
    /// NSWorkspace，这里只给地址，方便测试。
    var currentProjectDirectoryURL: URL? {
        guard let directory = project?.directory.trimmed, !directory.isEmpty else { return nil }
        return URL(fileURLWithPath: directory)
    }
    /// 当前项目能不能在终端中打开（VS Code 在终端中打开的
    /// 键盘思路）：项目目录是每天都要进去跑命令的地方，
    /// ⌘⌥T 直接在终端开一个窗口，不用先开项目菜单再点
    /// “在终端中打开”、也不用先开终端再 cd；没选项目或
    /// 目录为空时菜单项禁用，和 Finder 打开同一口径。
    /// 真正打开由界面层调 NSWorkspace 指定终端，这里只
    /// 判断能不能开，方便测试。
    var canOpenProjectInTerminal: Bool { currentProjectDirectoryURL != nil }
    /// 打开当前项目设置的请求次数（只记内存）：由应用“文件”
    /// 菜单的 ⌘⌥⇧, 控制，工作台看到次数变了就弹当前项目的
    /// 设置表单，和项目菜单“项目设置…”同一张表单。
    var showProjectSettingsRequest = 0

    /// 请求打开当前项目设置（VS Code 打开工作区设置的键盘
    /// 思路）：改项目名、工作目录、备注时 ⌘⌥⇧, 直接弹
    /// 表单，不用开项目菜单找；没选项目时什么都不做、返回
    /// false，菜单项跟着禁用。⌘, 是模型设置、⌘⌥, 是当前
    /// 分支设置，再多按一个 ⇧ 是当前项目的。
    @discardableResult
    func requestProjectSettings() -> Bool {
        guard project != nil else { return false }
        showProjectSettingsRequest += 1
        return true
    }
    /// 导出整个项目为 Markdown 的请求次数（只记内存）：由
    /// 应用“文件”菜单的 ⌘⌥⇧X 控制，工作台看到次数变了就
    /// 走现成的导出保存面板，和项目菜单“导出整个项目为
    /// Markdown…”同一份内容。
    var exportProjectRequest = 0

    /// 请求导出整个项目（Notion 导出整个工作区的键盘入口）：
    /// 全部支的对话存一个 Markdown 文件归档时 ⌘⌥⇧X 直接
    /// 弹保存面板，不用开项目菜单找；没选项目时什么都不
    /// 做、返回 false，菜单项跟着禁用。⌘⇧X 是导出当前
    /// 对话，多按一个 ⌥ 是整个项目。
    @discardableResult
    func requestExportProject() -> Bool {
        guard project != nil else { return false }
        exportProjectRequest += 1
        return true
    }
    /// 当前项目工作目录的路径文本（VS Code 复制路径的键盘
    /// 思路）：把目录路径贴进终端 cd、贴进任务卡时
    /// ⌘⌥⇧P 直接进剪贴板，不用开项目菜单点“复制工作
    /// 目录路径”；没选项目或目录为空时为 nil，菜单项
    /// 跟着禁用。和 Finder 打开同一口径，复制的就是存
    /// 下来的目录。
    var currentProjectDirectoryPath: String? {
        currentProjectDirectoryURL?.path
    }
    /// 当前项目的名字（Finder / VS Code 复制名称的键盘
    /// 思路）：写周报、建同名目录、贴进任务卡时 ⌘⌥N
    /// 直接进剪贴板，不用开项目菜单点“复制项目名”；
    /// 没选项目时为 nil，菜单项跟着禁用。复制的就是
    /// 存下来的名字，菜单点完即关、没有已复制反馈，
    /// 和复制工作目录路径同一口径。
    var currentProjectName: String? { project?.name }
    /// 当前项目的 Git 分支名（VS Code 状态栏点分支名的
    /// 键盘思路）：侧边栏已经显示当前分支，写提交信息、
    /// 提 PR、贴进任务卡时 ⌘⌥G 直接进剪贴板，不用开
    /// 项目菜单点“复制 Git 分支名”、也不用对着那行字
    /// 敲；没选项目或不是 Git 仓库时为 nil，菜单项跟着
    /// 禁用。现读 .git/HEAD，和侧边栏显示同一口径，
    /// 外部终端切了分支复制的也是新分支。
    var currentProjectGitBranch: String? {
        project.flatMap { GitBranch.current(in: $0.directory) }
    }
    /// 整个项目写成 Markdown（Notion 复制整个工作区的
    /// 键盘入口）：整份贴进周报或复盘时 ⌘⌥W 直接进
    /// 剪贴板，不用开项目菜单点“复制整个项目为
    /// Markdown”、也不用先走保存面板存文件再打开抄；
    /// 复制的就是导出整个项目同一份内容。没选项目时
    /// 为 nil，菜单项跟着禁用；正文只在点的时候算，
    /// 菜单禁用判断不白算一整份。
    func currentProjectMarkdown() -> String? {
        project.map { ConversationExport.projectMarkdown(project: $0) }
    }
    /// 当前分支的名字（Finder / VS Code 复制名称的键盘
    /// 思路）：写文档、汇报里提这个分支时 ⌘⌥B 直接进
    /// 剪贴板，不用回侧边栏右键点“复制分支名”；没选
    /// 分支时为 nil，菜单项跟着禁用。⌘B 是隐藏/显示
    /// 侧边栏，多按一个 ⌥ 是分支名。菜单点完即关、
    /// 没有已复制反馈，和复制项目名同一口径。
    var currentRoleName: String? { role?.name }
    /// 当前分支的配置文本（VS Code 复制设置的键盘思路）：
    /// 同一个分支的配置要在别的项目里再建一条时 ⌘⌥C
    /// 整段进剪贴板，贴过去对照着建，不用回侧边栏右键
    /// 点“复制配置”、也不用先进分支设置；复制的就是
    /// 侧边栏右键同一份文本。没选分支时为 nil，菜单项
    /// 跟着禁用；正文只在点的时候算。
    func currentRoleConfigText() -> String? {
        role.map { RoleConfigText.summary(for: $0) }
    }
    /// 当前分支绑定的原生会话 ID（VS Code 复制会话标识的
    /// 键盘思路）：去终端里按 ID 恢复 Codex / Claude 会话
    /// 时 ⌘⌥S 直接进剪贴板，不用回侧边栏右键点“复制
    /// 会话 ID”、也不用先进分支设置；没选分支或还没绑
    /// 会话时为 nil，菜单项跟着禁用。复制的是去掉首尾
    /// 空白的 ID，和侧边栏右键同一口径。
    var currentRoleSessionID: String? {
        guard let sessionID = role?.sessionID?.trimmed, !sessionID.isEmpty else { return nil }
        return sessionID
    }
    /// 能不能导出数据备份（Time Machine / Notion 导出工作区的
    /// 键盘入口）：换电脑、重装前 ⌘⌥E 直接弹保存面板导一份
    /// JSON，不用先开“文件”菜单找；一个项目都没有时导出来
    /// 是空的，菜单项跟着禁用。从备份恢复不设这个限制，
    /// 没数据时正是要恢复的时候。
    var canExportBackup: Bool { !data.projects.isEmpty }
    /// 当前项目的备注（Notion 复制页面说明的键盘思路）：
    /// 备注里写着这个项目是干嘛的，贴进汇报或交接文档
    /// 时 ⌘⌥P 直接进剪贴板，不用开项目菜单点“复制项目
    /// 备注”、也不用先进项目设置对着文本框选；没选项目
    /// 或没写备注时为 nil，菜单项跟着禁用。复制的是去掉
    /// 首尾空白的备注，和项目菜单右键同一口径。
    var currentProjectNote: String? {
        guard let note = project?.note.trimmed, !note.isEmpty else { return nil }
        return note
    }
    /// 当前分支的备注（Notion 复制页面说明的键盘思路）：
    /// 备注里写着这个分支负责什么，贴进汇报或交接文档
    /// 时 ⌘⌥A 直接进剪贴板，不用回侧边栏右键点“复制
    /// 分支备注”、也不用先进分支设置对着文本框选；没选
    /// 分支或没写备注时为 nil，菜单项跟着禁用。复制的
    /// 是去掉首尾空白的备注，和侧边栏右键同一口径。
    var currentRoleNote: String? {
        guard let note = role?.note.trimmed, !note.isEmpty else { return nil }
        return note
    }
    /// 当前分支用的模型名（VS Code 复制模型标识的键盘
    /// 思路）：汇报里写这一支用的什么模型、贴进配置
    /// 对照时 ⌘⇧B 直接进剪贴板，不用回侧边栏右键点
    /// “复制模型名”、也不用先进分支设置对着模型菜单
    /// 抄；没选分支或模型为空时为 nil，菜单项跟着
    /// 禁用。⌘⌥M 是切换到下一个模型，⌘⇧B 是
    /// 复制当前这个。复制的是去掉首尾空白的模型名，
    /// 和侧边栏右键同一口径。
    var currentRoleModelName: String? {
        guard let model = role?.model.trimmed, !model.isEmpty else { return nil }
        return model
    }
    /// 当前分支的对话概览一行（Linear / GitHub 统计行
    /// 的键盘思路）：汇报里写这一支攒了多少条消息、多少
    /// 个附件、几条收藏时 ⌘⌥' 直接进剪贴板，不用先进
    /// 分支设置点“复制对话概览”；没选分支或一条消息都
    /// 没有时为 nil，菜单项跟着禁用。和分支设置里同一
    /// 份 RoleOverview 文案。
    var currentRoleOverviewText: String? {
        guard let role, !role.messages.isEmpty else { return nil }
        return RoleOverview.summary(for: role)
    }
    /// 当前分支的轮次耗时一行（GitHub Actions 运行耗
    /// 时复制的键盘思路）：汇报里写这一支跑了几轮、平
    /// 均多久、最长多久时 ⌘⌥⇧= 直接进剪贴板，不用先
    /// 进分支设置右键复制；没选分支或还没跑完过一轮
    /// 时为 nil，菜单项跟着禁用。和分支设置里同一份
    /// TurnStats.summary。⌘⌥= 是重置面板宽度，多按一
    /// 个 ⇧ 是复制耗时。
    var currentRoleTurnStatsText: String? {
        role?.turnStats?.summary
    }
    /// 当前项目轮次耗时（GitHub Actions 运行耗时按项
    /// 目汇总的键盘思路）：汇报里写这个项目各支跑了
    /// 几轮、平均多久时 ⌃⌘W 直接进剪贴板，一支一
    /// 行，不用逐支切过去进分支设置右键复制；每行
    /// 是分支名加同一份 TurnStats.summary，只含有跑
    /// 完过一轮的支。没选项目或一支都没跑完过时为
    /// nil，菜单项跟着禁用。⌘⌥⇧= 是当前分支，这个
    /// 键是整个项目；W 记耗时（Wait）。
    var currentProjectTurnStatsText: String? {
        guard let project else { return nil }
        let lines = project.roles.compactMap { role -> String? in
            guard let summary = role.turnStats?.summary else { return nil }
            return "\(role.name)：\(summary)"
        }
        guard !lines.isEmpty else { return nil }
        return lines.joined(separator: "\n")
    }
    /// 全部项目有轮次耗时的分支总数：「对话」菜单里
    /// 写出来，复制前知道会抄走几支的耗时。
    var allProjectsTurnStatsCount: Int {
        data.projects.reduce(0) { total, project in
            total + project.roles.filter { $0.turnStats?.summary != nil }.count
        }
    }

    /// 全部项目轮次耗时（GitHub Actions 运行耗时跨仓
    /// 库汇总的键盘思路）：周报里一口气写几个项目各
    /// 支跑了几轮、平均多久时 ⌃⌘Y 直接进剪贴板，一
    /// 个项目一段、段内一支一行，不用逐个切项目复
    /// 制；每行和当前项目同一份 TurnStats.summary，
    /// 只含有跑完过一轮的支和项目。一支都没跑完过
    /// 时为 nil，菜单项跟着禁用。⌃⌘W 是当前项目，
    /// 这个键是全部项目。
    var allProjectsTurnStatsText: String? {
        let sections = data.projects.compactMap { project -> String? in
            let lines = project.roles.compactMap { role -> String? in
                guard let summary = role.turnStats?.summary else { return nil }
                return "\(role.name)：\(summary)"
            }
            guard !lines.isEmpty else { return nil }
            return "# \(project.name) — 轮次耗时\n\n" + lines.joined(separator: "\n")
        }
        guard !sections.isEmpty else { return nil }
        return sections.joined(separator: "\n\n")
    }
    /// 当前分支最近轮次记录条数：「对话」菜单里写出
    /// 来，复制前知道会抄走几条；没选分支时是 0。
    var currentRoleRecentTurnCount: Int {
        role?.recentTurns.count ?? 0
    }

    /// 当前分支全部最近轮次记录（GitHub Actions 运行
    /// 列表复制的键盘思路）：这一支最近稳不稳要整份贴
    /// 进汇报时 ⌘⌥⇧- 直接进剪贴板，不用先进分支设置
    /// 点“复制全部”；和分支设置同一份 TurnLog.text，
    /// 一行一条、最新在上。没选分支或一条记录都没有
    /// 时为 nil，菜单项跟着禁用。⌘⌥- 是切换到上一个
    /// 模型，多按一个 ⇧ 是复制最近轮次。
    var currentRoleRecentTurnsText: String? {
        guard let role, !role.recentTurns.isEmpty else { return nil }
        return TurnLog.text(role.recentTurns)
    }
    /// 当前分支附件总数：「对话」菜单里写出来，复制
    /// 清单前知道会抄走几个；没选分支时是 0。
    var currentRoleAttachmentCount: Int {
        guard let role else { return 0 }
        return BranchAttachments.collect(from: role.messages).count
    }

    /// 当前分支附件清单 Markdown（Slack 文件浏览复制
    /// 清单的键盘思路）：汇报里列这一支发过哪些文件
    /// 时 ⌘⇧\ 直接进剪贴板，不用先开附件一览再点复
    /// 制；和一览复制同一份 BranchAttachments.markdown，
    /// 名字、大小、谁发的和所在消息首行一起带上。一
    /// 个附件都没有时为 nil，菜单项跟着禁用。⌘⇧A 是
    /// 打开附件一览，⌘⇧\ 是整份清单抄走。
    /// 当前项目全部支的最近轮次记录总数：「对话」菜
    /// 单里写出来，复制前知道会抄走几条；没选项目时
    /// 是 0。
    var currentProjectRecentTurnCount: Int {
        guard let project else { return 0 }
        return project.roles.reduce(0) { $0 + $1.recentTurns.count }
    }

    /// 当前项目最近轮次记录（GitHub Actions 运行列表
    /// 按项目收窄的键盘思路）：汇报里写这个项目各支
    /// 最近稳不稳时 ⌃⌘R 直接进剪贴板，一支一段，不
    /// 用逐支切过去进分支设置点“复制全部”；每段是分
    /// 支名标题加 TurnLog.text，一行一条、最新在
    /// 上，只含有一条记录以上的支。一条记录都没有时
    /// 为 nil，菜单项跟着禁用。⌘⌥⇧- 是当前分支，这
    /// 个键是整个项目；R 记轮次记录（Record）。
    var currentProjectRecentTurnsText: String? {
        guard let project else { return nil }
        let sections = project.roles.compactMap { role -> String? in
            guard !role.recentTurns.isEmpty else { return nil }
            return "# \(role.name) — 最近轮次记录\n\n\(TurnLog.text(role.recentTurns))"
        }
        guard !sections.isEmpty else { return nil }
        return sections.joined(separator: "\n\n")
    }

    /// 全部项目全部支的最近轮次记录总数：「对话」
    /// 菜单里写出来，复制前知道会抄走几条。
    var allProjectsRecentTurnCount: Int {
        data.projects.reduce(0) { total, project in
            total + project.roles.reduce(0) { $0 + $1.recentTurns.count }
        }
    }

    /// 全部项目最近轮次记录（GitHub Actions 运行列
    /// 表跨仓库汇总的键盘思路）：周报里一口气写几个
    /// 项目各支最近稳不稳时 ⌃⌘L 直接进剪贴板，一
    /// 个项目一段、段内一支一节，不用逐个切项目复
    /// 制；每节和当前项目同一份 TurnLog.text，一行
    /// 一条、最新在上，只含有一条记录以上的支和项
    /// 目。一条记录都没有时为 nil，菜单项跟着禁
    /// 用。⌃⌘R 是当前项目，这个键是全部项目；L 记
    /// 记录（Log）。
    var allProjectsRecentTurnsText: String? {
        let sections = data.projects.compactMap { project -> String? in
            let roles = project.roles.compactMap { role -> String? in
                guard !role.recentTurns.isEmpty else { return nil }
                return "## \(role.name)\n\n\(TurnLog.text(role.recentTurns))"
            }
            guard !roles.isEmpty else { return nil }
            return "# \(project.name) — 最近轮次记录\n\n" + roles.joined(separator: "\n\n")
        }
        guard !sections.isEmpty else { return nil }
        return sections.joined(separator: "\n\n")
    }

    var currentRoleAttachmentsMarkdown: String? {
        guard let role else { return nil }
        let entries = BranchAttachments.collect(from: role.messages)
        guard !entries.isEmpty else { return nil }
        return BranchAttachments.markdown(entries: entries, roleName: role.name)
    }
    /// 当前项目全部支的附件总数：「对话」菜单里写出
    /// 来，复制清单前知道会抄走几个；没选项目时是 0。
    var currentProjectAttachmentCount: Int {
        guard let project else { return 0 }
        return project.roles.reduce(0) {
            $0 + BranchAttachments.collect(from: $1.messages).count
        }
    }

    /// 当前项目附件清单 Markdown（Slack 文件浏览按项
    /// 目收窄的键盘思路）：汇报里列这个项目各支发过
    /// 哪些文件时 ⌃⌘A 直接进剪贴板，一支一段，不用
    /// 逐支切过去开附件一览复制；每段和当前分支同一
    /// 份 BranchAttachments.markdown，只含有附件的
    /// 支。一个附件都没有时为 nil，菜单项跟着禁用。
    /// ⌘⇧\ 是当前分支，这个键是整个项目；A 记附件
    /// （Attachment）。
    var currentProjectAttachmentsMarkdown: String? {
        guard let project else { return nil }
        let sections = project.roles.compactMap { role -> String? in
            let entries = BranchAttachments.collect(from: role.messages)
            guard !entries.isEmpty else { return nil }
            return BranchAttachments.markdown(entries: entries, roleName: role.name)
        }
        guard !sections.isEmpty else { return nil }
        return sections.joined(separator: "\n")
    }
    /// 全部项目全部支的附件总数：「对话」菜单里写出
    /// 来，复制清单前知道会抄走几个。
    var allProjectsAttachmentCount: Int {
        data.projects.reduce(0) { total, project in
            total + project.roles.reduce(0) {
                $0 + BranchAttachments.collect(from: $1.messages).count
            }
        }
    }

    /// 全部项目附件清单 Markdown（Slack 文件浏览跨工
    /// 作区汇总的键盘思路）：汇报里列几个项目各支发
    /// 过哪些文件时 ⌃⌘B 直接进剪贴板，一个项目一
    /// 段、段内一支一节，不用逐个切项目复制；每节
    /// 和当前分支同一份 BranchAttachments.markdown，
    /// 只含有附件的支和项目。一个附件都没有时为
    /// nil，菜单项跟着禁用。⌃⌘A 是当前项目，这个
    /// 键是全部项目。
    var allProjectsAttachmentsMarkdown: String? {
        let sections = data.projects.compactMap { project -> String? in
            let roles = project.roles.compactMap { role -> String? in
                let entries = BranchAttachments.collect(from: role.messages)
                guard !entries.isEmpty else { return nil }
                return BranchAttachments.markdown(entries: entries, roleName: role.name)
            }
            guard !roles.isEmpty else { return nil }
            return "# \(project.name) — 附件清单\n\n" + roles.joined(separator: "\n")
        }
        guard !sections.isEmpty else { return nil }
        return sections.joined(separator: "\n")
    }
    /// 当前项目的概览一行（Linear / GitHub 统计行的键盘
    /// 思路）：汇报里写这个项目攒了几个分支、多少条
    /// 消息、几张卡还等着审时 ⌘⇧Z 直接进剪贴板，不用
    /// 先进项目设置点“复制项目概览”；没选项目时为
    /// nil，菜单项跟着禁用。和项目设置里同一份
    /// ProjectOverview 文案。⌘⌥' 是当前分支对话概览，
    /// ⌘⇧Z 是整个项目。
    var currentProjectOverviewText: String? {
        project.map { ProjectOverview.summary(for: $0) }
    }

    /// 全部项目的概览文本（Linear / GitHub 统计行的
    /// 键盘思路）：周报里要一口气写几个项目各几个分
    /// 支、多少条消息、几张卡待确认时 ⌘⌥⇧3 直接进
    /// 剪贴板，一行一个项目，不用逐个切项目抄概览；
    /// 每行和项目设置同一份 ProjectOverview 文案，前
    /// 面带项目名。一个项目都没有时为 nil，菜单项跟
    /// 着禁用。⌘⇧Z 是当前项目，这个键是全部项目。
    var allProjectsOverviewText: String? {
        guard !data.projects.isEmpty else { return nil }
        return data.projects
            .map { "\($0.name)：\(ProjectOverview.summary(for: $0))" }
            .joined(separator: "\n")
    }

    /// 项目总数：「文件」菜单里写出来，复制全部项目
    /// 概览前知道会抄走几行。
    var projectTotalCount: Int { data.projects.count }
    /// 当前分支输入框里的草稿（Slack 草稿汇总的键盘
    /// 思路）：写了一半的口令想贴到别的分支或文档里
    /// 接着写时 ⌘⌥⇧G 直接进剪贴板，不用先点进输入框
    /// 全选复制；没选分支、没草稿或只有空白时为 nil，
    /// 菜单项跟着禁用。草稿每次按键都存进 UserDefaults，
    /// 这里读的就是存下来的那份，和侧边栏右键复制草稿
    /// 同一口径，复制原文不 trim。
    var currentDraftText: String? {
        guard let role else { return nil }
        let drafts = ComposerDrafts.load()
        guard ComposerDrafts.hasDraft(for: role.id, in: drafts) else { return nil }
        return drafts[role.id]
    }
    /// 全局搜索跳过去的那条消息：ConversationView 看到它就滚到那条消息，
    /// 滚完自己清掉；分支切换时先选分支再设它，免得旧对话里找不到。
    var jumpToMessageID: UUID? = nil
    /// 全局搜索跳过去的那张交接卡：等搜索面板关掉，工作台再把卡片详情页
    /// 弹出来；直接在搜索面板还开着时弹，SwiftUI 一次只能开一张面板。
    var pendingCardJump: UUID? = nil
    /// 打开分支时第一条未读消息的 id（只记内存）：对话视图在它上面画一条
    /// “N 条未读”分隔线；点开没有未读的分支时清掉，换分支时重新算。
    var unreadDividerID: UUID? = nil
    /// 分隔线上写的未读条数，和 unreadDividerID 一起记。
    var unreadDividerCount = 0

    /// 全局搜索跳到某张卡：先切到接收分支，记下要打开的卡，再关掉搜索面板；
    /// 面板关掉后工作台看到 pendingCardJump 就弹卡片详情。
    func jumpToCard(_ cardID: UUID, in roleID: UUID) {
        selectRole(roleID)
        pendingCardJump = cardID
        showGlobalSearch = false
    }

    /// 待处理总览里跳到某张卡：先切到它所在的项目、再切到接收分支，记下要
    /// 打开的卡，关掉总览面板；面板关掉后工作台看到 pendingCardJump 就弹详情。
    /// 全局搜索跨项目跳卡也走这里：两个面板同一时间只会开一张，两个开关一起
    /// 关掉没关系，免得从搜索面板跳过来时总览开关还留着。
    func jumpToCard(_ cardID: UUID, in projectID: UUID, to roleID: UUID) {
        select(projectID: projectID, roleID: roleID)
        pendingCardJump = cardID
        showPendingOverview = false
        showGlobalSearch = false
    }

    /// 全部项目里等着审的待确认卡总数：「前往」菜单里写出来，
    /// 一眼知道还积了几张，不用先打开待处理总览数。
    var pendingCardTotal: Int {
        data.projects.reduce(0) { $0 + $1.cards.count { $0.status == .pending } }
    }

    /// 当前项目等着审的待确认卡数：「文件」菜单里写
    /// 出来，复制清单前知道会抄走几张；没选项目时是 0。
    var currentProjectPendingCount: Int {
        project?.cards.count { $0.status == .pending } ?? 0
    }

    /// 当前项目的待确认清单 Markdown（GitHub 清单贴
    /// 汇报的键盘思路）：只想把这一个项目等着审的卡
    /// 贴进周报或发给别人时 ⌘⇧' 直接进剪贴板，不用
    /// 先开待处理总览、按项目筛完再点复制；和总览复
    /// 制同一份 PendingOverview.markdown，只是只取当
    /// 前项目一段。没有待确认卡时为 nil，菜单项跟着
    /// 禁用。⌘⌥' 是复制当前分支对话概览，多按一个
    /// ⇧ 是本项目待确认清单。
    var currentProjectPendingMarkdown: String? {
        guard let project, currentProjectPendingCount > 0 else { return nil }
        return PendingOverview.markdown(groups: PendingOverview.groups(projects: [project]))
    }

    /// 发给当前分支、等着审的待确认卡数：「文件」菜
    /// 单里写出来，复制清单前知道会抄走几张；没选分
    /// 支时是 0。
    var currentRolePendingCount: Int {
        guard let project, let role else { return 0 }
        return project.cards.count { $0.status == .pending && $0.target == role.id }
    }

    /// 当前分支的待确认清单 Markdown（GitHub 清单贴
    /// 汇报的键盘思路）：只想把发给这一支、等着审的
    /// 卡贴进周报或发给别人时 ⌃⌘P 直接进剪贴板，不
    /// 用先开待处理总览按接收分支筛完再点复制；和总
    /// 览复制同一份 PendingOverview.markdown，只是按
    /// 接收分支收窄到当前分支。没有待确认卡时为
    /// nil，菜单项跟着禁用。⌘⇧' 是本项目清单，这个
    /// 键是当前分支；P 记待确认（Pending）。
    var currentRolePendingMarkdown: String? {
        guard let project, let role, currentRolePendingCount > 0 else { return nil }
        return PendingOverview.markdown(
            groups: PendingOverview.groups(projects: [project], targetID: role.id))
    }

    /// 全部项目的待确认清单 Markdown（GitHub 清单贴
    /// 汇报的键盘思路）：周报里要写全部项目还积了几张
    /// 卡等着审时 ⌘⌥⇧' 直接进剪贴板，不用先开待处理
    /// 总览再点复制；和总览复制同一份
    /// PendingOverview.markdown，全部项目都写。没有待
    /// 确认卡时为 nil，菜单项跟着禁用。⌘⇧' 是本项目
    /// 清单，多按一个 ⌥ 是全部项目。
    var allPendingMarkdown: String? {
        guard pendingCardTotal > 0 else { return nil }
        return PendingOverview.markdown(groups: PendingOverview.groups(projects: data.projects))
    }

    /// 全部项目的超期待确认清单 Markdown（Linear 逾
    /// 期清单贴汇报的键盘思路）：周报里要写几张卡被
    /// 漏了超过一天时 ⌃⌘M 直接进剪贴板，不用先开待
    /// 处理总览只看超期再点复制；和总览只看超期后
    /// 复制同一份 PendingOverview.markdown，全部项
    /// 目都写。没有超期卡时为 nil，菜单项跟着禁用。
    /// ⌘⌥⇧' 是全部待确认清单，这个键只抄超期的。
    var allOverduePendingMarkdown: String? {
        guard overdueCardTotal > 0 else { return nil }
        return PendingOverview.markdown(
            groups: PendingOverview.groups(projects: data.projects, overdueOnly: true))
    }

    /// 当前项目超期的待确认卡数：「文件」菜单里写出
    /// 来，复制清单前知道会抄走几张；没选项目时是
    /// 0。超期口径和卡片行警告色同一条线。
    var currentProjectOverdueCount: Int {
        guard let project else { return 0 }
        return CardOverdue.overdue(cards: project.cards).count
    }

    /// 当前项目的超期待确认清单 Markdown（Linear 逾
    /// 期清单按项目收窄的键盘思路）：只想把手头项目
    /// 被漏的卡贴进周报时 ⌃⌘N 直接进剪贴板，不用先
    /// 开待处理总览按项目筛完再只看超期复制；和总
    /// 览同一份 PendingOverview.markdown，只取当前
    /// 项目一段、只留超期的。没有超期卡时为 nil，
    /// 菜单项跟着禁用。⌃⌘M 是全部项目清单，这个键
    /// 是当前项目。
    var currentProjectOverdueMarkdown: String? {
        guard let project, currentProjectOverdueCount > 0 else { return nil }
        return PendingOverview.markdown(
            groups: PendingOverview.groups(projects: [project], overdueOnly: true))
    }

    /// 发给当前分支、已经超期的待确认卡数：「文件」
    /// 菜单里写出来，复制清单前知道会抄走几张；没选
    /// 分支时是 0。超期口径和卡片行警告色同一条线。
    var currentRoleOverdueCount: Int {
        guard let project, let role else { return 0 }
        return CardOverdue.overdue(cards: project.cards).count { $0.target == role.id }
    }

    /// 当前分支的超期待确认清单 Markdown（Linear 逾
    /// 期清单按接收分支收窄的键盘思路）：只想把发给
    /// 这一支、被漏超过一天的卡贴进周报时 ⌃⌘K 直
    /// 接进剪贴板，不用先开待处理总览按接收分支筛
    /// 完再只看超期复制；和总览同一份
    /// PendingOverview.markdown，只取当前项目、只留
    /// 发给当前分支的超期卡。没有超期卡时为 nil，
    /// 菜单项跟着禁用。⌃⌘N 是当前项目清单，这个键
    /// 是当前分支。
    var currentRoleOverdueMarkdown: String? {
        guard let project, let role, currentRoleOverdueCount > 0 else { return nil }
        return PendingOverview.markdown(
            groups: PendingOverview.groups(projects: [project], overdueOnly: true,
                                           targetID: role.id))
    }

    /// 全部项目里验收还没勾完的待确认卡总数：「文
    /// 件」菜单里写出来，复制清单前知道会抄走几
    /// 张；没写验收、全勾完的不算，和总览只看验收未
    /// 完成同一条线。
    var uncheckedAcceptanceTotal: Int {
        data.projects.reduce(0) { total, project in
            total + project.cards.count {
                $0.status == .pending
                    && AcceptanceChecklist.hasUnchecked(
                        acceptance: $0.acceptance, checked: Set($0.checkedAcceptance))
            }
        }
    }

    /// 全部验收未完成清单 Markdown（Linear / GitHub
    /// 任务清单只看未完成项贴汇报的键盘思路）：周报
    /// 里要写几张卡验收还没勾完时 ⌃⌘V 直接进剪贴
    /// 板，不用先开待处理总览只看验收未完成再点复
    /// 制；和总览只看验收未完成复制同一份
    /// PendingOverview.markdown，全部项目都写。没
    /// 有验收未完成的卡时为 nil，菜单项跟着禁用。
    /// ⌘⌥⇧' 是全部待确认清单，这个键只抄验收没勾
    /// 完的。
    var allUncheckedAcceptanceMarkdown: String? {
        guard uncheckedAcceptanceTotal > 0 else { return nil }
        return PendingOverview.markdown(
            groups: PendingOverview.groups(projects: data.projects,
                                           uncheckedAcceptanceOnly: true))
    }

    /// 当前项目里验收还没勾完的待确认卡数：「文件」
    /// 菜单里写出来，复制清单前知道会抄走几张；没
    /// 选项目时是 0。没写验收、全勾完的不算，和总
    /// 览只看验收未完成同一条线。
    var currentProjectUncheckedAcceptanceCount: Int {
        guard let project else { return 0 }
        return project.cards.count {
            $0.status == .pending
                && AcceptanceChecklist.hasUnchecked(
                    acceptance: $0.acceptance, checked: Set($0.checkedAcceptance))
        }
    }

    /// 当前项目的验收未完成清单 Markdown（Linear /
    /// GitHub 任务清单未完成项按项目收窄的键盘思
    /// 路）：只想把手头项目验收还没勾完的卡贴进周
    /// 报时 ⌃⌘G 直接进剪贴板，不用先开待处理总览
    /// 按项目筛完再只看验收未完成复制；和总览同一
    /// 份 PendingOverview.markdown，只取当前项目
    /// 一段、只留验收没勾完的。没有这样的卡时为
    /// nil，菜单项跟着禁用。⌃⌘V 是全部项目清单，
    /// 这个键是当前项目。
    var currentProjectUncheckedAcceptanceMarkdown: String? {
        guard let project, currentProjectUncheckedAcceptanceCount > 0 else { return nil }
        return PendingOverview.markdown(
            groups: PendingOverview.groups(projects: [project],
                                           uncheckedAcceptanceOnly: true))
    }

    /// 派给当前分支、验收还没勾完的待确认卡数：
    /// 「文件」菜单里写出来，复制清单前知道会抄走
    /// 几张；没选分支时是 0。没写验收、全勾完的
    /// 不算，和总览只看验收未完成同一条线。
    var currentRoleUncheckedAcceptanceCount: Int {
        guard let project, let role else { return 0 }
        return project.cards.count {
            $0.status == .pending && $0.target == role.id
                && AcceptanceChecklist.hasUnchecked(
                    acceptance: $0.acceptance, checked: Set($0.checkedAcceptance))
        }
    }

    /// 当前分支的验收未完成清单 Markdown（Linear /
    /// GitHub 任务清单未完成项按接收方收窄的键盘
    /// 思路）：只想把派给这一支、验收还没勾完的卡
    /// 贴进交接说明时 ⌃⌘X 直接进剪贴板，不用先开
    /// 待处理总览按接收分支筛完再只看验收未完成
    /// 复制；和总览同一份 PendingOverview
    /// .markdown，只留派给这一支且验收没勾完的。
    /// 没有这样的卡时为 nil，菜单项跟着禁用。⌃⌘G
    /// 是当前项目清单，这个键是当前分支。
    var currentRoleUncheckedAcceptanceMarkdown: String? {
        guard let project, let role,
              currentRoleUncheckedAcceptanceCount > 0 else { return nil }
        return PendingOverview.markdown(
            groups: PendingOverview.groups(projects: [project],
                                           targetID: role.id,
                                           uncheckedAcceptanceOnly: true))
    }

    /// 全部项目里写了备注的待确认卡总数：「文件」
    /// 菜单里写出来，复制清单前知道会抄走几张；备
    /// 注只有空白的不算，和总览只看有备注同一条
    /// 线。
    var notedCardTotal: Int {
        data.projects.reduce(0) { total, project in
            total + project.cards.count {
                $0.status == .pending && !$0.note.trimmed.isEmpty
            }
        }
    }

    /// 全部有备注待确认清单 Markdown（Linear 私人
    /// 备注巡视的键盘思路）：审卡时写下的顾虑散在
    /// 几个项目里，复盘时 ⌃⌥⌘N 直接进剪贴板，
    /// 不用先开待处理总览只看有备注再复制；和总
    /// 览只看有备注复制同一份
    /// PendingOverview.markdown，全部项目都写。没
    /// 有写了备注的卡时为 nil，菜单项跟着禁用。
    /// ⌘⌥⇧' 是全部待确认清单，这个键只抄写了备
    /// 注的。
    var allNotedPendingMarkdown: String? {
        guard notedCardTotal > 0 else { return nil }
        return PendingOverview.markdown(
            groups: PendingOverview.groups(projects: data.projects,
                                           notedOnly: true))
    }

    /// 当前项目里写了备注的待确认卡数：「文件」菜
    /// 单里写出来，复制清单前知道会抄走几张；没选
    /// 项目时是 0。备注只有空白的不算，和总览只看
    /// 有备注同一条线。
    var currentProjectNotedCount: Int {
        guard let project else { return 0 }
        return project.cards.count {
            $0.status == .pending && !$0.note.trimmed.isEmpty
        }
    }

    /// 当前项目的有备注待确认清单 Markdown
    /// （Linear 私人备注按项目收窄的键盘思路）：
    /// 只想把手头项目审卡时写下的顾虑贴进复盘时
    /// ⌃⌥⌘P 直接进剪贴板，不用先开待处理总览按
    /// 项目筛完再只看有备注复制；和总览同一份
    /// PendingOverview.markdown，只取当前项目一
    /// 段、只留写了备注的。没有这样的卡时为
    /// nil，菜单项跟着禁用。⌃⌥⌘N 是全部项目清
    /// 单，这个键是当前项目。
    var currentProjectNotedMarkdown: String? {
        guard let project, currentProjectNotedCount > 0 else { return nil }
        return PendingOverview.markdown(
            groups: PendingOverview.groups(projects: [project],
                                           notedOnly: true))
    }

    /// 派给当前分支、写了备注的待确认卡数：「文
    /// 件」菜单里写出来，复制清单前知道会抄走几
    /// 张；没选分支时是 0。备注只有空白的不算，和
    /// 总览只看有备注同一条线。
    var currentRoleNotedCount: Int {
        guard let project, let role else { return 0 }
        return project.cards.count {
            $0.status == .pending && $0.target == role.id
                && !$0.note.trimmed.isEmpty
        }
    }

    /// 当前分支的有备注待确认清单 Markdown
    /// （Linear 私人备注按接收方收窄的键盘思
    /// 路）：只想把派给这一支、审卡时写下顾虑的
    /// 卡贴进复盘时 ⌃⌥⌘B 直接进剪贴板，不用先
    /// 开待处理总览按接收分支筛完再只看有备注复
    /// 制；和总览同一份 PendingOverview
    /// .markdown，只留派给这一支且写了备注的。
    /// 没有这样的卡时为 nil，菜单项跟着禁用。
    /// ⌃⌥⌘P 是当前项目清单，这个键是当前分支；
    /// B 记分支（Branch）。
    var currentRoleNotedMarkdown: String? {
        guard let project, let role, currentRoleNotedCount > 0 else { return nil }
        return PendingOverview.markdown(
            groups: PendingOverview.groups(projects: [project],
                                           targetID: role.id,
                                           notedOnly: true))
    }

    /// 全部项目里带了附件的待确认卡总数：「文件」
    /// 菜单里写出来，复制清单前知道会抄走几张；附
    /// 件为空数组的不算，和总览只看有附件同一条
    /// 线。
    var attachmentCardTotal: Int {
        data.projects.reduce(0) { total, project in
            total + project.cards.count {
                $0.status == .pending && !($0.attachments?.isEmpty ?? true)
            }
        }
    }

    /// 全部有附件待确认清单 Markdown（Slack 搜索
    /// 按内容类型筛的键盘思路）：卡是跟着截图或
    /// 文件一起派的，散在几个项目里，复盘时
    /// ⌃⌥⌘A 直接进剪贴板，不用先开待处理总览只
    /// 看有附件再复制；和总览只看有附件复制同一
    /// 份 PendingOverview.markdown，全部项目都
    /// 写。没有带了附件的卡时为 nil，菜单项跟着
    /// 禁用。⌘⌥⇧' 是全部待确认清单，这个键只抄
    /// 带了附件的；A 记附件（Attachment）。
    var allAttachmentPendingMarkdown: String? {
        guard attachmentCardTotal > 0 else { return nil }
        return PendingOverview.markdown(
            groups: PendingOverview.groups(projects: data.projects,
                                           attachmentsOnly: true))
    }

    /// 当前项目里带了附件的待确认卡数：「文件」菜
    /// 单里写出来，复制清单前知道会抄走几张；没选
    /// 项目时是 0。附件为空数组的不算，和总览只看
    /// 有附件同一条线。
    var currentProjectAttachmentPendingCount: Int {
        guard let project else { return 0 }
        return project.cards.count {
            $0.status == .pending && !($0.attachments?.isEmpty ?? true)
        }
    }

    /// 当前项目的有附件待确认清单 Markdown
    /// （Slack 搜索按内容类型筛按项目收窄的键盘
    /// 思路）：只想把手头项目跟着截图或文件一起
    /// 派的卡贴进复盘时 ⌃⌥⌘C 直接进剪贴板，不
    /// 用先开待处理总览按项目筛完再只看有附件复
    /// 制；和总览同一份 PendingOverview
    /// .markdown，只取当前项目一段、只留带了附
    /// 件的。没有这样的卡时为 nil，菜单项跟着禁
    /// 用。⌃⌥⌘A 是全部项目清单，这个键是当前项
    /// 目。
    var currentProjectAttachmentPendingMarkdown: String? {
        guard let project, currentProjectAttachmentPendingCount > 0 else { return nil }
        return PendingOverview.markdown(
            groups: PendingOverview.groups(projects: [project],
                                           attachmentsOnly: true))
    }

    /// 派给当前分支、带了附件的待确认卡数：「文
    /// 件」菜单里写出来，复制清单前知道会抄走几
    /// 张；没选分支时是 0。附件为空数组的不算，和
    /// 总览只看有附件同一条线。
    var currentRoleAttachmentPendingCount: Int {
        guard let project, let role else { return 0 }
        return project.cards.count {
            $0.status == .pending && $0.target == role.id
                && !($0.attachments?.isEmpty ?? true)
        }
    }

    /// 当前分支的有附件待确认清单 Markdown
    /// （Slack 搜索按内容类型筛按接收方收窄的键
    /// 盘思路）：只想把派给这一支、跟着截图或文
    /// 件一起派的卡贴进交接说明时 ⌃⌥⌘D 直接进
    /// 剪贴板，不用先开待处理总览按接收分支筛完
    /// 再只看有附件复制；和总览同一份
    /// PendingOverview.markdown，只留派给这一支
    /// 且带了附件的。没有这样的卡时为 nil，菜单
    /// 项跟着禁用。⌃⌥⌘C 是当前项目清单，这个键
    /// 是当前分支。
    var currentRoleAttachmentPendingMarkdown: String? {
        guard let project, let role, currentRoleAttachmentPendingCount > 0 else { return nil }
        return PendingOverview.markdown(
            groups: PendingOverview.groups(projects: [project],
                                           targetID: role.id,
                                           attachmentsOnly: true))
    }

    /// 全部项目的收藏总数：「文件」菜单里写出来，复制
    /// 清单前知道会抄走几条；已归档分支的收藏也算，
    /// 和收藏一览同一口径。
    var starredTotalCount: Int {
        StarredOverview.totalStarred(in: data.projects)
    }

    /// 全部收藏清单 Markdown（Slack Saved Items 导出
    /// 的键盘思路）：星标攒的是要点，整份贴进复盘时
    /// ⌘⇧; 直接进剪贴板，不用先开收藏一览再点复制；
    /// 和一览复制同一份 StarredOverview.markdown，全部
    /// 项目都写。没有收藏时为 nil，菜单项跟着禁用。
    /// ⌘⇧S 是打开收藏一览，⌘⇧; 是整份抄走。
    var allStarredMarkdown: String? {
        guard starredTotalCount > 0 else { return nil }
        return StarredOverview.markdown(
            groups: StarredOverview.groups(projects: data.projects),
            projects: data.projects)
    }

    /// 当前项目的收藏总数：「文件」菜单里写出来，复制
    /// 清单前知道会抄走几条；已归档分支的收藏也算，
    /// 和收藏一览同一口径。没选项目时是 0。
    var currentProjectStarredCount: Int {
        guard let project else { return 0 }
        return StarredOverview.totalStarred(in: [project])
    }

    /// 当前项目的收藏清单 Markdown（Slack Saved Items
    /// 按项目收窄的键盘思路）：只想把手头项目留的要
    /// 点贴进复盘时 ⌘⌥⇧5 直接进剪贴板，不用先开收
    /// 藏一览按项目筛完再点复制；和一览复制同一份
    /// StarredOverview.markdown，只是只取当前项目一
    /// 段。没有收藏时为 nil，菜单项跟着禁用。⌘⇧; 是
    /// 全部项目清单，这个键是本项目。
    var currentProjectStarredMarkdown: String? {
        guard let project, currentProjectStarredCount > 0 else { return nil }
        return StarredOverview.markdown(
            groups: StarredOverview.groups(projects: [project]),
            projects: [project])
    }

    /// 当前分支的收藏总数：「文件」菜单里写出来，复制
    /// 清单前知道会抄走几条；没选分支时是 0。
    var currentRoleStarredCount: Int {
        role?.messages.count(where: \.starred) ?? 0
    }

    /// 当前分支的收藏清单 Markdown（Slack Saved Items
    /// 按来源收窄的键盘思路）：只想把这一支留的要点
    /// 贴进复盘时 ⌘⌥⇧7 直接进剪贴板，不用先开收藏
    /// 一览按分支筛完再点复制，也不用在对话里开“只
    /// 看收藏”一条条抄；和一览复制同一份
    /// StarredOverview.markdown，只是只取当前分支一
    /// 段。没有收藏时为 nil，菜单项跟着禁用。
    /// ⌘⌥⇧5 是本项目清单，这个键是当前分支。
    var currentRoleStarredMarkdown: String? {
        guard let project, let role, currentRoleStarredCount > 0 else { return nil }
        return StarredOverview.markdown(
            groups: StarredOverview.groups(projects: [project], roleID: role.id),
            projects: [project])
    }

    /// 当前项目交接记录 Markdown（Linear / GitHub 导
    /// 出的键盘思路）：整份交接记录贴进周报或复盘时
    /// ⌘⌥⇧[ 直接进剪贴板，不用先导出成文件再打开抄；
    /// 和导出全部交接记录同一份 CardExport.markdown，
    /// 待处理最老优先在前、记录最新优先在后。一张卡
    /// 都没有时为 nil，菜单项跟着禁用。⌘⇧O 是导出成
    /// 文件，⌘⌥⇧[ 是直接抄走。
    var currentProjectHandoffMarkdown: String? {
        guard let project, !project.cards.isEmpty else { return nil }
        let cards = project.awaitingCards() + project.historyCards()
        return CardExport.markdown(projectName: project.name, cards: cards,
                                   roleName: { project.role($0)?.name })
    }

    /// 和当前分支有关的交接卡数（派给这一支的加上这
    /// 一支派出去的）：「对话」菜单里写出来，复制记
    /// 录前知道会抄走几张；没选分支时是 0。
    var currentRoleHandoffCount: Int {
        guard let project, let role else { return 0 }
        return project.cards.count { $0.source == role.id || $0.target == role.id }
    }

    /// 当前分支交接记录 Markdown（Linear / GitHub 导
    /// 出的键盘思路）：只想把这一支派过什么、收到什
    /// 么、回传到哪一步贴进周报时 ⌃⌘C 直接进剪贴
    /// 板，不用复制整份项目记录再删别的分支的卡；和
    /// 当前项目同一份 CardExport.markdown，只是只留
    /// 和这一支有关的卡，待处理最老优先在前、记录最
    /// 新优先在后。一张有关的卡都没有时为 nil，菜单
    /// 项跟着禁用。⌘⌥⇧[ 是当前项目，这个键是当前分
    /// 支；C 记卡片（Card）。
    var currentRoleHandoffMarkdown: String? {
        guard let project, let role, currentRoleHandoffCount > 0 else { return nil }
        let cards = (project.awaitingCards() + project.historyCards())
            .filter { $0.source == role.id || $0.target == role.id }
        return CardExport.markdown(projectName: "\(project.name) · \(role.name)",
                                   cards: cards,
                                   roleName: { project.role($0)?.name })
    }

    /// 全部项目的交接卡总数：「对话」菜单里写出来，
    /// 复制全部项目交接记录前知道会抄走几张。
    var allProjectsHandoffCount: Int {
        data.projects.reduce(0) { $0 + $1.cards.count }
    }

    /// 全部项目交接记录 Markdown（Linear / GitHub 导
    /// 出的键盘思路）：周报里一口气写几个项目各自派
    /// 过什么、回传到哪一步时 ⌃⌘H 直接进剪贴板，一
    /// 个项目一段，不用逐个切项目复制；每段和当前项
    /// 目同一份 CardExport.markdown，待处理最老优先
    /// 在前、记录最新优先在后，只含有一张卡以上的
    /// 项目。一张卡都没有时为 nil，菜单项跟着禁用。
    /// ⌘⌥⇧[ 是当前项目，这个键是全部项目；H 记交接
    /// （Handoff）。
    var allProjectsHandoffMarkdown: String? {
        let sections = data.projects.compactMap { project -> String? in
            guard !project.cards.isEmpty else { return nil }
            let cards = project.awaitingCards() + project.historyCards()
            return CardExport.markdown(projectName: project.name, cards: cards,
                                       roleName: { project.role($0)?.name })
        }
        guard !sections.isEmpty else { return nil }
        return sections.joined(separator: "\n")
    }

    /// 诊断日志条数：「帮助」菜单里写出来，复制前知
    /// 道会抄走几条；只记内存、最多 100 条。
    var diagnosticCount: Int {
        AdapterDiagnostics.entries().count
    }

    /// 全部诊断日志文本（Xcode 控制台复制日志的键盘
    /// 思路）：适配器遇到读不懂的内容、要把日志贴进
    /// issue 时 ⌘⌥⇧\ 直接进剪贴板，不用先开诊断日志
    /// 再点复制；和日志页复制全部同一份
    /// DiagnosticExport.text，一行一条、前面带时刻。
    /// 一条记录都没有时为 nil，菜单项跟着禁用。⌘⇧D
    /// 是打开诊断日志，⌘⌥⇧\ 是整份抄走。
    var diagnosticsText: String? {
        let entries = AdapterDiagnostics.entries()
        guard !entries.isEmpty else { return nil }
        return DiagnosticExport.text(entries: entries)
    }

    /// 当前分支的角色提示词（VS Code 复制设置的键盘
    /// 思路）：只想把这一支的提示词贴到别的分支或文
    /// 档里时 ⌘⌥⇧` 直接进剪贴板，不用先进分支设置
    /// 点“复制提示词”，也不用复制整份配置再删其余
    /// 字段；复制的是存下来的提示词原文，和分支设置
    /// 同一口径。没选分支或提示词只有空白时为 nil，
    /// 菜单项跟着禁用。⌘⌥` 是导出当前分支配置，多按
    /// 一个 ⇧ 是只抄提示词。
    var currentRolePromptText: String? {
        guard let instructions = role?.instructions,
              !instructions.trimmed.isEmpty else { return nil }
        return instructions
    }

    /// 常用口令模板条数：「对话」菜单里写出来，复制
    /// 前知道会抄走几条；只算标题正文都有效的，和模
    /// 板清单同一口径。
    var templateCount: Int {
        data.promptTemplates.count {
            PromptTemplates.isValid(title: $0.title, body: $0.body)
        }
    }

    /// 全部口令模板清单 Markdown（Raycast Snippets
    /// 复制清单的键盘思路）：模板整份贴进文档或发给
    /// 同事看时 ⌘⌥⇧. 直接进剪贴板，不用先开模板管
    /// 理一条一条抄；标题正文都写，顺序和模板管理
    /// 里一致。一条模板都没有时为 nil，菜单项跟着禁
    /// 用。⌘⇧L 是管理模板，⌘⌥⇧. 是整份抄走。
    var allTemplatesMarkdown: String? {
        let markdown = PromptTemplates.markdown(data.promptTemplates)
        return markdown.isEmpty ? nil : markdown
    }

    /// 快捷键一览条数：「帮助」菜单里写出来，复制前
    /// 知道会抄走几条。
    var shortcutCount: Int {
        KeyboardShortcuts.all.count
    }

    /// 整份快捷键一览文本（Raycast 命令面板复制清单
    /// 的键盘思路）：快捷键攒了一百多条，整份贴进笔
    /// 记或发给同事时 ⌘⌥⇧/ 直接进剪贴板，不用先开
    /// 一览再点复制；和一览复制全部同一份
    /// KeyboardShortcuts.text。⌘/ 是打开一览，多按
    /// ⌥⇧ 是整份抄走。
    var shortcutsText: String {
        KeyboardShortcuts.text(items: KeyboardShortcuts.all)
    }

    /// 下一张要审的待确认卡（Linear 审队列的思路）：全部项目里
    /// 最老的一张先审，积压最久的最容易超期被漏掉，和待处理
    /// 总览最老优先同一口径；没有待确认卡时为 nil，菜单项禁用。
    var nextPendingCardTarget: (projectID: UUID, roleID: UUID, cardID: UUID)? {
        var best: (projectID: UUID, roleID: UUID, cardID: UUID, created: Date)?
        for project in data.projects {
            for card in project.cards where card.status == .pending {
                if best == nil || card.created < best!.created {
                    best = (project.id, card.target, card.id, card.created)
                }
            }
        }
        guard let best else { return nil }
        return (best.projectID, best.roleID, best.cardID)
    }

    /// 审下一张待确认卡（⌘⇧P）：切到它所在的项目和接收分支，
    /// 记下要打开的卡，工作台看到 pendingCardJump 就弹详情；
    /// 审完关掉再按一次，接着审下一张最老的，不用先开总览再点。
    @discardableResult
    func reviewNextPendingCard() -> Bool {
        guard let target = nextPendingCardTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        pendingCardJump = target.cardID
        return true
    }

    /// 当前项目里下一张要审的待确认卡（Linear 审队列
    /// 按项目收窄的思路）：只想先清完手头这个项目的
    /// 卡时，取本项目最老的一张，别项目的卡不混进来；
    /// 本项目没有待确认卡时为 nil，菜单项禁用。
    var currentProjectNextPendingCardTarget: (roleID: UUID, cardID: UUID)? {
        guard let project else { return nil }
        let pending = project.cards.filter { $0.status == .pending }
        guard let oldest = pending.min(by: { $0.created < $1.created }) else { return nil }
        return (oldest.target, oldest.id)
    }

    /// 审本项目下一张待确认卡（⌘⌥⇧]）：切到它所在的
    /// 接收分支，记下要打开的卡，工作台看到
    /// pendingCardJump 就弹详情；审完关掉再按一次，
    /// 接着审本项目下一张最老的，不会被别项目更老的
    /// 卡带走。⌘⇧P 是全部项目最老的一张，多按一个
    /// ⌥ 只审本项目。没有时什么都不做、返回 false。
    @discardableResult
    func reviewNextPendingCardInCurrentProject() -> Bool {
        guard let project, let target = currentProjectNextPendingCardTarget else { return false }
        select(projectID: project.id, roleID: target.roleID)
        pendingCardJump = target.cardID
        return true
    }

    /// 全部项目里超期的待确认卡总数：「前往」菜单里
    /// 写出来，一眼知道几张卡被漏了超过一天，不用先
    /// 打开待处理总览只看超期再数。超期口径和卡片
    /// 行警告色同一条线（CardOverdue）。
    var overdueCardTotal: Int {
        data.projects.reduce(0) { $0 + CardOverdue.overdue(cards: $1.cards).count }
    }

    /// 下一张要审的超期待确认卡（Linear / Todoist 逾
    /// 期任务巡视的思路）：全部项目里放最久的一张先
    /// 审，刚派的卡不算超期、不混进来；没有超期卡
    /// 时为 nil，菜单项禁用。
    var nextOverdueCardTarget: (projectID: UUID, roleID: UUID, cardID: UUID)? {
        var best: (projectID: UUID, roleID: UUID, cardID: UUID, created: Date)?
        for project in data.projects {
            for card in CardOverdue.overdue(cards: project.cards) {
                if best == nil || card.created < best!.created {
                    best = (project.id, card.target, card.id, card.created)
                }
            }
        }
        guard let best else { return nil }
        return (best.projectID, best.roleID, best.cardID)
    }

    /// 审下一张超期待确认卡（⌃⌘I）：切到它所在的项
    /// 目和接收分支，记下要打开的卡，工作台看到
    /// pendingCardJump 就弹详情；审完关掉再按一次，
    /// 接着审下一张放最久的超期卡，不用先开总览只
    /// 看超期再点。⌘⇧P 是全部待确认最老的一张，多
    /// 按一个 ⌃ 只审超期的；没有时什么都不做、返回
    /// false。
    @discardableResult
    func reviewNextOverdueCard() -> Bool {
        guard let target = nextOverdueCardTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        pendingCardJump = target.cardID
        return true
    }

    /// 本项目下一张要审的超期待确认卡（Linear / Todoist
    /// 逾期任务巡视按项目收窄的思路）：只取当前项目里
    /// 放最久的一张超期卡，别项目更老的卡不混进来；
    /// 本项目没有超期卡时为 nil，菜单项禁用。
    var currentProjectNextOverdueCardTarget: (roleID: UUID, cardID: UUID)? {
        guard let project else { return nil }
        let overdue = CardOverdue.overdue(cards: project.cards)
        guard let oldest = overdue.min(by: { $0.created < $1.created }) else { return nil }
        return (oldest.target, oldest.id)
    }

    /// 审本项目下一张超期待确认卡（⌃⌘⇧I）：切到它
    /// 所在的接收分支，记下要打开的卡，工作台看到
    /// pendingCardJump 就弹详情；只想先清完手头项目
    /// 被漏的卡时不用被别项目更老的卡带走。⌃⌘I 是
    /// 全部项目放最久的一张，多按一个 ⇧ 只审本项
    /// 目；没有时什么都不做、返回 false。
    @discardableResult
    func reviewNextOverdueCardInCurrentProject() -> Bool {
        guard let project, let target = currentProjectNextOverdueCardTarget else { return false }
        select(projectID: project.id, roleID: target.roleID)
        pendingCardJump = target.cardID
        return true
    }

    /// 下一张要审的验收未完成卡（Linear / GitHub 任
    /// 务清单未完成项巡视的思路）：全部项目里验收还
    /// 没勾完的待确认卡放最久的一张先审，没写验
    /// 收、全勾完的不混进来；没有时为 nil，菜单项
    /// 禁用。口径和总览只看验收未完成同一条线。
    var nextUncheckedAcceptanceCardTarget: (projectID: UUID, roleID: UUID, cardID: UUID)? {
        var best: (projectID: UUID, roleID: UUID, cardID: UUID, created: Date)?
        for project in data.projects {
            for card in project.cards
            where card.status == .pending
                && AcceptanceChecklist.hasUnchecked(
                    acceptance: card.acceptance, checked: Set(card.checkedAcceptance)) {
                if best == nil || card.created < best!.created {
                    best = (project.id, card.target, card.id, card.created)
                }
            }
        }
        guard let best else { return nil }
        return (best.projectID, best.roleID, best.cardID)
    }

    /// 审下一张验收未完成卡（⌃⌘Z）：切到它所在的项
    /// 目和接收分支，记下要打开的卡，工作台看到
    /// pendingCardJump 就弹详情；审完关掉再按一
    /// 次，接着审下一张放最久的验收没勾完的卡，不
    /// 用先开总览只看验收未完成再点。⌘⇧P 是全部待
    /// 确认最老的一张，⌃⌘I 只审超期的，这个键只审
    /// 验收没勾完的；没有时什么都不做、返回
    /// false。
    @discardableResult
    func reviewNextUncheckedAcceptanceCard() -> Bool {
        guard let target = nextUncheckedAcceptanceCardTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        pendingCardJump = target.cardID
        return true
    }

    /// 本项目下一张要审的验收未完成卡（Linear /
    /// GitHub 任务清单未完成项巡视按项目收窄的思
    /// 路）：只取当前项目里验收还没勾完的待确认卡
    /// 放最久的一张，别项目更老的卡不混进来；本
    /// 项目没有这样的卡时为 nil，菜单项禁用。
    var currentProjectNextUncheckedAcceptanceCardTarget: (roleID: UUID, cardID: UUID)? {
        guard let project else { return nil }
        let unchecked = project.cards.filter {
            $0.status == .pending
                && AcceptanceChecklist.hasUnchecked(
                    acceptance: $0.acceptance, checked: Set($0.checkedAcceptance))
        }
        guard let oldest = unchecked.min(by: { $0.created < $1.created }) else { return nil }
        return (oldest.target, oldest.id)
    }

    /// 审本项目下一张验收未完成卡（⌃⌘⇧Z）：切到
    /// 它所在的接收分支，记下要打开的卡，工作台
    /// 看到 pendingCardJump 就弹详情；只想先清完
    /// 手头项目验收没勾完的卡时不用被别项目更老
    /// 的卡带走。⌃⌘Z 是全部项目放最久的一张，多
    /// 按一个 ⇧ 只审本项目；没有时什么都不做、返
    /// 回 false。
    @discardableResult
    func reviewNextUncheckedAcceptanceCardInCurrentProject() -> Bool {
        guard let project,
              let target = currentProjectNextUncheckedAcceptanceCardTarget else { return false }
        select(projectID: project.id, roleID: target.roleID)
        pendingCardJump = target.cardID
        return true
    }

    /// 下一张要审的有备注待确认卡（Linear 私人备
    /// 注巡视的思路）：全部项目里写了备注的待确
    /// 认卡放最久的一张先审，没写备注、备注只有
    /// 空白的不混进来；没有时为 nil，菜单项禁
    /// 用。口径和总览只看有备注同一条线。
    var nextNotedCardTarget: (projectID: UUID, roleID: UUID, cardID: UUID)? {
        var best: (projectID: UUID, roleID: UUID, cardID: UUID, created: Date)?
        for project in data.projects {
            for card in project.cards
            where card.status == .pending && !card.note.trimmed.isEmpty {
                if best == nil || card.created < best!.created {
                    best = (project.id, card.target, card.id, card.created)
                }
            }
        }
        guard let best else { return nil }
        return (best.projectID, best.roleID, best.cardID)
    }

    /// 审下一张有备注待确认卡（⌃⌥⌘I）：切到它所
    /// 在的项目和接收分支，记下要打开的卡，工作
    /// 台看到 pendingCardJump 就弹详情；审完关掉
    /// 再按一次，接着审下一张放最久的写了备注的
    /// 卡，不用先开总览只看有备注再点。⌃⌘I 只审
    /// 超期的、⌃⌘Z 只审验收没勾完的，这个键只审
    /// 写了备注的；没有时什么都不做、返回
    /// false。
    @discardableResult
    func reviewNextNotedCard() -> Bool {
        guard let target = nextNotedCardTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        pendingCardJump = target.cardID
        return true
    }

    /// 本项目下一张要审的有备注待确认卡（Linear
    /// 私人备注巡视按项目收窄的思路）：只取当前
    /// 项目里写了备注的待确认卡放最久的一张，别
    /// 项目更老的卡不混进来；本项目没有这样的卡
    /// 时为 nil，菜单项禁用。
    var currentProjectNextNotedCardTarget: (roleID: UUID, cardID: UUID)? {
        guard let project else { return nil }
        let noted = project.cards.filter {
            $0.status == .pending && !$0.note.trimmed.isEmpty
        }
        guard let oldest = noted.min(by: { $0.created < $1.created }) else { return nil }
        return (oldest.target, oldest.id)
    }

    /// 审本项目下一张有备注待确认卡（⌃⌥⌘⇧I）：
    /// 切到它所在的接收分支，记下要打开的卡，工
    /// 作台看到 pendingCardJump 就弹详情；只想先
    /// 清完手头项目写下顾虑的卡时不用被别项目更
    /// 老的卡带走。⌃⌥⌘I 是全部项目放最久的一
    /// 张，多按一个 ⇧ 只审本项目；没有时什么都
    /// 不做、返回 false。
    @discardableResult
    func reviewNextNotedCardInCurrentProject() -> Bool {
        guard let project, let target = currentProjectNextNotedCardTarget else { return false }
        select(projectID: project.id, roleID: target.roleID)
        pendingCardJump = target.cardID
        return true
    }

    /// 下一张要审的有附件待确认卡（Slack 搜索按内
    /// 容类型筛的巡视思路）：全部项目里带了附件的
    /// 待确认卡放最久的一张，附件为空数组的不算，
    /// 和总览只看有附件同一条线；没有时为 nil，
    /// 菜单项禁用。
    var nextAttachmentCardTarget: (projectID: UUID, roleID: UUID, cardID: UUID)? {
        var best: (projectID: UUID, roleID: UUID, cardID: UUID, created: Date)?
        for project in data.projects {
            for card in project.cards
            where card.status == .pending && !(card.attachments?.isEmpty ?? true) {
                if best == nil || card.created < best!.created {
                    best = (project.id, card.target, card.id, card.created)
                }
            }
        }
        guard let best else { return nil }
        return (best.projectID, best.roleID, best.cardID)
    }

    /// 审下一张有附件待确认卡（⌃⌥⌘E）：切到它所
    /// 在的项目和接收分支，记下要打开的卡，工作
    /// 台看到 pendingCardJump 就弹详情，对着截图
    /// 或文件审；审完关掉再按一次，接着审下一张
    /// 放最久的带了附件的卡，不用先开总览只看有
    /// 附件再点。⌃⌥⌘I 只审写了备注的，这个键只
    /// 审带了附件的；没有时什么都不做、返回
    /// false。
    @discardableResult
    func reviewNextAttachmentCard() -> Bool {
        guard let target = nextAttachmentCardTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        pendingCardJump = target.cardID
        return true
    }

    /// 本项目下一张要审的有附件待确认卡（Slack 按
    /// 内容类型筛按项目收窄的思路）：只取当前项目
    /// 里带了附件的待确认卡放最久的一张，附件为
    /// 空数组的不算，别项目更老的卡不混进来；本
    /// 项目没有这样的卡时为 nil，菜单项禁用。
    var currentProjectNextAttachmentCardTarget: (roleID: UUID, cardID: UUID)? {
        guard let project else { return nil }
        let attached = project.cards.filter {
            $0.status == .pending && !($0.attachments?.isEmpty ?? true)
        }
        guard let oldest = attached.min(by: { $0.created < $1.created }) else { return nil }
        return (oldest.target, oldest.id)
    }

    /// 审本项目下一张有附件待确认卡（⌃⌥⌘⇧E）：
    /// 切到它所在的接收分支，记下要打开的卡，工
    /// 作台看到 pendingCardJump 就弹详情；只想先
    /// 清完手头项目跟着截图或文件一起派的卡时不
    /// 用被别项目更老的卡带走。⌃⌥⌘E 是全部项
    /// 目放最久的一张，多按一个 ⇧ 只审本项目；
    /// 没有时什么都不做、返回 false。
    @discardableResult
    func reviewNextAttachmentCardInCurrentProject() -> Bool {
        guard let project, let target = currentProjectNextAttachmentCardTarget else { return false }
        select(projectID: project.id, roleID: target.roleID)
        pendingCardJump = target.cardID
        return true
    }

    /// 轮次代次：每次 startTurn 和轮次结束时各加一；流式进度只接受当前代次的更新，
    /// 这样上一轮迟到的进度不会在轮次结束后又把 streamingText 写回来。
    private var turnEpoch: [UUID: Int] = [:]
    private let dataURL: URL?
    private(set) var attachmentDrafts: [UUID: [AttachmentDraft]] = [:]
    private let run: @Sendable (RelayRole, String, String, [RelayInputFile], TurnContext) async throws -> AgentReply
    private var storageBlocked = false

    init(
        dataURL: URL? = nil,
        run: @escaping @Sendable (RelayRole, String, String, [RelayInputFile], TurnContext) async throws -> AgentReply
            = RelayStore.runAgent
    ) {
        self.run = run
        self.dataURL = dataURL ?? (try? LaunchSupport.dataURL())
        guard let url = self.dataURL else {
            storageBlocked = true
            errorMessage = "无法打开 DevRelay 数据目录。"
            return
        }
        guard FileManager.default.fileExists(atPath: url.path) else { return }

        do {
            data = try JSONDecoder().decode(RelayData.self, from: Data(contentsOf: url))
            var recovered = data
            var changed = migrateSettings(in: &recovered)
            for project in recovered.projects.indices {
                for card in recovered.projects[project].cards.indices
                where recovered.projects[project].cards[card].status == .sending {
                    recovered.projects[project].cards[card].status = .uncertain
                    recovered.projects[project].cards[card].detail = "应用在收到回执前退出。先核对目标会话，再确认实际发送状态。"
                    changed = true
                }
            }
            if changed { apply(recovered) }
            selectedProjectID = data.lastProject ?? data.projects.first?.id
            // 重启后回到上次看的分支：上次看的分支被删了就回主业务。
            selectedRoleID = project?.lastRole.flatMap { project?.role($0) }?.id
                ?? project?.business?.id
            // 访问历史从重启后落的这个分支算起：切走之后 ⌘[ 能退回来。
            recordVisit()
        } catch {
            storageBlocked = true
            let backupExists = FileManager.default.fileExists(atPath: url.appendingPathExtension("bak").path)
            let backupHint = backupExists ? "已保留上一份数据的备份（.bak），可手动恢复。" : ""
            errorMessage = "无法读取 DevRelay 数据。\(error.localizedDescription)\(backupHint)"
        }
    }

    var project: RelayProject? { data.projects.first { $0.id == selectedProjectID } }
    var role: RelayRole? { selectedRoleID.flatMap { project?.role($0) } }
    var modelCatalog: ModelCatalog { data.modelCatalog ?? ModelCatalog() }

    func saveConnection(_ connection: ModelConnection, key: String) throws {
        var connection = connection
        connection.name = connection.name.trimmed
        connection.endpoint = connection.endpoint.trimmed
        guard !connection.name.isEmpty else { throw RelayError("请填写接入名称。") }
        try CompatibleAdapter.validateEndpoint(connection.endpoint)

        var catalog = modelCatalog
        if let saved = catalog.connection(connection.id), saved.endpoint != connection.endpoint {
            throw RelayError("更换 API 地址时请添加一个新接入。")
        }
        guard !storageBlocked, dataURL != nil else { throw RelayError("DevRelay 数据当前无法保存。") }
        connection.discoveredModels = modelIDs(connection.discoveredModels)
        connection.manualModels = modelIDs(connection.manualModels)
        connection.enabledModels = modelIDs(connection.enabledModels)
        if !key.trimmed.isEmpty { try CompatibleAdapter.saveKey(key, for: connection) }
        catalog.connections.replaceByID(connection)
        try saveCatalog(catalog)
    }

    func saveNativeModels(_ names: [String], for provider: Provider) throws {
        guard provider != .compatible else { return }
        var catalog = modelCatalog
        catalog.nativeModels[provider.rawValue] = modelIDs(names)
        try saveCatalog(catalog)
    }

    /// 删除 API 接入（Linear / VS Code 的设置删除思路）：接入加进来就该删得掉，
    /// 但还有分支在用时先拦住，写明是哪些分支，免得删完分支发不出去还不知道为什么。
    /// 删完顺带清钥匙串里的密钥。
    func deleteConnection(_ id: UUID) throws {
        guard let connection = modelCatalog.connection(id) else { throw RelayError("找不到这个 API 接入。") }
        let users = data.projects.flatMap(\.roles)
            .filter { $0.provider == .compatible && $0.modelConnectionID == id }
        guard users.isEmpty else {
            let names = users.map(\.name).joined(separator: "、")
            throw RelayError("以下分支还在用这个接入：\(names)。先在分支设置里换掉模型，再删除接入。")
        }
        var catalog = modelCatalog
        catalog.connections.removeAll { $0.id == id }
        try saveCatalog(catalog)
        CompatibleAdapter.deleteKey(for: connection)
    }

    private func saveCatalog(_ catalog: ModelCatalog) throws {
        var next = data
        next.modelCatalog = catalog
        guard apply(next) else {
            let message = errorMessage ?? "无法保存模型配置。"
            errorMessage = nil
            throw RelayError(message)
        }
    }

    private func migrateSettings(in recovered: inout RelayData) -> Bool {
        let needsCatalog = recovered.modelCatalog == nil
        var catalog = recovered.modelCatalog ?? ModelCatalog()
        var changed = false
        for projectIndex in recovered.projects.indices {
            for roleIndex in recovered.projects[projectIndex].roles.indices {
                var role = recovered.projects[projectIndex].roles[roleIndex]
                if role.instructions == role.kind.legacyInstructions {
                    role.instructions = role.kind.instructions
                    changed = true
                }
                if needsCatalog {
                    if role.provider == .compatible, !role.endpoint.trimmed.isEmpty {
                        // Keep the account ID used by the legacy Keychain item.
                        let names = modelIDs([role.model])
                        let connection = ModelConnection(
                            id: role.id, name: "\(recovered.projects[projectIndex].name) · \(role.name)",
                            endpoint: role.endpoint.trimmed, manualModels: names, enabledModels: names
                        )
                        catalog.connections.append(connection)
                        role.modelConnectionID = connection.id
                        role.endpoint = ""
                    } else if role.provider != .compatible, !role.model.trimmed.isEmpty {
                        let names = catalog.models(for: role.provider) + [role.model]
                        catalog.nativeModels[role.provider.rawValue] = modelIDs(names)
                    }
                }
                recovered.projects[projectIndex].roles[roleIndex] = role
            }
        }
        if needsCatalog, !recovered.projects.isEmpty {
            recovered.modelCatalog = catalog
            changed = true
        }
        return changed
    }

    func selectProject(_ id: UUID) {
        guard let project = data.projects.first(where: { $0.id == id }) else { return }
        selectedProjectID = id
        // 切项目回到这个项目上次看的分支，没记过就看主业务。
        selectedRoleID = project.lastRole.flatMap { project.role($0) }?.id ?? project.business?.id
        // 切项目也回到未读处：上次看的分支有未读时，跳到第一条没看过的消息；
        // 主业务这次不跳，它在下面会被直接记成已读。
        if let targetID = selectedRoleID, targetID != project.business?.id,
           let target = project.role(targetID) {
            markUnreadJump(for: target)
        }
        // 点开项目就记一次最近使用：项目菜单顶部直接点，不用再翻。
        RecentProjects.save(RecentProjects.record(RecentProjects.load(), id: id))
        var next = data
        next.lastProject = id
        // 切项目默认看主业务：主业务的已读数跟到当前消息数，免得切走回来时误算未读。
        if let businessID = project.business?.id,
           let projectIndex = next.projects.firstIndex(where: { $0.id == id }),
           let roleIndex = next.projects[projectIndex].roles.firstIndex(where: { $0.id == businessID }) {
            next.projects[projectIndex].roles[roleIndex].readCount =
                next.projects[projectIndex].roles[roleIndex].messages.count
        }
        apply(next)
        recordVisit()
    }

    /// 上一个/下一个项目的下标（Xcode 切换标签页的思路）：项目按列表顺序
    /// 循环，首尾相接；没有项目或只有一个项目时不切。纯函数，方便测试。
    static func adjacentProjectIndex(count: Int, current: Int?, step: Int) -> Int? {
        guard count > 1 else { return nil }
        let base: Int
        if let current {
            base = current
        } else {
            // 没选中的项目时：往后切到第一个，往前切到最后一个。
            base = step > 0 ? -1 : 0
        }
        return (base + step + count) % count
    }

    /// 切到上一个/下一个项目：⌘⌥← / ⌘⌥→，项目多了不用在菜单里翻。
    func selectAdjacentProject(step: Int) {
        guard let index = Self.adjacentProjectIndex(
            count: data.projects.count,
            current: data.projects.firstIndex { $0.id == selectedProjectID },
            step: step) else { return }
        selectProject(data.projects[index].id)
    }

    /// 按序号切项目（Slack 工作区 / VS Code 标签页序号快捷键的思路）：
    /// 项目排好序后 ⌘1、⌘2 直接跳到第几个，不用在项目菜单里翻、
    /// 也不用 ⌘⌥→ 一步步挪；序号超出项目数时什么都不做。
    func selectProject(at index: Int) {
        guard data.projects.indices.contains(index) else { return }
        selectProject(data.projects[index].id)
    }

    /// 当前项目里能上下切换的分支：侧边栏没归档的那一列，置顶的
    /// 排在前面，和眼睛看到的顺序一致；已归档的收在折叠组里，
    /// 不参与上下切换，免得切着切着跳进一个早就收起来的分支。
    var switchableRoles: [RelayRole] {
        guard let project else { return [] }
        return RoleOrdering.sorted(project.roles.filter { !$0.archived })
    }

    /// 上一个/下一个分支能不能切：「前往」菜单的禁用状态看它，
    /// 只有一个没归档的分支时菜单项是灰的，不用点了才发现不动。
    var canSelectAdjacentRole: Bool { switchableRoles.count > 1 }

    /// 切到上一个/下一个分支（Slack 上下切频道的思路）：⌘⌥↑ / ⌘⌥↓
    /// 按侧边栏顺序循环，首尾相接；当前看的是已归档分支或没选中时，
    /// 往下切到第一个、往上切到最后一个。点开分支的未读分隔线、
    /// 最近使用都走 selectRole 同一条路。
    func selectAdjacentRole(step: Int) {
        let roles = switchableRoles
        guard let index = Self.adjacentProjectIndex(
            count: roles.count,
            current: roles.firstIndex { $0.id == selectedRoleID },
            step: step) else { return }
        selectRole(roles[index].id)
    }

    /// 按序号切分支（Slack 频道 / VS Code 标签页序号快捷键的
    /// 思路）：分支按侧边栏顺序排好后 ⌘⌥1、⌘⌥2 直接跳到
    /// 第几支，不用 ⌘⌥↓ 一步步挪、也不用开 ⌘K 敲字；只算
    /// 没归档的、置顶的排前面，和眼睛看到的顺序一致，序号
    /// 超出分支数时什么都不做。⌘1–⌘9 是按序号切项目，
    /// 多按一个 ⌥ 是切本项目的分支，⌘⌥0 仍是回主业务。
    @discardableResult
    func selectRole(at index: Int) -> Bool {
        let roles = switchableRoles
        guard roles.indices.contains(index) else { return false }
        selectRole(roles[index].id)
        return true
    }

    func selectRole(_ id: UUID) {
        guard let project, let role = project.role(id) else { return }
        // 点开前先记下未读位置：第一条未读的 id 交给对话视图去滚、去画分隔线；
        // 没有未读时清掉旧的分隔线。注意要在下面把已读数记满之前算，点开分支
        // 本身就会把 readCount 写到当前消息数，算晚了就永远没有未读了。
        markUnreadJump(for: role)
        selectedRoleID = id
        // 点开分支就记一次最近使用：⌘K 面板顶部直接点，不用再敲字找。
        RecentRoles.save(RecentRoles.record(RecentRoles.load(), id: id))
        // 点开分支就是已读：已读数记到当前消息数，未读角标清零；同时把
        // 这个分支记成项目上次看的，重启后直接回到这里。
        var next = role
        next.readCount = role.messages.count
        _ = update(project.id) { current in
            current.lastRole = id
            current.roles.replaceByID(next)
        }
        recordVisit()
    }

    /// 跨项目切到某个分支：先切项目、再切分支，访问历史只记
    /// 最后落的这个分支，不把切项目时顺带落的那个分支也记一格，
    /// 免得 ⌘[ 退到一个只是路过的分支上。
    func select(projectID: UUID, roleID: UUID) {
        let wasSuppressed = suppressVisitRecording
        suppressVisitRecording = true
        selectProject(projectID)
        suppressVisitRecording = wasSuppressed
        selectRole(roleID)
    }

    /// 记一次访问：后退/前进本身不记（suppressVisitRecording
    /// 挡着），没选中项目或分支时也不记。
    private func recordVisit() {
        guard !suppressVisitRecording,
              let projectID = selectedProjectID, let roleID = selectedRoleID else { return }
        visitHistory.record(VisitEntry(projectID: projectID, roleID: roleID))
    }

    /// 访问历史里这一格还在不在：项目或分支删了就跳不过去。
    private func visitIsValid(_ entry: VisitEntry) -> Bool {
        data.projects.first { $0.id == entry.projectID }?.role(entry.roleID) != nil
    }

    /// 能不能后退到上一个看过的分支：「前往」菜单的禁用状态
    /// 看它，没有可退的时菜单项是灰的。
    var canGoBack: Bool { visitHistory.canGoBack(valid: visitIsValid) }

    /// 能不能前进到后退前看的分支：同后退。
    var canGoForward: Bool { visitHistory.canGoForward(valid: visitIsValid) }

    /// 后退到上一个看过的分支（浏览器 / VS Code 后退的思路）：
    /// 在几个分支之间来回跳着看时 ⌘[ 直接退回去，不用重新翻
    /// 侧边栏；跨项目同样先切项目、再切分支，未读分隔线照常画。
    func goBack() {
        guard let entry = visitHistory.goBack(valid: visitIsValid) else { return }
        suppressVisitRecording = true
        select(projectID: entry.projectID, roleID: entry.roleID)
        suppressVisitRecording = false
    }

    /// 前进到后退前看的分支（浏览器 / VS Code 前进的思路）：
    /// ⌘] 再跳回来，后退之后去新分支则前进作废。
    func goForward() {
        guard let entry = visitHistory.goForward(valid: visitIsValid) else { return }
        suppressVisitRecording = true
        select(projectID: entry.projectID, roleID: entry.roleID)
        suppressVisitRecording = false
    }

    /// 能不能回到主业务分支：「前往」菜单的禁用状态看它，
    /// 没选项目、或已经在主业务时菜单项是灰的。
    var canGoToBusiness: Bool {
        guard let businessID = project?.business?.id else { return false }
        return selectedRoleID != businessID
    }

    /// 回到主业务分支（Slack 回到主频道的思路）：在开发、测试
    /// 之间看完一圈，⌘⌥0 直接回主业务接着派单、审回传，不用
    /// 翻侧边栏找那一行；已经在主业务或没选项目时什么都不做。
    /// 走 selectRole，未读分隔线和访问历史照常记，⌘[ 能退回
    /// 刚看的那支。
    @discardableResult
    func goToBusinessRole() -> Bool {
        guard canGoToBusiness, let businessID = project?.business?.id else { return false }
        selectRole(businessID)
        return true
    }

    /// 点开分支前记下未读位置：第一条未读的 id 交给对话视图（已有的
    /// jumpToMessageID 机制去滚），分隔线 id 和条数也一起记下来画线；
    /// 没有未读时清掉旧的分隔线，免得上一个分支的线留在新对话里。
    private func markUnreadJump(for role: RelayRole) {
        if let first = UnreadJump.firstUnread(in: role.messages, readCount: role.readCount) {
            jumpToMessageID = first.id
            unreadDividerID = first.id
            unreadDividerCount = first.count
        } else {
            // 没有未读：旧的跳转目标和分隔线一起清掉，免得上一个分支的未读
            // 位置留在新对话里；jumpToMessage 这种先选分支再设目标的调用点
            // 都是在 selectRole 之后才设 jumpToMessageID，不受影响。
            jumpToMessageID = nil
            unreadDividerID = nil
            unreadDividerCount = 0
        }
    }

    /// 当前分支有没有第一条未读可跳：点开分支时记下的
    /// 分隔线还在、且那条消息还在本分支里时菜单项才
    /// 可用；清空对话删掉了那条就不给，免得点了没反应。
    var canJumpToFirstUnread: Bool {
        guard let unreadDividerID, let role else { return false }
        return role.messages.contains { $0.id == unreadDividerID }
    }

    /// 跳到第一条未读（Slack / Telegram 回到未读的键盘
    /// 入口）：点开有未读的分支自动滚到分隔线，但往下
    /// 看完、或上翻看上下文之后想再回到未读开头时
    /// ⌘⌥J 直接滚回去，不用逐条往回滚；落点和点开
    /// 分支时同一条，分隔线也还在。没有可跳的时什么
    /// 都不做、返回 false。
    @discardableResult
    func jumpToFirstUnread() -> Bool {
        guard canJumpToFirstUnread, let unreadDividerID else { return false }
        jumpToMessageID = unreadDividerID
        return true
    }

    /// 全局搜索跳到某条消息：先切到那个分支，再把消息 id 交给对话视图去滚。
    func jumpToMessage(_ messageID: UUID, in roleID: UUID) {
        selectRole(roleID)
        jumpToMessageID = messageID
    }

    /// 上次 ⌘⇧J 跳到的收藏消息（只记内存）：再按一次从这条往后找，
    /// 最后一条之后绕回第一条；切到别的分支后这条不在新对话里，
    /// MessageJump 会从第一条算起，不用在这里清。
    private var lastStarredJumpID: UUID? = nil

    /// 当前分支有没有收藏消息：「对话」菜单的禁用状态也看它，
    /// 没有收藏时菜单项是灰的，不用点了才发现什么都不发生。
    var canJumpToNextStarred: Bool {
        role?.messages.contains(where: \.starred) == true
    }

    /// 跳到下一条收藏消息（Slack 跳到下一条收藏的思路）：只看收藏
    /// 筛选会把上下文一起筛掉，逐条滚又太慢；一条一条跳过去看，
    /// 落点和全局搜索跳转一样有三秒高亮，折起来的那天会自动展开。
    func jumpToNextStarred() {
        guard let role,
              let id = MessageJump.next(in: role.messages, after: lastStarredJumpID,
                                        where: \.starred) else { return }
        lastStarredJumpID = id
        jumpToMessageID = id
    }

    /// 跳到上一条收藏消息（Slack 上一条收藏的思路）：⌘⇧J 跳过头了
    /// ⌘⌥⇧J 直接退回去，不用绕一整圈；和下一条共用上次落点，
    /// 来回跳不会乱，第一条之前绕回最后一条。
    func jumpToPreviousStarred() {
        guard let role,
              let id = MessageJump.previous(in: role.messages, before: lastStarredJumpID,
                                            where: \.starred) else { return }
        lastStarredJumpID = id
        jumpToMessageID = id
    }

    /// 上次 ⌘⇧M 跳到的自己发的口令（只记内存）：和收藏跳转同一条
    /// 路，再按一次从这条往后找，最后一条之后绕回第一条。
    private var lastOwnJumpID: UUID? = nil

    /// 当前分支有没有自己发的口令（交接消息不算）：「对话」菜单的
    /// 禁用状态也看它，没有时菜单项是灰的。
    var canJumpToNextOwn: Bool {
        role?.messages.contains { $0.isUser && $0.handoffCardIDs == nil } == true
    }

    /// 跳到下一条自己发的口令（Telegram 跳到下一条自己发的思路）：
    /// 复盘时想看自己这一路都下过什么口令，AI 回复一条比一条长，
    /// 逐条滚过去太慢；一条一条跳，落点有三秒高亮。
    func jumpToNextOwn() {
        guard let role,
              let id = MessageJump.next(in: role.messages, after: lastOwnJumpID,
                                        where: { $0.isUser && $0.handoffCardIDs == nil })
        else { return }
        lastOwnJumpID = id
        jumpToMessageID = id
    }

    /// 跳到上一条自己发的口令（Telegram 上一条自己发的思路）：
    /// 复盘时从最近的口令往回翻，⌘⌥⇧M 一条一条退；和下一条
    /// 共用上次落点，第一条之前绕回最后一条。
    func jumpToPreviousOwn() {
        guard let role,
              let id = MessageJump.previous(in: role.messages, before: lastOwnJumpID,
                                            where: { $0.isUser && $0.handoffCardIDs == nil })
        else { return }
        lastOwnJumpID = id
        jumpToMessageID = id
    }

    /// 上次 ⌘⇧H 跳到的交接消息（只记内存）：和收藏、口令跳转同一
    /// 条路，再按一次从这条往后找，最后一条之后绕回第一条。
    private var lastHandoffJumpID: UUID? = nil

    /// 当前分支有没有交接消息：「对话」菜单的禁用状态也看它，
    /// 没有时菜单项是灰的。
    var canJumpToNextHandoff: Bool {
        role?.messages.contains { $0.handoffCardIDs != nil } == true
    }

    /// 跳到下一条交接消息（Linear 跳到下一条关联议题的思路）：
    /// 这个分支派出去、收回来的卡在对话里散着，交接面板只列卡
    /// 本身、看不到当时上下文；一条一条跳过去，连上下文一起看。
    func jumpToNextHandoff() {
        guard let role,
              let id = MessageJump.next(in: role.messages, after: lastHandoffJumpID,
                                        where: { $0.handoffCardIDs != nil })
        else { return }
        lastHandoffJumpID = id
        jumpToMessageID = id
    }

    /// 跳到上一条交接消息（Linear 上一条关联议题的思路）：从最近
    /// 一次派单/回传往回翻这条链，⌘⌥⇧H 一条一条退；和下一条
    /// 共用上次落点，第一条之前绕回最后一条。
    func jumpToPreviousHandoff() {
        guard let role,
              let id = MessageJump.previous(in: role.messages, before: lastHandoffJumpID,
                                            where: { $0.handoffCardIDs != nil })
        else { return }
        lastHandoffJumpID = id
        jumpToMessageID = id
    }

    /// 上次 ⌘⇧E 跳到的带附件消息（只记内存）：和收藏、口令、交接
    /// 跳转同一条路，再按一次从这条往后找，最后一条之后绕回第一条。
    private var lastAttachmentJumpID: UUID? = nil

    /// 当前分支有没有带附件的消息（空附件数组不算）：「对话」菜单
    /// 的禁用状态也看它，没有时菜单项是灰的。
    var canJumpToNextAttachment: Bool {
        role?.messages.contains { !($0.attachments ?? []).isEmpty } == true
    }

    /// 跳到下一条带附件的消息（Slack 跳到下一条带文件的思路）：
    /// 截图和日志散在长对话里，附件一览只列文件、看不到当时
    /// 上下文；⌘⇧E 一条一条跳过去，连上下文一起看。
    func jumpToNextAttachment() {
        guard let role,
              let id = MessageJump.next(in: role.messages, after: lastAttachmentJumpID,
                                        where: { !($0.attachments ?? []).isEmpty })
        else { return }
        lastAttachmentJumpID = id
        jumpToMessageID = id
    }

    /// 跳到上一条带附件的消息（Slack 上一条带文件的思路）：从最近
    /// 一张截图/日志往回翻，⌘⌥⇧E 一条一条退；和下一条共用上次
    /// 落点，第一条之前绕回最后一条。
    func jumpToPreviousAttachment() {
        guard let role,
              let id = MessageJump.previous(in: role.messages, before: lastAttachmentJumpID,
                                            where: { !($0.attachments ?? []).isEmpty })
        else { return }
        lastAttachmentJumpID = id
        jumpToMessageID = id
    }

    /// 上次 ⌘⇧= 跳到的已中止消息（只记内存）：和收藏、
    /// 口令、交接、附件跳转同一条路，再按一次从这条往
    /// 后找，最后一条之后绕回第一条。
    private var lastCancelledJumpID: UUID? = nil

    /// 当前分支有没有已中止的消息：「对话」菜单的禁用
    /// 状态也看它，没有时菜单项是灰的。
    var canJumpToNextCancelled: Bool {
        role?.messages.contains(where: \.cancelled) == true
    }

    /// 跳到下一条已中止的消息（GitHub Actions 跳到下一
    /// 条被取消运行的思路）：几轮跑太久手动停掉后，想回
    /// 头看停在哪、半截回复写了什么，逐条滚太慢；⌘⇧=
    /// 一条一条跳过去，连上下文一起看。没有时什么都不
    /// 做、返回 false。⌘⌥= 是重置面板宽度，少按一个
    /// ⌥ 多按一个 ⇧ 是跳已中止。
    @discardableResult
    func jumpToNextCancelled() -> Bool {
        guard let role,
              let id = MessageJump.next(in: role.messages, after: lastCancelledJumpID,
                                        where: \.cancelled) else { return false }
        lastCancelledJumpID = id
        jumpToMessageID = id
        return true
    }

    /// 跳到上一条已中止的消息：从最近一次停掉的往回
    /// 翻，⌘⇧- 一条一条退；和下一条共用上次落点，第
    /// 一条之前绕回最后一条。没有时什么都不做、返回
    /// false。
    @discardableResult
    func jumpToPreviousCancelled() -> Bool {
        guard let role,
              let id = MessageJump.previous(in: role.messages, before: lastCancelledJumpID,
                                            where: \.cancelled) else { return false }
        lastCancelledJumpID = id
        jumpToMessageID = id
        return true
    }

    /// 上次 ⌘⇧[ / ⌘⇧] 跳到的那天第一条消息（只记内存）：
    /// 和收藏、口令跳转同一条路，再按一次从这条往后 /
    /// 往前找下一天；切到别的分支后这条不在新对话里，
    /// MessageDays 会从第一天 / 最后一天算起，不用清。
    private var lastDayJumpID: UUID? = nil

    /// 当前分支能不能按天跳：消息跨了至少两天才有上一天 /
    /// 下一天可跳，只有一天时菜单项是灰的，不用点了才
    /// 发现什么都不发生。
    var canJumpToAdjacentDay: Bool {
        guard let role else { return false }
        return MessageDays.jumpTargets(for: role.messages).count >= 2
    }

    /// 跳到下一天的第一条消息（Slack 按日期跳转的键盘
    /// 入口）：长对话跨了好几天、想顺着天往后翻时
    /// ⌘⇧] 一天一天跳，落点有三秒高亮，折起来的那天
    /// 会自动展开，最后一天之后绕回第一天。不到两天时
    /// 什么都不做、返回 false。
    @discardableResult
    func jumpToNextDay() -> Bool {
        guard let role,
              let id = MessageDays.adjacentDayMessageID(
                in: role.messages, after: lastDayJumpID, step: 1) else { return false }
        lastDayJumpID = id
        jumpToMessageID = id
        return true
    }

    /// 跳到上一天的第一条消息（Slack 按日期跳转的键盘
    /// 入口）：从最近那天往回翻时 ⌘⇧[ 一天一天退，和
    /// 下一天共用上次落点，第一天之前绕回最后一天。
    /// 不到两天时什么都不做、返回 false。
    @discardableResult
    func jumpToPreviousDay() -> Bool {
        guard let role,
              let id = MessageDays.adjacentDayMessageID(
                in: role.messages, after: lastDayJumpID, step: -1) else { return false }
        lastDayJumpID = id
        jumpToMessageID = id
        return true
    }

    /// 全局搜索跨项目跳到某条消息：先切项目、再切分支，再把消息 id 交给对话视图去滚。
    func jumpToMessage(_ messageID: UUID, in roleID: UUID, to projectID: UUID) {
        select(projectID: projectID, roleID: roleID)
        jumpToMessageID = messageID
    }

    /// 下一个有未读的分支（Slack 跳到下一个未读频道的思路）：「前往」
    /// 菜单的禁用状态也看它，没有未读时菜单项是灰的，不用点了才发现
    /// 什么都不发生。
    var nextUnreadTarget: (projectID: UUID, roleID: UUID)? {
        UnreadJump.nextUnread(projects: data.projects,
                              currentProjectID: selectedProjectID,
                              currentRoleID: selectedRoleID)
    }

    /// 跳到下一个有未读的分支（⌘⇧U）：跨项目时先切项目、再切分支，
    /// 和全局搜索跨项目跳消息同一条路；点开分支时未读分隔线照常画。
    func jumpToNextUnread() {
        guard let target = nextUnreadTarget else { return }
        select(projectID: target.projectID, roleID: target.roleID)
    }

    /// 上一个有未读的分支（Slack 上一个未读频道的思路）：「前往」
    /// 菜单的禁用状态也看它，没有未读时菜单项是灰的。
    var previousUnreadTarget: (projectID: UUID, roleID: UUID)? {
        UnreadJump.previousUnread(projects: data.projects,
                                  currentProjectID: selectedProjectID,
                                  currentRoleID: selectedRoleID)
    }

    /// 跳到上一个有未读的分支（⌘⌥⇧U）：⌘⇧U 清未读跳过头了直接
    /// 退回去，不用绕一整圈；跨项目同样先切项目、再切分支。
    func jumpToPreviousUnread() {
        guard let target = previousUnreadTarget else { return }
        select(projectID: target.projectID, roleID: target.roleID)
    }

    /// 下一个正在执行的分支（Slack 跳到下一个未读频道
    /// 的同款思路）：「前往」菜单的禁用状态也看它，
    /// 没有别的分支在跑时菜单项是灰的。
    var nextRunningTarget: (projectID: UUID, roleID: UUID)? {
        RunningJump.nextRunning(projects: data.projects, running: runningRoles,
                                currentProjectID: selectedProjectID,
                                currentRoleID: selectedRoleID)
    }

    /// 跳到下一个正在执行的分支（⌘⌥]）：几个分支同时
    /// 在跑时挨个看它们跑到哪了，跨项目先切项目、再切
    /// 分支，和跳未读同一条路；没有时什么都不做、返回
    /// false。⌘] 是前进到看过的分支，多按一个 ⌥ 是下
    /// 一个正在执行的。
    @discardableResult
    func jumpToNextRunning() -> Bool {
        guard let target = nextRunningTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 上一个正在执行的分支：「前往」菜单的禁用状态
    /// 也看它，没有别的分支在跑时菜单项是灰的。
    var previousRunningTarget: (projectID: UUID, roleID: UUID)? {
        RunningJump.previousRunning(projects: data.projects, running: runningRoles,
                                    currentProjectID: selectedProjectID,
                                    currentRoleID: selectedRoleID)
    }

    /// 跳到上一个正在执行的分支（⌘⌥[）：⌘⌥] 跳过头
    /// 了直接退回去，不用绕一整圈；没有时什么都不做、
    /// 返回 false。
    @discardableResult
    func jumpToPreviousRunning() -> Bool {
        guard let target = previousRunningTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 有草稿的分支 id 集合：草稿存在 UserDefaults 里，
    /// 只有空白不算草稿，和侧边栏草稿标记同一口径。
    private var draftRoleIDs: Set<UUID> {
        let drafts = ComposerDrafts.load()
        return Set(drafts.keys.filter { ComposerDrafts.hasDraft(for: $0, in: drafts) })
    }

    /// 下一个有草稿的分支（Slack 草稿汇总的跳转思路）：
    /// 「前往」菜单的禁用状态也看它，没有别的分支留着
    /// 草稿时菜单项是灰的。
    var nextDraftTarget: (projectID: UUID, roleID: UUID)? {
        DraftJump.nextDraft(projects: data.projects, drafts: draftRoleIDs,
                            currentProjectID: selectedProjectID,
                            currentRoleID: selectedRoleID)
    }

    /// 跳到下一个有草稿的分支（⌘⇧.）：几个分支各留了
    /// 半句口令时挨个回去接着写，跨项目先切项目、再切
    /// 分支，和跳未读同一条路；没有时什么都不做、返回
    /// false。⌘. 是停止当前轮次，多按一个 ⇧ 是跳草稿。
    @discardableResult
    func jumpToNextDraft() -> Bool {
        guard let target = nextDraftTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 上一个有草稿的分支：「前往」菜单的禁用状态也看
    /// 它，没有别的分支留着草稿时菜单项是灰的。
    var previousDraftTarget: (projectID: UUID, roleID: UUID)? {
        DraftJump.previousDraft(projects: data.projects, drafts: draftRoleIDs,
                                currentProjectID: selectedProjectID,
                                currentRoleID: selectedRoleID)
    }

    /// 跳到上一个有草稿的分支（⌘⇧,）：⌘⇧. 跳过头了
    /// 直接退回去，不用绕一整圈；没有时什么都不做、
    /// 返回 false。⌘, 是模型设置，多按一个 ⇧ 是跳草稿。
    @discardableResult
    func jumpToPreviousDraft() -> Bool {
        guard let target = previousDraftTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 下一个有待确认卡的分支（Linear 审队列按分支走
    /// 的思路）：「前往」菜单的禁用状态也看它，没有别
    /// 的分支有卡等着审时菜单项是灰的。
    var nextPendingRoleTarget: (projectID: UUID, roleID: UUID)? {
        PendingJump.nextPending(projects: data.projects,
                                currentProjectID: selectedProjectID,
                                currentRoleID: selectedRoleID)
    }

    /// 跳到下一个有待确认卡的分支（⌘⌥⇧→）：先落到
    /// 有卡等着审的分支上看上下文，再决定审哪张，不用
    /// 在待处理总览里翻；跨项目先切项目、再切分支，和
    /// 跳未读同一条路；没有时什么都不做、返回 false。
    /// ⌘⌥→ 是下一个项目，多按一个 ⇧ 是下一个有待确
    /// 认卡的分支。
    @discardableResult
    func jumpToNextPendingRole() -> Bool {
        guard let target = nextPendingRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 上一个有待确认卡的分支：「前往」菜单的禁用状
    /// 态也看它，没有别的分支有卡等着审时菜单项是灰
    /// 的。
    var previousPendingRoleTarget: (projectID: UUID, roleID: UUID)? {
        PendingJump.previousPending(projects: data.projects,
                                    currentProjectID: selectedProjectID,
                                    currentRoleID: selectedRoleID)
    }

    /// 跳到上一个有待确认卡的分支（⌘⌥⇧←）：⌘⌥⇧→
    /// 跳过头了直接退回去，不用绕一整圈；没有时什么都
    /// 不做、返回 false。
    @discardableResult
    func jumpToPreviousPendingRole() -> Bool {
        guard let target = previousPendingRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 下一个等待回传的分支（Linear 按状态巡视队列的
    /// 思路）：「前往」菜单的禁用状态也看它，没有别
    /// 的分支在等回传时菜单项是灰的。
    var nextAwaitingRoleTarget: (projectID: UUID, roleID: UUID)? {
        AwaitingJump.nextAwaiting(projects: data.projects,
                                  currentProjectID: selectedProjectID,
                                  currentRoleID: selectedRoleID)
    }

    /// 跳到下一个等待回传的分支（⌘⇧→）：派出去的任
    /// 务还没回传时挨个落到派单分支上看等了多久、要
    /// 不要催，不用在侧边栏翻“等待回传”标记；跨项目
    /// 先切项目、再切分支，和跳未读同一条路；没有时
    /// 什么都不做、返回 false。⌘⌥⇧→ 是下一个有待确
    /// 认卡的分支，少按一个 ⌥ 是下一个等待回传的。
    @discardableResult
    func jumpToNextAwaitingRole() -> Bool {
        guard let target = nextAwaitingRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 上一个等待回传的分支：「前往」菜单的禁用状态
    /// 也看它，没有别的分支在等回传时菜单项是灰的。
    var previousAwaitingRoleTarget: (projectID: UUID, roleID: UUID)? {
        AwaitingJump.previousAwaiting(projects: data.projects,
                                      currentProjectID: selectedProjectID,
                                      currentRoleID: selectedRoleID)
    }

    /// 跳到上一个等待回传的分支（⌘⇧←）：⌘⇧→ 跳过
    /// 头了直接退回去，不用绕一整圈；没有时什么都不
    /// 做、返回 false。
    @discardableResult
    func jumpToPreviousAwaitingRole() -> Bool {
        guard let target = previousAwaitingRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 下一个有收藏消息的分支（Slack Saved Items 按
    /// 来源巡视的思路）：「前往」菜单的禁用状态也看
    /// 它，没有别的分支有收藏时菜单项是灰的。
    var nextStarredRoleTarget: (projectID: UUID, roleID: UUID)? {
        StarredJump.nextStarred(projects: data.projects,
                                currentProjectID: selectedProjectID,
                                currentRoleID: selectedRoleID)
    }

    /// 跳到下一个有收藏消息的分支（⌃⌘J）：星标要点
    /// 散在几个分支时挨个落过去连上下文一起看，不用
    /// 开收藏一览逐条点；跨项目先切项目、再切分支，
    /// 和跳未读同一条路；没有时什么都不做、返回
    /// false。⌘⇧J 是下一条收藏消息，多按一个 ⌃ 是
    /// 下一个有收藏的分支；J 记跳转（Jump）。
    @discardableResult
    func jumpToNextStarredRole() -> Bool {
        guard let target = nextStarredRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 上一个有收藏消息的分支：「前往」菜单的禁用状
    /// 态也看它，没有别的分支有收藏时菜单项是灰的。
    var previousStarredRoleTarget: (projectID: UUID, roleID: UUID)? {
        StarredJump.previousStarred(projects: data.projects,
                                    currentProjectID: selectedProjectID,
                                    currentRoleID: selectedRoleID)
    }

    /// 跳到上一个有收藏消息的分支（⌃⌘⇧J）：⌃⌘J
    /// 跳过头了直接退回去，不用绕一整圈；没有时什么
    /// 都不做、返回 false。
    @discardableResult
    func jumpToPreviousStarredRole() -> Bool {
        guard let target = previousStarredRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 下一个有附件的分支（Slack 文件浏览按来源巡视
    /// 的思路）：「前往」菜单的禁用状态也看它，没有
    /// 别的分支有附件时菜单项是灰的。
    var nextAttachmentRoleTarget: (projectID: UUID, roleID: UUID)? {
        AttachmentJump.nextAttachment(projects: data.projects,
                                      currentProjectID: selectedProjectID,
                                      currentRoleID: selectedRoleID)
    }

    /// 跳到下一个有附件的分支（⌃⌘E）：截图和日志散
    /// 在几个分支时挨个落过去连上下文一起看，不用逐
    /// 支开附件一览；跨项目先切项目、再切分支，和跳
    /// 未读同一条路；没有时什么都不做、返回 false。
    /// ⌘⇧E 是下一条带附件的消息，多按一个 ⌃ 是下一
    /// 个有附件的分支。
    @discardableResult
    func jumpToNextAttachmentRole() -> Bool {
        guard let target = nextAttachmentRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 上一个有附件的分支：「前往」菜单的禁用状态也
    /// 看它，没有别的分支有附件时菜单项是灰的。
    var previousAttachmentRoleTarget: (projectID: UUID, roleID: UUID)? {
        AttachmentJump.previousAttachment(projects: data.projects,
                                          currentProjectID: selectedProjectID,
                                          currentRoleID: selectedRoleID)
    }

    /// 跳到上一个有附件的分支（⌃⌘⇧E）：⌃⌘E 跳过
    /// 头了直接退回去，不用绕一整圈；没有时什么都不
    /// 做、返回 false。
    @discardableResult
    func jumpToPreviousAttachmentRole() -> Bool {
        guard let target = previousAttachmentRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 下一个有超期待确认卡的分支（Linear / Todoist
    /// 逾期任务巡视的思路）：「前往」菜单的禁用状态
    /// 也看它，没有别的分支有超期卡时菜单项是灰的。
    var nextOverdueRoleTarget: (projectID: UUID, roleID: UUID)? {
        OverdueJump.nextOverdue(projects: data.projects,
                                currentProjectID: selectedProjectID,
                                currentRoleID: selectedRoleID)
    }

    /// 跳到下一个有超期待确认卡的分支（⌃⌘U）：卡放
    /// 超过一天多半是被漏了，挨个落到有超期卡的接收
    /// 分支上连上下文一起审，不用开待处理总览只看超
    /// 期再逐张点；跨项目先切项目、再切分支，和跳未
    /// 读同一条路；没有时什么都不做、返回 false。
    /// ⌘⇧U 是下一个未读分支，多按一个 ⌃ 是下一个有
    /// 超期卡的分支；U 记紧急（Urgent）。
    @discardableResult
    func jumpToNextOverdueRole() -> Bool {
        guard let target = nextOverdueRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 上一个有超期待确认卡的分支：「前往」菜单的禁
    /// 用状态也看它，没有别的分支有超期卡时菜单项是
    /// 灰的。
    var previousOverdueRoleTarget: (projectID: UUID, roleID: UUID)? {
        OverdueJump.previousOverdue(projects: data.projects,
                                    currentProjectID: selectedProjectID,
                                    currentRoleID: selectedRoleID)
    }

    /// 跳到上一个有超期待确认卡的分支（⌃⌘⇧U）：
    /// ⌃⌘U 跳过头了直接退回去，不用绕一整圈；没有
    /// 时什么都不做、返回 false。
    @discardableResult
    func jumpToPreviousOverdueRole() -> Bool {
        guard let target = previousOverdueRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 下一个有备注待确认卡的分支（Linear 私人备
    /// 注巡视的思路）：「前往」菜单的禁用状态也看
    /// 它，没有别的分支有备注卡时菜单项是灰的。
    var nextNotedRoleTarget: (projectID: UUID, roleID: UUID)? {
        NotedJump.nextNoted(projects: data.projects,
                            currentProjectID: selectedProjectID,
                            currentRoleID: selectedRoleID)
    }

    /// 跳到下一个有备注待确认卡的分支（⌃⌥⌘J）：
    /// 审卡时写下的顾虑散在几个分支里，挨个落到
    /// 有备注卡的接收分支上连上下文一起处理，不
    /// 用开待处理总览只看有备注再逐张点；跨项目
    /// 先切项目、再切分支，和跳未读同一条路；没
    /// 有时什么都不做、返回 false。⌃⌘U 是下一个
    /// 有超期卡的分支，这个键只跳有备注卡的。
    @discardableResult
    func jumpToNextNotedRole() -> Bool {
        guard let target = nextNotedRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 上一个有备注待确认卡的分支：「前往」菜单的
    /// 禁用状态也看它，没有别的分支有备注卡时菜
    /// 单项是灰的。
    var previousNotedRoleTarget: (projectID: UUID, roleID: UUID)? {
        NotedJump.previousNoted(projects: data.projects,
                                currentProjectID: selectedProjectID,
                                currentRoleID: selectedRoleID)
    }

    /// 跳到上一个有备注待确认卡的分支
    /// （⌃⌥⌘⇧J）：⌃⌥⌘J 跳过头了直接退回去，
    /// 不用绕一整圈；没有时什么都不做、返回
    /// false。
    @discardableResult
    func jumpToPreviousNotedRole() -> Bool {
        guard let target = previousNotedRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 下一个验收未完成卡的分支（Linear / GitHub
    /// 任务清单未完成项巡视的思路）：「前往」菜单
    /// 的禁用状态也看它，没有别的分支有验收没勾
    /// 完的卡时菜单项是灰的。
    var nextUncheckedRoleTarget: (projectID: UUID, roleID: UUID)? {
        UncheckedJump.nextUnchecked(projects: data.projects,
                                    currentProjectID: selectedProjectID,
                                    currentRoleID: selectedRoleID)
    }

    /// 跳到下一个验收未完成卡的分支（⌃⌥⌘K）：验
    /// 收没勾完的卡散在几个分支里，挨个落到有未
    /// 完成卡的接收分支上连上下文一起处理，不用
    /// 开待处理总览只看验收未完成再逐张点；跨项
    /// 目先切项目、再切分支，和跳未读同一条路；
    /// 没有时什么都不做、返回 false。⌃⌥⌘J 是下
    /// 一个有备注卡的分支，这个键只跳验收没勾完
    /// 的。
    @discardableResult
    func jumpToNextUncheckedRole() -> Bool {
        guard let target = nextUncheckedRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 上一个验收未完成卡的分支：「前往」菜单的
    /// 禁用状态也看它，没有别的分支有验收没勾完
    /// 的卡时菜单项是灰的。
    var previousUncheckedRoleTarget: (projectID: UUID, roleID: UUID)? {
        UncheckedJump.previousUnchecked(projects: data.projects,
                                        currentProjectID: selectedProjectID,
                                        currentRoleID: selectedRoleID)
    }

    /// 跳到上一个验收未完成卡的分支
    /// （⌃⌥⌘⇧K）：⌃⌥⌘K 跳过头了直接退回去，
    /// 不用绕一整圈；没有时什么都不做、返回
    /// false。
    @discardableResult
    func jumpToPreviousUncheckedRole() -> Bool {
        guard let target = previousUncheckedRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 下一个有附件待确认卡的分支（Slack 搜索按
    /// 内容类型筛的思路）：「前往」菜单的禁用状
    /// 态也看它，没有别的分支有带附件的待确认
    /// 卡时菜单项是灰的。
    var nextAttachmentPendingRoleTarget: (projectID: UUID, roleID: UUID)? {
        AttachmentPendingJump.nextAttachmentPending(projects: data.projects,
                                                    currentProjectID: selectedProjectID,
                                                    currentRoleID: selectedRoleID)
    }

    /// 跳到下一个有附件待确认卡的分支
    /// （⌃⌥⌘L）：跟着截图或文件一起派的卡散在
    /// 几个分支里，挨个落到有附件卡的接收分支
    /// 上连上下文一起处理，不用开待处理总览只
    /// 看有附件再逐张点；跨项目先切项目、再切
    /// 分支，和跳未读同一条路；没有时什么都不
    /// 做、返回 false。⌃⌘E 是下一个有附件消息
    /// 的分支，这个键只跳有附件待确认卡的。
    @discardableResult
    func jumpToNextAttachmentPendingRole() -> Bool {
        guard let target = nextAttachmentPendingRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 上一个有附件待确认卡的分支：「前往」菜单
    /// 的禁用状态也看它，没有别的分支有带附件
    /// 的待确认卡时菜单项是灰的。
    var previousAttachmentPendingRoleTarget: (projectID: UUID, roleID: UUID)? {
        AttachmentPendingJump.previousAttachmentPending(projects: data.projects,
                                                        currentProjectID: selectedProjectID,
                                                        currentRoleID: selectedRoleID)
    }

    /// 跳到上一个有附件待确认卡的分支
    /// （⌃⌥⌘⇧L）：⌃⌥⌘L 跳过头了直接退回
    /// 去，不用绕一整圈；没有时什么都不做、返
    /// 回 false。
    @discardableResult
    func jumpToPreviousAttachmentPendingRole() -> Bool {
        guard let target = previousAttachmentPendingRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 下一个置顶分支（Slack 钉选频道巡视的思
    /// 路）：「前往」菜单的禁用状态也看它，没有
    /// 别的分支置顶时菜单项是灰的。
    var nextPinnedRoleTarget: (projectID: UUID, roleID: UUID)? {
        PinnedJump.nextPinned(projects: data.projects,
                              currentProjectID: selectedProjectID,
                              currentRoleID: selectedRoleID)
    }

    /// 跳到下一个置顶分支（⌃⌥⌘M）：置顶就是标
    /// 了「这几支最重要」，挨个落到各项目置顶的
    /// 分支上巡视，不用 ⌘K 只看置顶再敲字选；
    /// 跨项目先切项目、再切分支，和跳未读同一
    /// 条路；没有时什么都不做、返回 false。
    @discardableResult
    func jumpToNextPinnedRole() -> Bool {
        guard let target = nextPinnedRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 上一个置顶分支：「前往」菜单的禁用状态也
    /// 看它，没有别的分支置顶时菜单项是灰的。
    var previousPinnedRoleTarget: (projectID: UUID, roleID: UUID)? {
        PinnedJump.previousPinned(projects: data.projects,
                                  currentProjectID: selectedProjectID,
                                  currentRoleID: selectedRoleID)
    }

    /// 跳到上一个置顶分支（⌃⌥⌘⇧M）：⌃⌥⌘M
    /// 跳过头了直接退回去，不用绕一整圈；没有
    /// 时什么都不做、返回 false。
    @discardableResult
    func jumpToPreviousPinnedRole() -> Bool {
        guard let target = previousPinnedRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 下一个已归档分支（Slack / Linear 归档巡视
    /// 的思路）：「前往」菜单的禁用状态也看它，
    /// 没有别的分支已归档时菜单项是灰的。
    var nextArchivedRoleTarget: (projectID: UUID, roleID: UUID)? {
        ArchivedJump.nextArchived(projects: data.projects,
                                  currentProjectID: selectedProjectID,
                                  currentRoleID: selectedRoleID)
    }

    /// 跳到下一个已归档分支（⌃⌥⌘O）：做完收起
    /// 来的分支散在几个项目里，挨个落过去巡视，
    /// 看完决定恢复还是删掉，不用 ⌘K 只看已归档
    /// 再敲字选；跨项目先切项目、再切分支，和跳
    /// 未读同一条路；没有时什么都不做、返回
    /// false。
    @discardableResult
    func jumpToNextArchivedRole() -> Bool {
        guard let target = nextArchivedRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 上一个已归档分支：「前往」菜单的禁用状态
    /// 也看它，没有别的分支已归档时菜单项是灰
    /// 的。
    var previousArchivedRoleTarget: (projectID: UUID, roleID: UUID)? {
        ArchivedJump.previousArchived(projects: data.projects,
                                      currentProjectID: selectedProjectID,
                                      currentRoleID: selectedRoleID)
    }

    /// 跳到上一个已归档分支（⌃⌥⌘⇧O）：⌃⌥⌘O
    /// 跳过头了直接退回去，不用绕一整圈；没有时
    /// 什么都不做、返回 false。
    @discardableResult
    func jumpToPreviousArchivedRole() -> Bool {
        guard let target = previousArchivedRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 下一个有分支备注的分支（Linear / Notion 分
    /// 支说明巡视的思路）：「前往」菜单的禁用状
    /// 态也看它，没有别的分支写了备注时菜单项是
    /// 灰的。
    var nextBranchNoteRoleTarget: (projectID: UUID, roleID: UUID)? {
        BranchNoteJump.nextBranchNote(projects: data.projects,
                                      currentProjectID: selectedProjectID,
                                      currentRoleID: selectedRoleID)
    }

    /// 跳到下一个有分支备注的分支（⌃⌥⌘R）：备
    /// 注写了「这支负责什么」，挨个落到各项目写
    /// 了备注的分支上巡视，顺手把过时的备注改
    /// 掉，不用 ⌘K 按备注过滤再敲字选；跨项目先
    /// 切项目、再切分支，和跳未读同一条路；没有
    /// 时什么都不做、返回 false。⌃⌥⌘J 是下一个
    /// 有备注待确认卡的分支，这个键只跳分支本身
    /// 写了备注的。
    @discardableResult
    func jumpToNextBranchNoteRole() -> Bool {
        guard let target = nextBranchNoteRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 上一个有分支备注的分支：「前往」菜单的禁
    /// 用状态也看它，没有别的分支写了备注时菜单
    /// 项是灰的。
    var previousBranchNoteRoleTarget: (projectID: UUID, roleID: UUID)? {
        BranchNoteJump.previousBranchNote(projects: data.projects,
                                          currentProjectID: selectedProjectID,
                                          currentRoleID: selectedRoleID)
    }

    /// 跳到上一个有分支备注的分支（⌃⌥⌘⇧R）：
    /// ⌃⌥⌘R 跳过头了直接退回去，不用绕一整圈；
    /// 没有时什么都不做、返回 false。
    @discardableResult
    func jumpToPreviousBranchNoteRole() -> Bool {
        guard let target = previousBranchNoteRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 下一个有已中止消息的分支（GitHub Actions
    /// 失败运行巡视的思路）：「前往」菜单的禁用
    /// 状态也看它，没有别的分支有已中止消息时菜
    /// 单项是灰的。
    var nextCancelledRoleTarget: (projectID: UUID, roleID: UUID)? {
        CancelledJump.nextCancelled(projects: data.projects,
                                    currentProjectID: selectedProjectID,
                                    currentRoleID: selectedRoleID)
    }

    /// 跳到下一个有已中止消息的分支（⌃⌥⌘S）：
    /// 中止过的轮次多半还欠一个交代，挨个落到各
    /// 项目有已中止消息的分支上巡视，决定重新生
    /// 成还是就这么算了，不用全局搜索只看已中止
    /// 逐条点；跨项目先切项目、再切分支，和跳未
    /// 读同一条路；没有时什么都不做、返回
    /// false。⌘⇧= 是下一条已中止消息，这个键跳
    /// 的是分支。
    @discardableResult
    func jumpToNextCancelledRole() -> Bool {
        guard let target = nextCancelledRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 上一个有已中止消息的分支：「前往」菜单的
    /// 禁用状态也看它，没有别的分支有已中止消息
    /// 时菜单项是灰的。
    var previousCancelledRoleTarget: (projectID: UUID, roleID: UUID)? {
        CancelledJump.previousCancelled(projects: data.projects,
                                        currentProjectID: selectedProjectID,
                                        currentRoleID: selectedRoleID)
    }

    /// 跳到上一个有已中止消息的分支（⌃⌥⌘⇧S）：
    /// ⌃⌥⌘S 跳过头了直接退回去，不用绕一整圈；
    /// 没有时什么都不做、返回 false。
    @discardableResult
    func jumpToPreviousCancelledRole() -> Bool {
        guard let target = previousCancelledRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 下一个已绑会话的分支（Slack 已连外部频道
    /// 的巡视思路）：「前往」菜单的禁用状态也看
    /// 它，没有别的分支绑了原生会话时菜单项是灰
    /// 的。
    var nextBoundSessionRoleTarget: (projectID: UUID, roleID: UUID)? {
        BoundSessionJump.nextBoundSession(projects: data.projects,
                                          currentProjectID: selectedProjectID,
                                          currentRoleID: selectedRoleID)
    }

    /// 跳到下一个已绑会话的分支（⌃⌥⌘T）：绑了
    /// Codex / Claude 原生会话的分支散在几个项
    /// 目里，挨个落过去巡视，确认绑的还是想要的
    /// 那段对话，不用挨个点开看分支设置；跨项目
    /// 先切项目、再切分支，和跳未读同一条路；没
    /// 有时什么都不做、返回 false。
    @discardableResult
    func jumpToNextBoundSessionRole() -> Bool {
        guard let target = nextBoundSessionRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 上一个已绑会话的分支：「前往」菜单的禁用
    /// 状态也看它，没有别的分支绑了原生会话时菜
    /// 单项是灰的。
    var previousBoundSessionRoleTarget: (projectID: UUID, roleID: UUID)? {
        BoundSessionJump.previousBoundSession(projects: data.projects,
                                              currentProjectID: selectedProjectID,
                                              currentRoleID: selectedRoleID)
    }

    /// 跳到上一个已绑会话的分支（⌃⌥⌘⇧T）：
    /// ⌃⌥⌘T 跳过头了直接退回去，不用绕一整圈；
    /// 没有时什么都不做、返回 false。
    @discardableResult
    func jumpToPreviousBoundSessionRole() -> Bool {
        guard let target = previousBoundSessionRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 下一个有排队消息的分支（Slack 待发队列巡
    /// 视的思路）：「前往」菜单的禁用状态也看
    /// 它，没有别的分支排了消息时菜单项是灰的。
    var nextQueuedRoleTarget: (projectID: UUID, roleID: UUID)? {
        QueuedJump.nextQueued(projects: data.projects,
                              queuedRoleIDs: Set(queuedMessages.filter { !$0.value.isEmpty }.keys),
                              currentProjectID: selectedProjectID,
                              currentRoleID: selectedRoleID)
    }

    /// 跳到下一个有排队消息的分支（⌃⌥⌘U）：几
    /// 支分支都排了等着发的口令时，挨个落过去巡
    /// 视，决定撤回还是调序，不用挨个点开看排队
    /// 条；跨项目先切项目、再切分支，和跳未读同
    /// 一条路；没有时什么都不做、返回 false。
    @discardableResult
    func jumpToNextQueuedRole() -> Bool {
        guard let target = nextQueuedRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 上一个有排队消息的分支：「前往」菜单的禁
    /// 用状态也看它，没有别的分支排了消息时菜单
    /// 项是灰的。
    var previousQueuedRoleTarget: (projectID: UUID, roleID: UUID)? {
        QueuedJump.previousQueued(projects: data.projects,
                                  queuedRoleIDs: Set(queuedMessages.filter { !$0.value.isEmpty }.keys),
                                  currentProjectID: selectedProjectID,
                                  currentRoleID: selectedRoleID)
    }

    /// 跳到上一个有排队消息的分支（⌃⌥⌘⇧U）：
    /// ⌃⌥⌘U 跳过头了直接退回去，不用绕一整圈；
    /// 没有时什么都不做、返回 false。
    @discardableResult
    func jumpToPreviousQueuedRole() -> Bool {
        guard let target = previousQueuedRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 下一个最近一轮失败的分支（GitHub Actions
    /// 失败运行巡视的思路）：「前往」菜单的禁用
    /// 状态也看它，没有别的分支最近一轮失败时菜
    /// 单项是灰的。
    var nextFailedTurnRoleTarget: (projectID: UUID, roleID: UUID)? {
        FailedTurnJump.nextFailedTurn(projects: data.projects,
                                      currentProjectID: selectedProjectID,
                                      currentRoleID: selectedRoleID)
    }

    /// 跳到下一个最近一轮失败的分支（⌃⌥⌘V）：几
    /// 支分支最近一轮跑挂了时，挨个落过去巡视，
    /// 决定重新生成还是改口令，不用挨个点开看失
    /// 败横幅；跨项目先切项目、再切分支，和跳未
    /// 读同一条路；没有时什么都不做、返回 false。
    @discardableResult
    func jumpToNextFailedTurnRole() -> Bool {
        guard let target = nextFailedTurnRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 上一个最近一轮失败的分支：「前往」菜单的
    /// 禁用状态也看它，没有别的分支最近一轮失败
    /// 时菜单项是灰的。
    var previousFailedTurnRoleTarget: (projectID: UUID, roleID: UUID)? {
        FailedTurnJump.previousFailedTurn(projects: data.projects,
                                          currentProjectID: selectedProjectID,
                                          currentRoleID: selectedRoleID)
    }

    /// 跳到上一个最近一轮失败的分支（⌃⌥⌘⇧V）：
    /// ⌃⌥⌘V 跳过头了直接退回去，不用绕一整圈；
    /// 没有时什么都不做、返回 false。
    @discardableResult
    func jumpToPreviousFailedTurnRole() -> Bool {
        guard let target = previousFailedTurnRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 下一个子需求分支（Linear 子任务巡视的思
    /// 路）：「前往」菜单的禁用状态也看它，没有
    /// 别的子需求分支时菜单项是灰的。
    var nextRequirementRoleTarget: (projectID: UUID, roleID: UUID)? {
        RequirementJump.nextRequirement(projects: data.projects,
                                        currentProjectID: selectedProjectID,
                                        currentRoleID: selectedRoleID)
    }

    /// 跳到下一个子需求分支（⌃⌥⌘W）：子需求分
    /// 支散在几个项目里时，挨个落过去巡视，看子
    /// PRD 讨论到哪了，不用挨个项目翻侧边栏；跨
    /// 项目先切项目、再切分支，和跳未读同一条
    /// 路；没有时什么都不做、返回 false。
    @discardableResult
    func jumpToNextRequirementRole() -> Bool {
        guard let target = nextRequirementRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 上一个子需求分支：「前往」菜单的禁用状态
    /// 也看它，没有别的子需求分支时菜单项是灰
    /// 的。
    var previousRequirementRoleTarget: (projectID: UUID, roleID: UUID)? {
        RequirementJump.previousRequirement(projects: data.projects,
                                            currentProjectID: selectedProjectID,
                                            currentRoleID: selectedRoleID)
    }

    /// 跳到上一个子需求分支（⌃⌥⌘⇧W）：⌃⌥⌘W
    /// 跳过头了直接退回去，不用绕一整圈；没有时
    /// 什么都不做、返回 false。
    @discardableResult
    func jumpToPreviousRequirementRole() -> Bool {
        guard let target = previousRequirementRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 下一个空对话分支（Slack 空频道清理巡视的
    /// 思路）：「前往」菜单的禁用状态也看它，没
    /// 有别的空对话分支时菜单项是灰的。
    var nextEmptyConversationRoleTarget: (projectID: UUID, roleID: UUID)? {
        EmptyConversationJump.nextEmptyConversation(projects: data.projects,
                                                    currentProjectID: selectedProjectID,
                                                    currentRoleID: selectedRoleID)
    }

    /// 跳到下一个空对话分支（⌃⌥⌘X）：新建了没
    /// 开聊、或清过对话的分支散在几个项目里时，
    /// 挨个落过去巡视，决定开场还是归档删掉，不
    /// 用挨个点开看是不是空的；跨项目先切项目、
    /// 再切分支，和跳未读同一条路；没有时什么都
    /// 不做、返回 false。
    @discardableResult
    func jumpToNextEmptyConversationRole() -> Bool {
        guard let target = nextEmptyConversationRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 上一个空对话分支：「前往」菜单的禁用状态
    /// 也看它，没有别的空对话分支时菜单项是灰
    /// 的。
    var previousEmptyConversationRoleTarget: (projectID: UUID, roleID: UUID)? {
        EmptyConversationJump.previousEmptyConversation(projects: data.projects,
                                                        currentProjectID: selectedProjectID,
                                                        currentRoleID: selectedRoleID)
    }

    /// 跳到上一个空对话分支（⌃⌥⌘⇧X）：⌃⌥⌘X
    /// 跳过头了直接退回去，不用绕一整圈；没有时
    /// 什么都不做、返回 false。
    @discardableResult
    func jumpToPreviousEmptyConversationRole() -> Bool {
        guard let target = previousEmptyConversationRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 下一个开发分支（Linear 按角色巡视的思路）：「前
    /// 往」菜单的禁用状态也看它，没有别的开发分支
    /// 时菜单项是灰的。
    var nextDeveloperRoleTarget: (projectID: UUID, roleID: UUID)? {
        DeveloperJump.nextDeveloper(projects: data.projects,
                      currentProjectID: selectedProjectID,
                      currentRoleID: selectedRoleID)
    }

    /// 跳到下一个开发分支（⌃⌥⌘Y）：开发分支散在几个
    /// 项目里时，挨个落过去巡视，不用挨个项目翻
    /// 侧边栏；跨项目先切项目、再切分支，和跳未
    /// 读同一条路；没有时什么都不做、返回 false。
    @discardableResult
    func jumpToNextDeveloperRole() -> Bool {
        guard let target = nextDeveloperRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 上一个开发分支（Linear 按角色巡视的思路）：「前
    /// 往」菜单的禁用状态也看它，没有别的开发分支
    /// 时菜单项是灰的。
    var previousDeveloperRoleTarget: (projectID: UUID, roleID: UUID)? {
        DeveloperJump.previousDeveloper(projects: data.projects,
                      currentProjectID: selectedProjectID,
                      currentRoleID: selectedRoleID)
    }

    /// 跳到上一个开发分支（⌃⌥⌘⇧Y）：开发分支散在几个
    /// 项目里时，挨个落过去巡视，不用挨个项目翻
    /// 侧边栏；跨项目先切项目、再切分支，和跳未
    /// 读同一条路；没有时什么都不做、返回 false。
    @discardableResult
    func jumpToPreviousDeveloperRole() -> Bool {
        guard let target = previousDeveloperRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 下一个测试分支（Linear 按角色巡视的思路）：「前
    /// 往」菜单的禁用状态也看它，没有别的测试分支
    /// 时菜单项是灰的。
    var nextTesterRoleTarget: (projectID: UUID, roleID: UUID)? {
        TesterJump.nextTester(projects: data.projects,
                      currentProjectID: selectedProjectID,
                      currentRoleID: selectedRoleID)
    }

    /// 跳到下一个测试分支（⌃⌥⌘Z）：测试分支散在几个
    /// 项目里时，挨个落过去巡视，不用挨个项目翻
    /// 侧边栏；跨项目先切项目、再切分支，和跳未
    /// 读同一条路；没有时什么都不做、返回 false。
    @discardableResult
    func jumpToNextTesterRole() -> Bool {
        guard let target = nextTesterRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 上一个测试分支（Linear 按角色巡视的思路）：「前
    /// 往」菜单的禁用状态也看它，没有别的测试分支
    /// 时菜单项是灰的。
    var previousTesterRoleTarget: (projectID: UUID, roleID: UUID)? {
        TesterJump.previousTester(projects: data.projects,
                      currentProjectID: selectedProjectID,
                      currentRoleID: selectedRoleID)
    }

    /// 跳到上一个测试分支（⌃⌥⌘⇧Z）：测试分支散在几个
    /// 项目里时，挨个落过去巡视，不用挨个项目翻
    /// 侧边栏；跨项目先切项目、再切分支，和跳未
    /// 读同一条路；没有时什么都不做、返回 false。
    @discardableResult
    func jumpToPreviousTesterRole() -> Bool {
        guard let target = previousTesterRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }


    /// 下一个主业务分支：「前往」菜单的禁用状态也看它，没有别的主业务分支时菜单项是灰的。
    var nextBusinessRoleTarget: (projectID: UUID, roleID: UUID)? {
        BusinessJump.nextBusiness(projects: data.projects,
                      currentProjectID: selectedProjectID,
                      currentRoleID: selectedRoleID)
    }

    /// 跳到下一个主业务分支（⌃⌥⌘;）：挨个落过去巡视，不用挨个项目翻侧边栏；跨项目先切项目、再切分支，和跳未读同一条路；没有时什么都不做、返回 false。
    @discardableResult
    func jumpToNextBusinessRole() -> Bool {
        guard let target = nextBusinessRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }


    /// 上一个主业务分支：「前往」菜单的禁用状态也看它，没有别的主业务分支时菜单项是灰的。
    var previousBusinessRoleTarget: (projectID: UUID, roleID: UUID)? {
        BusinessJump.previousBusiness(projects: data.projects,
                      currentProjectID: selectedProjectID,
                      currentRoleID: selectedRoleID)
    }

    /// 跳到上一个主业务分支（⌃⌥⌘⇧;）：挨个落过去巡视，不用挨个项目翻侧边栏；跨项目先切项目、再切分支，和跳未读同一条路；没有时什么都不做、返回 false。
    @discardableResult
    func jumpToPreviousBusinessRole() -> Bool {
        guard let target = previousBusinessRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }


    /// 下一个改 Bug 分支：「前往」菜单的禁用状态也看它，没有别的改 Bug 分支时菜单项是灰的。
    var nextFixerRoleTarget: (projectID: UUID, roleID: UUID)? {
        FixerJump.nextFixer(projects: data.projects,
                      currentProjectID: selectedProjectID,
                      currentRoleID: selectedRoleID)
    }

    /// 跳到下一个改 Bug 分支（⌃⌥⌘,）：挨个落过去巡视，不用挨个项目翻侧边栏；跨项目先切项目、再切分支，和跳未读同一条路；没有时什么都不做、返回 false。
    @discardableResult
    func jumpToNextFixerRole() -> Bool {
        guard let target = nextFixerRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }


    /// 上一个改 Bug 分支：「前往」菜单的禁用状态也看它，没有别的改 Bug 分支时菜单项是灰的。
    var previousFixerRoleTarget: (projectID: UUID, roleID: UUID)? {
        FixerJump.previousFixer(projects: data.projects,
                      currentProjectID: selectedProjectID,
                      currentRoleID: selectedRoleID)
    }

    /// 跳到上一个改 Bug 分支（⌃⌥⌘⇧,）：挨个落过去巡视，不用挨个项目翻侧边栏；跨项目先切项目、再切分支，和跳未读同一条路；没有时什么都不做、返回 false。
    @discardableResult
    func jumpToPreviousFixerRole() -> Bool {
        guard let target = previousFixerRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }


    /// 下一个 Claude 分支：「前往」菜单的禁用状态也看它，没有别的 Claude 分支时菜单项是灰的。
    var nextClaudeRoleTarget: (projectID: UUID, roleID: UUID)? {
        ClaudeJump.nextClaude(projects: data.projects,
                      currentProjectID: selectedProjectID,
                      currentRoleID: selectedRoleID)
    }

    /// 跳到下一个 Claude 分支（⌃⌥⌘.）：挨个落过去巡视，不用挨个项目翻侧边栏；跨项目先切项目、再切分支，和跳未读同一条路；没有时什么都不做、返回 false。
    @discardableResult
    func jumpToNextClaudeRole() -> Bool {
        guard let target = nextClaudeRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 上一个 Claude 分支：「前往」菜单的禁用状态也看它，没有别的Claude分支时菜单项是灰的。
    var previousClaudeRoleTarget: (projectID: UUID, roleID: UUID)? {
        ClaudeJump.previousClaude(projects: data.projects,
                      currentProjectID: selectedProjectID,
                      currentRoleID: selectedRoleID)
    }

    /// 跳到上一个 Claude 分支（⌃⌥⌘⇧.）：挨个落过去巡视，不用挨个项目翻侧边栏；跨项目先切项目、再切分支，和跳未读同一条路；没有时什么都不做、返回 false。
    @discardableResult
    func jumpToPreviousClaudeRole() -> Bool {
        guard let target = previousClaudeRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 下一个 Codex 分支：「前往」菜单的禁用状态也看它，没有别的Codex分支时菜单项是灰的。
    var nextCodexRoleTarget: (projectID: UUID, roleID: UUID)? {
        CodexJump.nextCodex(projects: data.projects,
                      currentProjectID: selectedProjectID,
                      currentRoleID: selectedRoleID)
    }

    /// 跳到下一个 Codex 分支（⌃⌥⌘/）：挨个落过去巡视，不用挨个项目翻侧边栏；跨项目先切项目、再切分支，和跳未读同一条路；没有时什么都不做、返回 false。
    @discardableResult
    func jumpToNextCodexRole() -> Bool {
        guard let target = nextCodexRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 上一个 Codex 分支：「前往」菜单的禁用状态也看它，没有别的Codex分支时菜单项是灰的。
    var previousCodexRoleTarget: (projectID: UUID, roleID: UUID)? {
        CodexJump.previousCodex(projects: data.projects,
                      currentProjectID: selectedProjectID,
                      currentRoleID: selectedRoleID)
    }

    /// 跳到上一个 Codex 分支（⌃⌥⌘⇧/）：挨个落过去巡视，不用挨个项目翻侧边栏；跨项目先切项目、再切分支，和跳未读同一条路；没有时什么都不做、返回 false。
    @discardableResult
    func jumpToPreviousCodexRole() -> Bool {
        guard let target = previousCodexRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 下一个自配模型分支：「前往」菜单的禁用状态也看它，没有别的自配模型分支时菜单项是灰的。
    var nextCompatibleRoleTarget: (projectID: UUID, roleID: UUID)? {
        CompatibleJump.nextCompatible(projects: data.projects,
                      currentProjectID: selectedProjectID,
                      currentRoleID: selectedRoleID)
    }

    /// 跳到下一个自配模型分支（⌃⌥⌘'）：挨个落过去巡视，不用挨个项目翻侧边栏；跨项目先切项目、再切分支，和跳未读同一条路；没有时什么都不做、返回 false。
    @discardableResult
    func jumpToNextCompatibleRole() -> Bool {
        guard let target = nextCompatibleRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 上一个自配模型分支：「前往」菜单的禁用状态也看它，没有别的自配模型分支时菜单项是灰的。
    var previousCompatibleRoleTarget: (projectID: UUID, roleID: UUID)? {
        CompatibleJump.previousCompatible(projects: data.projects,
                      currentProjectID: selectedProjectID,
                      currentRoleID: selectedRoleID)
    }

    /// 跳到上一个自配模型分支（⌃⌥⌘⇧'）：挨个落过去巡视，不用挨个项目翻侧边栏；跨项目先切项目、再切分支，和跳未读同一条路；没有时什么都不做、返回 false。
    @discardableResult
    func jumpToPreviousCompatibleRole() -> Bool {
        guard let target = previousCompatibleRoleTarget else { return false }
        select(projectID: target.projectID, roleID: target.roleID)
        return true
    }

    /// 正在看的分支新消息算已读：轮次里追加消息时，如果该分支正被看着，
    /// 已读数跟到当前消息数，免得切走再回来时把刚看过的消息算成未读。
    private func markReadIfSelected(_ roleID: UUID, in project: inout RelayProject) {
        guard roleID == selectedRoleID, var role = project.role(roleID) else { return }
        role.readCount = role.messages.count
        project.roles.replaceByID(role)
    }

    func addProject(name: String, directory: String, note: String = "") {
        guard let path = validDirectory(directory) else { return }
        if let existing = data.projects.first(where: { $0.directory == path }) {
            selectProject(existing.id)
            return
        }
        let name = name.trimmed
        let project = RelayProject(name: name.isEmpty ? URL(fileURLWithPath: path).lastPathComponent : name,
                                   directory: path, note: note.trimmed)
        var next = data
        next.projects.append(project)
        next.lastProject = project.id
        guard apply(next) else { return }
        selectedProjectID = project.id
        selectedRoleID = project.business?.id
        recordVisit()
    }

    func saveProject(_ id: UUID, name: String, directory: String, note: String = "") -> Bool {
        guard let project = data.projects.first(where: { $0.id == id }),
              let path = validDirectory(directory) else { return false }
        if path != project.directory, project.roles.contains(where: { isRunning($0.id) }) {
            errorMessage = "请等项目中的会话执行结束，再更换工作目录。"
            return false
        }
        guard !data.projects.contains(where: { $0.id != id && $0.directory == path }) else {
            errorMessage = "这个目录已用于另一个项目。"
            return false
        }
        return update(id) {
            $0.name = name.trimmed.isEmpty ? URL(fileURLWithPath: path).lastPathComponent : name.trimmed
            $0.directory = path
            $0.note = note.trimmed
        }
    }

    func addRole(kind: RoleKind, name: String) {
        guard let project else { return }
        var role = RelayRole(kind: kind)
        if !name.trimmed.isEmpty { role.name = name.trimmed }
        guard !project.roles.contains(where: { $0.name == role.name }) else {
            errorMessage = "这个项目已有同名对话。"
            return
        }
        if update(project.id, { $0.roles.append(role) }) { selectedRoleID = role.id }
    }

    /// 复制分支（Slack / Linear 的复制思路）：再开一条同配置的开发分支并行干活时，
    /// 不用重新填提供方、模型和提示词；副本是全新对话，不带旧消息、会话绑定和
    /// 耗时统计，名字自动加“副本”后缀避免和原分支同名；主业务只有一个，不复制。
    @discardableResult
    func duplicateRole(_ id: UUID) -> Bool {
        guard let project, let role = project.role(id), role.kind != .business else { return false }
        var copy = RelayRole(kind: role.kind)
        copy.name = RoleNaming.copyName(for: role.name, existing: project.roles.map(\.name))
        copy.instructions = role.instructions
        copy.allowTestWorkspaceWrites = role.allowTestWorkspaceWrites
        copy.provider = role.provider
        copy.model = role.model
        copy.modelConnectionID = role.modelConnectionID
        copy.note = role.note
        if update(project.id, { $0.roles.append(copy) }) {
            selectedRoleID = copy.id
            // 复制完落到副本上也是一次切换：记进访问历史，⌘[
            // 能退回刚复制的那支，不用在侧边栏重新找。
            recordVisit()
            return true
        }
        return false
    }

    /// 当前分支能不能复制：「对话」菜单的禁用状态看它——
    /// 主业务分支不能复制（每个项目只有一个主业务），正在
    /// 执行的也不能（和侧边栏右键同一口径），已归档的先
    /// 恢复再复制。
    var canDuplicateCurrentRole: Bool {
        guard let role else { return false }
        return role.kind != .business && !role.archived && !isRunning(role.id)
    }

    /// 复制当前分支（VS Code 复制文件的键盘思路）：照着这支
    /// 的配置再开一支时 ⌘⌥⇧N 直接复制并落到副本上，不用回
    /// 侧边栏右键找；不能复制时什么都不做、返回 false。
    @discardableResult
    func duplicateCurrentRole() -> Bool {
        guard canDuplicateCurrentRole, let role else { return false }
        return duplicateRole(role.id)
    }

    func saveRole(_ role: RelayRole) -> Bool {
        guard let project, let old = project.role(role.id), !isRunning(role.id) else { return false }
        var next = role
        next.name = next.name.trimmed
        next.note = next.note.trimmed
        let session = next.sessionID?.trimmed
        next.sessionID = next.provider == .compatible || session?.isEmpty != false ? nil : session
        if let id = next.sessionID, let uuid = UUID(uuidString: id) {
            next.sessionID = uuid.uuidString.lowercased()
        }
        next.model = next.model.trimmed
        next.endpoint = ""
        if next.provider != .compatible { next.modelConnectionID = nil }
        next.instructions = next.instructions.trimmed
        if next.instructions.isEmpty { next.instructions = next.kind.instructions }
        next.archived = old.archived
        guard !next.name.isEmpty else {
            errorMessage = "请填写对话名称。"
            return false
        }
        guard !project.roles.contains(where: { $0.id != next.id && $0.name == next.name }) else {
            errorMessage = "这个项目已有同名对话。"
            return false
        }

        if let session = next.sessionID,
           data.projects.flatMap(\.roles).contains(where: { $0.id != next.id && $0.provider == next.provider && $0.sessionID?.lowercased() == session.lowercased() }) {
            errorMessage = "这个会话已绑定到另一个对话分支。"
            return false
        }
        if next.provider != old.provider || next.modelConnectionID != old.modelConnectionID || next.model != old.model {
            do { _ = try resolvedRole(next) } catch {
                errorMessage = error.localizedDescription
                return false
            }
        }

        let oldKey = conversationKey(old)
        let newKey = conversationKey(next)
        var archives = old.conversationArchives ?? [:]
        next.messages = old.messages
        if oldKey != newKey {
            if !old.messages.isEmpty { archives[oldKey] = old.messages }
            let legacyKey = modelCatalog.connection(next.modelConnectionID)
                .map { legacyConversationKey(endpoint: $0.endpoint, model: next.model) }
            next.messages = archives.removeValue(forKey: newKey)
                ?? legacyKey.flatMap { archives.removeValue(forKey: $0) } ?? []
        }
        next.conversationArchives = archives
        return update(project.id) { project in
            project.roles.replaceByID(next)
        }
    }

    func switchModel(_ selection: ModelSelection, for roleID: UUID) {
        guard var role = project?.role(roleID), !role.archived, !isRunning(roleID),
              role.modelSelection != selection else { return }
        role.modelSelection = selection
        _ = saveRole(role)
    }

    /// 模型快速切换（Raycast 循环切换的思路）：在当前提供方的可用模型里
    /// 循环切到下一个，绕一圈回到开头；正在执行、没有分支或只有一个模型时不动。
    func cycleModel() {
        guard let role, !isRunning(role.id) else { return }
        let choices = modelCatalog.choices(for: role.provider)
        guard let next = ModelCycle.next(choices: choices, current: role.modelSelection) else { return }
        switchModel(next.selection, for: role.id)
    }

    /// 模型快速切换退一步（Raycast 循环切换的反方向）：
    /// ⌘⌥M 切过头、想回到刚才那个模型时 ⌘⌥- 直接退回来，
    /// 不用再绕一整圈；正在执行、没有分支或只有一个模型
    /// 时不动，和下一个模型同一口径。
    func cycleModelPrevious() {
        guard let role, !isRunning(role.id) else { return }
        let choices = modelCatalog.choices(for: role.provider)
        guard let previous = ModelCycle.previous(choices: choices, current: role.modelSelection) else { return }
        switchModel(previous.selection, for: role.id)
    }

    @discardableResult
    func archiveRole(_ id: UUID) -> Bool {
        // 归档分支（Slack / Linear 的归档思路）：做完的分支先收起来，不用删掉
        // 历史；主业务是项目的结构支柱，不能归档。正在执行或还有未完成交接
        // 时不能归档，先把卡处理完。
        guard let project, let role = project.role(id), role.kind != .business else { return false }
        guard !isRunning(id), queuedCount(for: id) == 0 else {
            errorMessage = "请先处理此分支正在执行或排队的消息，再归档。"
            return false
        }
        let unfinished: Set<CardStatus> = [.pending, .sending, .uncertain, .failed]
        if project.cards.contains(where: {
            ($0.source == id || $0.target == id) && unfinished.contains($0.status)
        }) {
            errorMessage = "请先处理这个对话的待确认或未完成交接。"
            return false
        }
        var next = role
        next.archived = true
        return update(project.id) { $0.roles.replaceByID(next) }
    }

    @discardableResult
    func restoreRole(_ id: UUID) -> Bool {
        guard let project, var role = project.role(id) else { return false }
        role.archived = false
        return update(project.id) { $0.roles.replaceByID(role) }
    }

    /// 当前分支能不能归档 / 恢复：「对话」菜单的禁用状态看
    /// 它——主业务不能归档，正在执行的也不能；已经归档的
    /// 随时能恢复。还有未完成交接时菜单不禁用，按下去走
    /// archiveRole 的报错，和侧边栏右键同一口径。
    var canToggleArchiveCurrentRole: Bool {
        guard let role, role.kind != .business else { return false }
        return role.archived || !isRunning(role.id)
    }

    /// 归档 / 恢复当前分支（Linear 归档任务的键盘思路）：
    /// 这支做完了 ⌘⌥⇧A 直接收起来，归档错了再按一次恢复，
    /// 不用回侧边栏右键找；主业务和正在执行的什么都不做。
    @discardableResult
    func toggleArchiveCurrentRole() -> Bool {
        guard canToggleArchiveCurrentRole, let role else { return false }
        return role.archived ? restoreRole(role.id) : archiveRole(role.id)
    }

    /// 删除一个对话分支（Slack / Linear 的删除确认思路）：删了就没了，所以
    /// 只在分支设置和侧边栏右键里提供，且删除前要二次确认。
    /// 主业务分支是项目的结构支柱，不能删；正在执行不能删；正在发送中的交接
    /// （对方正在跑）也不能删，免得轮次结束时回写到已删的分支。
    /// 其余未完成的交接随分支一起撤销（状态改为已取消），已送达/已回传的
    /// 记录保留，来源/接收分支显示为已删除。删的是当前选中的分支时切回主业务。
    @discardableResult
    func deleteRole(_ id: UUID) -> Bool {
        guard let project, let role = project.role(id), role.kind != .business,
              !isRunning(id) else { return false }
        let sending = project.cards.contains { ($0.source == id || $0.target == id) && $0.status == .sending }
        guard !sending else {
            errorMessage = "这张交接正在发送中，请等它完成再删除分支。"
            return false
        }
        let now = Date()
        guard update(project.id, { current in
            for index in current.cards.indices
            where (current.cards[index].source == id || current.cards[index].target == id)
                && [.pending, .uncertain, .failed].contains(current.cards[index].status) {
                current.cards[index].status = .cancelled
                current.cards[index].updated = now
            }
            current.roles.removeAll { $0.id == id }
            if current.lastRole == id { current.lastRole = current.business?.id }
        }) else { return false }
        // 分支删了，排队等着发给它的消息也不再发。
        queuedMessages[id] = nil
        if selectedRoleID == id { selectedRoleID = project.business?.id }
        return true
    }

    /// 项目上移 / 下移一位（Linear / Slack 工作区排序的思路）：项目顺序
    /// 决定项目菜单的列法和 ⌘⌥←/→ 循环切换的走法，天天用的项目挪到
    /// 前面去，不用每次在菜单里翻、循环切时绕一圈。挪不动时不写盘。
    @discardableResult
    func moveProject(_ id: UUID, offset: Int) -> Bool {
        let reordered = ProjectOrdering.moved(projects: data.projects, id: id, offset: offset)
        guard reordered.map(\.id) != data.projects.map(\.id) else { return false }
        var next = data
        next.projects = reordered
        return apply(next)
    }

    /// 当前项目能不能上移 / 下移一位：「文件」菜单的禁用状态
    /// 看它——已经在最前 / 最后、或没选项目时菜单项是灰的，
    /// 和项目菜单里上移 / 下移的禁用口径一致。
    func canMoveCurrentProject(offset: Int) -> Bool {
        guard let id = selectedProjectID,
              let index = data.projects.firstIndex(where: { $0.id == id }) else { return false }
        return data.projects.indices.contains(index + offset)
    }

    /// 当前项目上移 / 下移一位（Linear / Slack 工作区排序的
    /// 键盘入口）：项目顺序决定菜单列法和 ⌘⌥←/→ 循环走法，
    /// ⌘⌥⇧↑ / ⌘⌥⇧↓ 直接挪，不用开项目菜单点上移 / 下移；
    /// 挪不动时什么都不做、返回 false。
    @discardableResult
    func moveCurrentProject(offset: Int) -> Bool {
        guard canMoveCurrentProject(offset: offset), let id = selectedProjectID else { return false }
        return moveProject(id, offset: offset)
    }

    /// 删除一个项目（Linear 的删除项目思路）：项目里任何分支正在执行都不能删；
    /// 删后切到第一个剩余项目，没有项目了就回到空工作台。附件文件和本地
    /// 数据目录不动，只删项目记录。
    @discardableResult
    func deleteProject(_ id: UUID) -> Bool {
        guard let project = data.projects.first(where: { $0.id == id }),
              !project.roles.contains(where: { isRunning($0.id) }) else { return false }
        var next = data
        next.projects.removeAll { $0.id == id }
        if next.lastProject == id { next.lastProject = next.projects.first?.id }
        guard apply(next) else { return false }
        for role in project.roles {
            clearQueue(for: role.id)
        }
        if selectedProjectID == id {
            selectedProjectID = next.projects.first?.id
            selectedRoleID = next.projects.first?.business?.id
        }
        return true
    }

    /// 清空一个分支的当前对话消息（Slack / Telegram 的清空记录思路）：
    /// 正在执行不能清；归档的旧会话记录保留，换个会话绑定还能再读回来。
    /// 清空后未读数归零，侧边栏角标一起清掉。
    @discardableResult
    func clearMessages(for roleID: UUID, keepStarred: Bool = false) -> Bool {
        guard let project, var role = project.role(roleID), !isRunning(roleID) else { return false }
        // 保留收藏（Slack / Telegram 的清空确认思路）：星标的消息是对话里的
        // 要点，清空时留下来，不用先取消收藏再清、清完再重新找回来；
        // 留下来的都算已读，未读数按留下的条数算，不留时归零。
        role.messages = keepStarred ? role.messages.filter(\.starred) : []
        role.readCount = keepStarred ? role.messages.count : 0
        guard update(project.id, { $0.roles.replaceByID(role) }) else { return false }
        lastTurnError[roleID] = nil
        lastTurnDuration[roleID] = nil
        return true
    }

    /// 置顶 / 取消置顶一个对话分支：置顶的在侧边栏排在前面，常用分支不用往下翻。
    func togglePin(_ roleID: UUID) {
        guard let project, var role = project.role(roleID) else { return }
        role.pinned.toggle()
        _ = update(project.id) { $0.roles.replaceByID(role) }
    }

    /// 置顶 / 取消置顶当前分支（Slack 钉选频道的键盘入口）：
    /// 正在看的这支想钉到侧边栏前面时 ⌘⌥⇧T 直接切换，不用
    /// 回侧边栏右键找；没选分支或当前是已归档分支时什么都
    /// 不做，菜单项跟着禁用。
    @discardableResult
    func togglePinCurrentRole() -> Bool {
        guard let role, !role.archived else { return false }
        togglePin(role.id)
        return true
    }

    /// 拖拽调整分支顺序（Slack / Linear 的侧边栏拖拽）：把分支移到目标分支
    /// 前面，顺序写进磁盘，重启后还在。只改同组内的相对顺序，不改置顶状态：
    /// 排序永远是置顶组在前、非置顶组在后，组内按数组顺序排，所以写回时
    /// 按“置顶组新顺序 + 非置顶组新顺序 + 已归档原样”重组数组；已归档的
    /// 分支不在侧边栏拖拽列表里，位置不动。拖到自己身上或目标不存在时不动。
    func moveRole(_ id: UUID, before targetID: UUID) {
        guard let project, id != targetID else { return }
        let visible = RoleOrdering.sorted(project.roles.filter { !$0.archived })
        let reordered = RoleOrdering.moved(roles: visible, from: id, before: targetID)
        guard reordered.map(\.id) != visible.map(\.id) else { return }
        let pinned = reordered.filter(\.pinned)
        let unpinned = reordered.filter { !$0.pinned }
        let archived = project.roles.filter(\.archived)
        let byID = Dictionary(uniqueKeysWithValues: project.roles.map { ($0.id, $0) })
        let next = (pinned + unpinned + archived).compactMap { byID[$0.id] }
        _ = update(project.id) { $0.roles = next }
    }

    /// 一个分支能不能上移 / 下移一位：侧边栏右键和「对话」
    /// 菜单的禁用状态看它——已经在同组最前 / 最后、已归档
    /// 或不在当前项目时是灰的，和拖拽只改组内顺序同一口径。
    func canMoveRole(_ id: UUID, offset: Int) -> Bool {
        let visible = switchableRoles
        return RoleOrdering.moved(roles: visible, id: id, offset: offset).map(\.id) != visible.map(\.id)
    }

    /// 把一个分支上移 / 下移一位（Linear / Slack 侧边栏排序
    /// 的思路）：顺序决定侧边栏列法、⌘⌥↑/↓ 上下切换和
    /// ⌘⌥1–⌘⌥9 序号的走法，天天用的分支挪到前面去，不用
    /// 每次拖拽。只改同组内的相对顺序，不改置顶状态，写回
    /// 口径和拖拽 moveRole 一致；挪不动时不写盘、返回 false。
    @discardableResult
    func moveRole(_ id: UUID, offset: Int) -> Bool {
        guard let project else { return false }
        let visible = switchableRoles
        let reordered = RoleOrdering.moved(roles: visible, id: id, offset: offset)
        guard reordered.map(\.id) != visible.map(\.id) else { return false }
        let pinned = reordered.filter(\.pinned)
        let unpinned = reordered.filter { !$0.pinned }
        let archived = project.roles.filter(\.archived)
        let byID = Dictionary(uniqueKeysWithValues: project.roles.map { ($0.id, $0) })
        let next = (pinned + unpinned + archived).compactMap { byID[$0.id] }
        return update(project.id) { $0.roles = next }
    }

    /// 当前分支能不能上移 / 下移一位：「对话」菜单的禁用
    /// 状态看它，没选分支时是灰的。
    func canMoveCurrentRole(offset: Int) -> Bool {
        guard let role else { return false }
        return canMoveRole(role.id, offset: offset)
    }

    /// 当前分支上移 / 下移一位（Linear / Slack 侧边栏排序的
    /// 键盘入口）：⌘⇧↑ / ⌘⇧↓ 直接挪，不用拖拽、也不用回
    /// 侧边栏右键；已经在同组最前 / 最后时什么都不做、
    /// 返回 false。⌘⌥↑/↓ 是上下切分支，多按一个 ⇧ 是
    /// 把当前分支本身挪一位；⌘⌥⇧↑/↓ 是挪当前项目。
    @discardableResult
    func moveCurrentRole(offset: Int) -> Bool {
        guard let role else { return false }
        return moveRole(role.id, offset: offset)
    }

    /// 收藏 / 取消收藏一条消息：好回复留着以后找，配合对话头的“只看收藏”筛出来。
    func toggleStarred(messageID: UUID, for roleID: UUID) {
        guard let project else { return }
        toggleStarred(messageID: messageID, for: roleID, in: project.id)
    }

    /// 按消息所在的项目收藏 / 取消收藏：收藏一览汇了全部项目的星标，
    /// 在一览里取消别的项目的收藏不用先切过去；以前只查当前项目，
    /// 点了没反应也不报错，和跨项目交接卡是同一类问题。
    func toggleStarred(messageID: UUID, for roleID: UUID, in projectID: UUID) {
        guard let owner = data.projects.first(where: { $0.id == projectID }),
              var role = owner.role(roleID),
              let index = role.messages.firstIndex(where: { $0.id == messageID }) else { return }
        role.messages[index].starred.toggle()
        _ = update(owner.id) { $0.roles.replaceByID(role) }
    }

    /// 保存一条常用口令模板：标题和正文都要有，空的存不进去；同名标题允许，
    /// 模板是按内容找的，不是按标题唯一。
    func saveTemplate(_ template: PromptTemplate) {
        guard PromptTemplates.isValid(title: template.title, body: template.body) else {
            errorMessage = "请填写模板标题和口令内容。"
            return
        }
        var next = template
        next.title = next.title.trimmed
        next.body = next.body.trimmed
        var data = data
        data.promptTemplates.replaceByID(next)
        _ = apply(data)
    }

    /// 管理模板页一次提交整份模板：只留标题和正文都有的，删掉的模板一起清掉。
    func replaceTemplates(_ templates: [PromptTemplate]) {
        var data = data
        data.promptTemplates = templates.filter { PromptTemplates.isValid(title: $0.title, body: $0.body) }
            .map { template in
                var next = template
                next.title = next.title.trimmed
                next.body = next.body.trimmed
                return next
            }
        _ = apply(data)
    }

    /// 删一条常用口令模板：不存在的 ID 直接忽略，不报错。
    func deleteTemplate(_ id: UUID) {
        var data = data
        data.promptTemplates.removeAll { $0.id == id }
        _ = apply(data)
    }

    func saveCard(_ card: RelayCard) {
        guard let project else { return }
        var next = card
        next.title = next.title.trimmed
        next.brief = next.brief.trimmed
        next.acceptance = next.acceptance.trimmed
        next.note = next.note.trimmed
        guard !next.title.isEmpty, !next.brief.isEmpty else {
            errorMessage = "请填写任务标题和口令。"
            return
        }
        if let saved = project.cards.first(where: { $0.id == card.id }) {
            guard saved.status == .pending else { return }
            next.status = saved.status
            next.kind = saved.kind
            next.original = saved.original
            next.created = saved.created
            next.updated = saved.updated
            next.attachments = saved.attachments
            if saved.kind != .task {
                next.source = saved.source
                next.target = saved.target
            }
        } else {
            next.status = .pending
            next.original = nil
            guard next.kind != .result else { return }
        }
        do {
            _ = try recipient(of: next, in: project)
            _ = update(project.id) { $0.cards.replaceByID(next) }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func cancelCard(_ id: UUID) {
        guard let project else { return }
        cancelCard(id, in: project.id)
    }

    /// 跨项目撤销（Linear 收件箱在总览里直接处理的思路）：待处理总览和
    /// 全局搜索汇了全部项目的卡，右键撤销以前只查当前项目，别的项目的
    /// 卡点了没反应、也不报错；现在按卡所在的项目撤销，不用先切过去。
    func cancelCard(_ id: UUID, in projectID: UUID) {
        guard let project = data.projects.first(where: { $0.id == projectID }),
              var card = project.cards.first(where: { $0.id == id }),
              card.status == .pending || card.status == .failed || card.status == .uncertain else { return }
        card.status = .cancelled
        card.updated = Date()
        _ = update(project.id) { $0.cards.replaceByID(card) }
    }

    /// 把已撤销的卡恢复为待确认（Linear / Slack 的撤销后恢复思路）：点错
    /// “撤销”时卡就这么没了，口令、验收、备注都还在记录里，恢复回来接着审；
    /// 只恢复没送出去过的卡（撤销只发生在待确认/失败/待核对时），来源或
    /// 接收分支已经被删掉时不恢复，免得恢复出一张发不出去的卡。
    func restoreCard(_ id: UUID) {
        guard let project else { return }
        restoreCard(id, in: project.id)
    }

    /// 跨项目恢复：全局搜索搜到别的项目里已撤销的卡，右键恢复不用先切
    /// 过去；校验和当前项目版同一条线。
    func restoreCard(_ id: UUID, in projectID: UUID) {
        guard let project = data.projects.first(where: { $0.id == projectID }),
              var card = project.cards.first(where: { $0.id == id }),
              card.status == .cancelled,
              project.role(card.source) != nil, project.role(card.target) != nil else { return }
        card.status = .pending
        card.updated = Date()
        _ = update(project.id) { $0.cards.replaceByID(card) }
    }

    /// 复制一张任务卡为新卡（Linear 复制议题的思路）：同类任务反复派
    /// （每阶段一张复查卡、同一口令再发一次）时，不用让 AI 重新生成、
    /// 也不用手敲一遍口令验收；副本是新的待确认卡，来源、接收、标题、
    /// 口令、验收、备注和附件照搬，验收勾选清零、状态回待确认，仍要
    /// 用户审核后才发送。只复制任务卡：回传卡和子需求卡绑着原任务的
    /// 关联，复制出来会串账。来源或接收分支已被删掉时不复制，免得
    /// 复制出一张发不出去的卡。返回新卡 id，复制不了时为 nil。
    @discardableResult
    func duplicateCard(_ id: UUID, in projectID: UUID) -> UUID? {
        guard let project = data.projects.first(where: { $0.id == projectID }),
              let card = project.cards.first(where: { $0.id == id }),
              card.kind == .task,
              project.role(card.source) != nil, project.role(card.target) != nil else { return nil }
        let copy = RelayCard(source: card.source, target: card.target,
                             title: card.title, brief: card.brief,
                             acceptance: card.acceptance, kind: .task,
                             attachments: card.attachments, note: card.note)
        guard update(project.id, { $0.cards.append(copy) }) else { return nil }
        return copy.id
    }

    /// 清理已完成的交接卡（Linear 清理已完成议题的思路）：已回传和
    /// 已撤销的卡只剩记录价值，攒多了记录列表越来越长；一次清掉，
    /// 待确认、发送中、等待回传、失败和待核对的都不动——那些还要
    /// 人处理。返回清掉的张数，没有可清的返回 0、不写盘。
    @discardableResult
    func clearFinishedCards(in projectID: UUID) -> Int {
        guard let project = data.projects.first(where: { $0.id == projectID }) else { return 0 }
        let finished = project.cards.filter { [.returned, .cancelled].contains($0.status) }
        guard !finished.isEmpty else { return 0 }
        let ids = Set(finished.map(\.id))
        guard update(project.id, { $0.cards.removeAll { ids.contains($0.id) } }) else { return 0 }
        return finished.count
    }

    /// 勾选 / 取消勾选卡片验收清单里的一项：验收条件按行拆成清单，
    /// 勾选状态随卡片进磁盘；不存在的卡片或下标直接忽略。
    func toggleAcceptanceItem(cardID: UUID, index: Int) {
        guard let project, var card = project.cards.first(where: { $0.id == cardID }),
              index >= 0,
              index < AcceptanceChecklist.items(from: card.acceptance, checked: []).count else { return }
        var checked = Set(card.checkedAcceptance)
        checked = AcceptanceChecklist.toggled(checked, index: index)
        card.checkedAcceptance = checked.sorted()
        _ = update(project.id) { $0.cards.replaceByID(card) }
    }

    /// 验收清单全选 / 全不选（Linear / GitHub 的清单全选思路）：验收项一多，
    /// 交付明显通过时一项一项点太费事；已经全勾上时点一下全取消。
    /// 没有清单项时什么都不做；和单项切换同一条路，进磁盘。
    func setAllAcceptanceItems(cardID: UUID, checked: Bool) {
        guard let project, var card = project.cards.first(where: { $0.id == cardID }) else { return }
        let count = AcceptanceChecklist.items(from: card.acceptance, checked: []).count
        guard count > 0 else { return }
        card.checkedAcceptance = checked ? Array(0..<count) : []
        _ = update(project.id) { $0.cards.replaceByID(card) }
    }

    func resolveUncertainCard(_ id: UUID, delivered: Bool) {
        guard let project, var card = project.cards.first(where: { $0.id == id }),
              card.status == .uncertain || card.status == .failed else { return }
        card.status = delivered ? .sent : .pending
        card.updated = Date()
        card.detail = nil
        _ = update(project.id) { project in
            project.cards.replaceByID(card)
            if delivered { markOriginal(card, in: &project) }
        }
    }

    func confirmCard(_ id: UUID) {
        guard let project else { return }
        confirmCard(id, in: project.id)
    }

    /// 跨项目确认（Linear 收件箱在总览里直接处理的思路）：待处理总览和
    /// 全局搜索汇了全部项目的待确认卡，右键确认以前只查当前项目，别的
    /// 项目的卡点了没反应、也不报错；现在按卡所在的项目确认，接收分支
    /// 在那个项目里跑，不用先切过去。确认仍由用户亲手点，审核后才
    /// 发送不变；接收分支正在执行或模型不可用时照样报错。
    func confirmCard(_ id: UUID, in projectID: UUID) {
        guard let project = data.projects.first(where: { $0.id == projectID }),
              let card = project.cards.first(where: { $0.id == id }), card.status == .pending else { return }
        do {
            let target = try recipient(of: card, in: project)
            guard !isRunning(target.id) else { throw RelayError("接收角色正在处理另一条消息。") }
            let resolved = try resolvedRole(target)
            let message = RelayProtocol.delivery(card, project: project, nickname: target.name)
            let files = try inputFiles(for: card.attachments ?? [])
            startTurn(project: project, role: resolved, message: message, files: files, cardID: id)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func addAttachment(to roleID: UUID, load: () throws -> AttachmentDraft) throws {
        var drafts = attachmentDrafts[roleID] ?? []
        guard drafts.count < AttachmentDraft.maximumCount else { throw RelayError("每条消息最多添加 8 个附件。") }
        let draft = try load()
        guard drafts.reduce(draft.data.count, { $0 + $1.data.count }) <= AttachmentDraft.maximumTotalSize else {
            throw RelayError("每条消息的附件合计最多 40 MB。")
        }
        drafts.append(draft)
        attachmentDrafts[roleID] = drafts
    }

    func removeAttachment(_ id: UUID, from roleID: UUID) {
        attachmentDrafts[roleID]?.removeAll { $0.id == id }
    }

    /// 一次清掉某个分支的全部草稿附件：贴了多张图又都不想要时，
    /// 不用一张张点 ×；只清草稿，已发出去的附件不受影响。
    func clearAttachments(for roleID: UUID) {
        attachmentDrafts.removeValue(forKey: roleID)
    }

    func attachmentURL(_ attachment: RelayAttachment) -> URL? {
        guard let root = dataURL?.deletingLastPathComponent(), !attachment.name.isEmpty,
              attachment.name != ".", attachment.name != "..", !attachment.name.contains("/") else { return nil }
        return RelayInputFile.url(for: attachment, in: root.appending(path: "Attachments", directoryHint: .isDirectory))
    }

    /// 把一批附件的原文件拷到选好的文件夹：只拷磁盘上找得到的，
    /// 找不到的跳过；同名文件加序号不覆盖。返回 (拷好的数, 跳过的数)。
    func exportAttachments(_ entries: [BranchAttachmentEntry], to folder: URL) -> (copied: Int, skipped: Int) {
        let plan = AttachmentExport.plan(entries: entries) { attachmentURL($0) }
        var copied = 0
        var skipped = plan.skipped
        for item in plan.items {
            do {
                try FileManager.default.copyItem(at: item.source, to: folder.appending(path: item.name))
                copied += 1
            } catch {
                skipped += 1
            }
        }
        return (copied, skipped)
    }

    private func inputFiles(for attachments: [RelayAttachment]) throws -> [RelayInputFile] {
        try attachments.map { attachment in
            guard let url = attachmentURL(attachment), FileManager.default.isReadableFile(atPath: url.path) else {
                throw RelayError("找不到附件「\(attachment.name)」。")
            }
            return RelayInputFile(attachment: attachment, url: url)
        }
    }

    private func saveAttachments(_ drafts: [AttachmentDraft]) throws -> [RelayInputFile] {
        var created: [URL] = []
        do {
            for draft in drafts {
                guard let url = attachmentURL(draft.attachment) else { throw RelayError("附件目录无法使用。") }
                if FileManager.default.fileExists(atPath: url.path) { continue }
                let folder = url.deletingLastPathComponent()
                try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true,
                                                        attributes: [.posixPermissions: 0o700])
                created.append(folder)
                try draft.data.write(to: url, options: .atomic)
            }
            return try inputFiles(for: drafts.map(\.attachment))
        } catch {
            for folder in created { try? FileManager.default.removeItem(at: folder) }
            throw error
        }
    }

    @discardableResult
    func send(_ message: String, from roleID: UUID? = nil, quoteID: UUID? = nil,
              onDelivery: ((Bool) -> Void)? = nil) -> Bool {
        guard let project, let role, roleID == nil || roleID == role.id,
              !role.archived else { return false }
        let message = message.trimmed
        let drafts = attachmentDrafts[role.id] ?? []
        guard !message.isEmpty || !drafts.isEmpty else { return false }
        let attachments = drafts.isEmpty ? nil : drafts.map(\.attachment)
        let recipients = ConversationMentions.eligible(in: project, excluding: role.id)
        let handoff = ConversationMentions.handoff(in: message, recipients: recipients)
        // 同一个会话 @ 两次只算一次，避免交接列表和生成的卡里出现重复目标。
        var seenTargets: Set<UUID> = []
        let targets = handoff.targetIDs.filter { seenTargets.insert($0).inserted }
            .compactMap { project.role($0) }

        do {
            if isQueueing(for: role.id) {
                // 排队发送：正在执行的轮次结束时自动发，不用等在原地。
                // 附件在入队时就存到磁盘，草稿随之清掉，用户能接着加新附件。
                let currentQueue = queuedMessages[role.id] ?? []
                guard currentQueue.count < SendQueue.maximumQueued else {
                    errorMessage = "排队已满（最多 \(SendQueue.maximumQueued) 条）。撤回或发出一条后即可继续排队。"
                    return false
                }
                let files = try saveAttachments(drafts)
                let entry = QueuedMessage(text: message, files: files, handoffTargets: targets,
                                          handoffAttachments: handoff.targetIDs.isEmpty ? nil : attachments,
                                          quoteID: quoteID,
                                          onDelivery: onDelivery)
                let sent = Set(drafts.map(\.id))
                attachmentDrafts[role.id]?.removeAll { sent.contains($0.id) }
                queuedMessages[role.id] = currentQueue + [entry]
                return true
            }

            let resolved = try resolvedRole(role)
            let files = try saveAttachments(drafts)
            // @提及由当前 AI 理解后生成待确认卡。
            return startTurn(project: project, role: resolved, message: message, files: files, cardID: nil,
                      onDelivery: { success in
                          if success {
                              let sent = Set(drafts.map(\.id))
                              self.attachmentDrafts[role.id]?.removeAll { sent.contains($0.id) }
                          }
                          onDelivery?(success)
                      },
                      handoffTargets: targets, handoffAttachments: targets.isEmpty ? nil : attachments,
                      quoteID: quoteID)
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    /// 该分支排了几条等着发的消息：侧边栏状态行和输入框上方的排队条都用它。
    func queuedCount(for roleID: UUID) -> Int { queuedMessages[roleID]?.count ?? 0 }

    /// 撤回一条排队的消息：还没轮到它，本轮结束也不会再发。
    func removeQueuedMessage(at index: Int, for roleID: UUID) {
        guard var queue = queuedMessages[roleID], queue.indices.contains(index) else { return }
        queue.remove(at: index)
        queuedMessages[roleID] = queue.isEmpty ? nil : queue
    }

    /// 把一条排队的纯文本消息取出来填回输入框改：取走后它不再排队，
    /// 改完由用户重新发送；带附件、@ 交接目标或引用 id 的取不出来
    /// （返回 nil 且不动队列），免得填回去把那些东西丢掉。
    func takeQueuedMessageForEditing(at index: Int, for roleID: UUID) -> String? {
        guard var queue = queuedMessages[roleID], queue.indices.contains(index),
              let text = SendQueue.editableText(of: queue[index]) else { return nil }
        queue.remove(at: index)
        queuedMessages[roleID] = queue.isEmpty ? nil : queue
        return text
    }

    /// 把一条排队的消息往前或往后挪一位：最要紧的那句排在最后时
    /// 挪到前面先发，不用撤回重发；挪出范围时什么都不做。
    func moveQueuedMessage(at index: Int, by offset: Int, for roleID: UUID) {
        guard let queue = queuedMessages[roleID] else { return }
        queuedMessages[roleID] = SendQueue.moved(queue, from: index, by: offset)
    }

    /// 清空一个分支排队的消息：本轮结束也不会再发。
    func clearQueue(for roleID: UUID) {
        queuedMessages[roleID] = nil
    }

    /// 当前分支排了几条等着发的消息：「对话」菜单里写
    /// 出来，清之前知道会清掉几条；没选分支时是 0。
    var currentQueuedCount: Int {
        role.map { queuedCount(for: $0.id) } ?? 0
    }

    /// 当前分支全部排队消息的文本（Slack 复制待发队列的
    /// 键盘入口）：一行一条、按发送顺序，和排队条右键
    /// “复制全部排队消息”同一份文本；没选分支、没排队
    /// 或排的全是纯附件（没有文本可抄）时是 nil，菜单项
    /// 跟着禁用。想留一份到别处、或清队列前先备份时用。
    var currentQueuedText: String? {
        guard let role, let queued = queuedMessages[role.id], !queued.isEmpty else { return nil }
        let text = SendQueue.text(of: queued)
        return text.isEmpty ? nil : text
    }

    /// 当前分支有没有可清空的排队消息：一条都没有时
    /// 菜单项禁用。
    var canClearQueue: Bool { currentQueuedCount > 0 }

    /// 清空当前分支排队的消息（Slack / Telegram 撤回
    /// 排队消息的键盘入口）：排了几句发现方向不对时
    /// ⌘⌥⇧K 一次全撤回，本轮结束也不会再发，不用摸到
    /// 输入框上方的排队条逐条撤；只有一条时排队条不给
    /// “清空”按钮，这里照样能清。没有排队时什么都不
    /// 做、返回 false。
    @discardableResult
    func clearCurrentQueue() -> Bool {
        guard canClearQueue, let role else { return false }
        clearQueue(for: role.id)
        return true
    }

    func isQueueing(for roleID: UUID) -> Bool {
        isRunning(roleID) || queuedCount(for: roleID) > 0
    }

    func resumeQueue(for roleID: UUID) {
        guard !isRunning(roleID), let project, project.role(roleID) != nil else { return }
        drainQueue(for: roleID, in: project.id)
    }

    private func drainQueue(for roleID: UUID, in projectID: UUID) {
        guard let (next, rest) = queuedMessages[roleID].flatMap({ SendQueue.dequeue(from: $0) }),
              let project = data.projects.first(where: { $0.id == projectID }),
              let role = project.role(roleID), !role.archived else {
            queuedMessages[roleID] = nil
            return
        }
        do {
            let resolved = try resolvedRole(role)
            if startTurn(project: project, role: resolved, message: next.text, files: next.files, cardID: nil,
                         onDelivery: next.onDelivery,
                         handoffTargets: next.handoffTargets, handoffAttachments: next.handoffAttachments,
                         quoteID: next.quoteID) {
                queuedMessages[roleID] = rest.isEmpty ? nil : rest
            }
        } catch {
            lastTurnError[roleID] = error.localizedDescription
        }
    }

    /// 本项目还没看的消息总数：「对话」菜单里写出来，清之前
    /// 知道会清掉几条；没有项目时是 0，菜单项跟着禁用。
    var currentProjectUnreadCount: Int { project?.unreadCount ?? 0 }

    /// 全部标为已读（Slack / Telegram 的思路）：回来一看好几个分支都有未读角标，
    /// 一个一个点开太烦，侧边栏一键全清掉；正在看的分支本来就是已读，不受影响。
    /// 本项目没有未读时什么都不做、返回 false，菜单项禁用口径一致。
    @discardableResult
    func markAllRead() -> Bool {
        guard let project, project.unreadCount > 0 else { return false }
        return update(project.id) { current in
            for index in current.roles.indices {
                current.roles[index].readCount = current.roles[index].messages.count
            }
        }
    }

    /// 全部项目还没看的消息总数：「对话」菜单里写出来，
    /// 清之前知道会清掉几条；没有未读时是 0，菜单项
    /// 跟着禁用。
    var totalUnreadCount: Int {
        data.projects.reduce(0) { $0 + $1.unreadCount }
    }

    /// 全部项目全部标为已读（Slack / Telegram 跨工作区清
    /// 未读的键盘入口）：几个项目都有未读角标、又都看过
    /// 了时 ⌘⇧Y 一次清掉全部项目的，不用逐个项目切过去
    /// 按 ⌘⌥⇧R；一个未读都没有时什么都不做、返回
    /// false，菜单项禁用口径一致。⌘⌥⇧R 只清本项目，
    /// ⌘⇧Y 清全部项目。
    @discardableResult
    func markAllProjectsRead() -> Bool {
        guard totalUnreadCount > 0 else { return false }
        var next = data
        for projectIndex in next.projects.indices {
            for roleIndex in next.projects[projectIndex].roles.indices {
                next.projects[projectIndex].roles[roleIndex].readCount =
                    next.projects[projectIndex].roles[roleIndex].messages.count
            }
        }
        return apply(next)
    }

    /// 单个分支标为已读（Slack 右键标为已读的思路）：只想清掉某一个分支的
    /// 未读角标、别的分支还留着提醒时，侧边栏右键直接清，不用点进去再退出来。
    func markRead(_ roleID: UUID) {
        guard let project else { return }
        _ = update(project.id) { current in
            guard let index = current.roles.firstIndex(where: { $0.id == roleID }) else { return }
            current.roles[index].readCount = current.roles[index].messages.count
        }
    }

    /// 单个分支标为未读（Slack 右键标为未读的思路）：看完一条回复想留着
    /// 提醒自己回头处理时，把最后一条重新标成未读，侧边栏角标回来；
    /// 没有消息或本来就有未读时什么都不做，不把未读数越标越多。
    func markUnread(_ roleID: UUID) {
        guard let project else { return }
        _ = update(project.id) { current in
            guard let index = current.roles.firstIndex(where: { $0.id == roleID }),
                  !current.roles[index].messages.isEmpty,
                  current.roles[index].unreadCount == 0 else { return }
            current.roles[index].readCount = current.roles[index].messages.count - 1
        }
    }

    /// 当前分支能不能标为未读：没选分支、一条消息都没有、
    /// 或本来就有未读时菜单项禁用，和侧边栏右键同一口径
    /// （右键只在没未读且有消息时给“标为未读”）。
    var canMarkCurrentUnread: Bool {
        guard let role else { return false }
        return !role.messages.isEmpty && role.unreadCount == 0
    }

    /// 标当前分支未读（Slack 标为未读的键盘入口）：看完
    /// 回复想留着提醒自己回头处理时 ⌘⌥U 把最后一条重新
    /// 标成未读、侧边栏角标回来，不用回侧边栏右键找；
    /// ⌘⇧U 是跳到下一个未读分支，多按一个 ⌥ 是把当前
    /// 这支标回去。不能标时什么都不做、返回 false。
    @discardableResult
    func markCurrentUnread() -> Bool {
        guard canMarkCurrentUnread, let role else { return false }
        markUnread(role.id)
        return self.role?.unreadCount == 1
    }

    /// 当前分支能不能标为已读：没选分支或没有未读时菜单
    /// 项禁用，和侧边栏右键同一口径（右键只在有未读时给
    /// “标为已读”）。菜单里写清几条未读。
    var canMarkCurrentRead: Bool {
        (role?.unreadCount ?? 0) > 0
    }

    /// 标当前分支已读（Slack 标为已读的键盘入口）：看完
    /// 了想把角标清掉、又不想切走再切回来时 ⌘⌥⇧I 直接
    /// 清，只清这一支、不动本项目其他分支的未读；⌘⌥U
    /// 是标为未读，⌘⌥⇧R 是本项目全部标为已读。没有
    /// 未读时什么都不做、返回 false。
    @discardableResult
    func markCurrentRead() -> Bool {
        guard canMarkCurrentRead, let role else { return false }
        markRead(role.id)
        return self.role?.unreadCount == 0
    }

    /// 导出整份数据备份：和磁盘保存用同一份编码，导出的文件能直接恢复。
    func exportBackup() throws -> Data {
        try DataBackup.export(data)
    }

    /// 从备份文件恢复：解码失败就抛错、不动现有数据；恢复前先把正在发送中
    /// 的卡按启动恢复的规矩置为待核对，免得恢复后还以为它在发送。
    /// 恢复会写盘（apply 自带 .bak），旧数据还在备份里，恢复错了能再导回来。
    func importBackup(_ raw: Data) throws {
        guard runningRoles.isEmpty, queuedMessages.isEmpty else {
            throw RelayError("有正在执行或排队的消息。请先结束这些轮次，再恢复备份。")
        }
        var next = try DataBackup.restore(from: raw)
        for project in next.projects.indices {
            for card in next.projects[project].cards.indices
            where next.projects[project].cards[card].status == .sending {
                next.projects[project].cards[card].status = .uncertain
                next.projects[project].cards[card].detail = "应用在收到回执前退出。先核对目标会话，再确认实际发送状态。"
            }
        }
        // 备份里记的上次项目还在就回到它，不在就看第一个项目。
        let first = next.projects.first { $0.id == next.lastProject } ?? next.projects.first
        next.lastProject = first?.id
        guard apply(next) else { throw RelayError("恢复备份失败，数据没有改动。") }
        lastTurnError.removeAll()
        lastTurnDuration.removeAll()
        unreadDividerID = nil
        unreadDividerCount = 0
        jumpToMessageID = nil
        selectedProjectID = first?.id
        selectedRoleID = first?.lastRole.flatMap { first?.role($0) }?.id ?? first?.business?.id
    }

    func canRetry(for roleID: UUID) -> Bool {
        guard let project, let role = project.role(roleID) else { return false }
        return retryableMessage(in: role, project: project) != nil
    }

    private func retryableMessage(in role: RelayRole, project: RelayProject) -> RelayMessage? {
        guard !role.archived, !isRunning(role.id),
              let message = role.messages.last(where: \.isUser), message.handoffCardIDs == nil else { return nil }
        if let allowed = message.allowsRegeneration { return allowed ? message : nil }
        // 旧记录没有轮次类型。带提及的口令可能曾用于已改名的分支，只恢复明确的普通消息。
        let text = message.text.trimmed
        guard !text.isEmpty, !text.contains("@"), !text.hasPrefix("[DevRelay 角色]"),
              !RelayProtocol.isDelivery(text) else { return nil }
        let kind: CardKind? = switch role.kind {
        case .business: .task
        case .requirement: .requirements
        default: nil
        }
        // 旧版在写入回复时一起建卡，用本地轮次的时间范围识别这类记录。
        if let kind, let reply = role.messages.last(where: { !$0.isUser && $0.handoffCardIDs == nil }),
           project.cards.contains(where: {
               $0.source == role.id && $0.kind == kind && $0.original == nil
                   && $0.created >= message.created && $0.created <= reply.created
           }) {
            return nil
        }
        return message
    }

    /// 使用原口令与附件追加一条回复，保留原来的消息。
    @discardableResult
    func retryLastTurn(for roleID: UUID) -> Bool {
        guard let project, let role = project.role(roleID),
              let request = retryableMessage(in: role, project: project) else { return false }
        do {
            let resolved = try resolvedRole(role)
            let files = try inputFiles(for: request.attachments ?? [])
            return startTurn(project: project, role: resolved, message: request.text, files: files, cardID: nil,
                             appendUserMessage: false)
        } catch {
            lastTurnError[roleID] = error.localizedDescription
            return false
        }
    }

    /// 当前分支能不能重新生成：「对话」菜单的禁用状态也看它，
    /// 没发过普通口令、正在执行或没选分支时菜单项是灰的。
    var canRetryCurrentTurn: Bool {
        selectedRoleID.map { canRetry(for: $0) } ?? false
    }

    /// 重新生成当前分支的最后一条回复（ChatGPT 重新生成的键盘
    /// 入口）：回复不满意时 ⌘⇧R 直接再跑一次，不用摸鼠标找回复
    /// 旁那个小按钮；口径和按钮一致，不重复写用户消息。
    @discardableResult
    func retryCurrentTurn() -> Bool {
        guard let selectedRoleID else { return false }
        return retryLastTurn(for: selectedRoleID)
    }

    /// 当前分支最后一条 AI 回复的原文（ChatGPT 复制回复的键盘
    /// 入口）：方案答完想整段贴进文档或汇报时，⌘⇧C 直接进
    /// 剪贴板，不用滚到那条回复上找悬停的复制按钮；交接消息
    /// 不算回复，空回复跳过，中止留下的半截也算最后一条。
    /// 还没有回复时为 nil，「对话」菜单项跟着禁用。
    var lastAssistantReplyText: String? {
        lastAssistantReply?.text
    }

    /// 最后一条 AI 回复的纯文本（ChatGPT 复制为纯文本的键盘
    /// 入口）：回复要贴到不支持 Markdown 的地方（工单、聊天
    /// 窗口）时 ⌘⌥Y 直接去掉标记进剪贴板，不用滚到那条
    /// 回复上右键选复制纯文本；交接块不带进去，和右键复制
    /// 纯文本同一口径。还没有回复时为 nil，「对话」菜单项
    /// 跟着禁用。⌘⇧C 是复制 Markdown 原文，多按一个 ⌥
    /// 是纯文本。
    var lastAssistantReplyPlainText: String? {
        guard let project, let role, let reply = lastAssistantReply else { return nil }
        return MessageCopy.plainText(from: ConversationExport.displayText(
            for: reply, from: role, in: project))
    }

    /// 当前分支最后一条 AI 回复：复制、收藏、引用最后一条都
    /// 从这里取，口径一致（交接消息不算、空回复跳过）。
    var lastAssistantReply: RelayMessage? {
        role?.messages.last {
            !$0.isUser && $0.handoffCardIDs == nil && !$0.text.trimmed.isEmpty
        }
    }

    /// 收藏 / 取消收藏最后一条 AI 回复（Slack 星标消息的键盘
    /// 入口）：方案答完想星标留着时 ⌘⌥⇧S 直接切换，不用滚到
    /// 那条回复上找星标按钮；还没有回复时什么都不做。
    @discardableResult
    func toggleStarLastReply() -> Bool {
        guard let roleID = selectedRoleID, let reply = lastAssistantReply else { return false }
        toggleStarred(messageID: reply.id, for: roleID)
        return true
    }

    /// 当前分支最后一条自己发的口令原文（Telegram 复制自己消息
    /// 的键盘入口）：刚下的口令想原样贴到别的分支或文档里时，
    /// ⌘⌥⇧C 直接进剪贴板，不用滚上去找那条消息右键复制；
    /// 交接消息不算口令，空口令跳过。还没发过时为 nil，
    /// 「对话」菜单项跟着禁用。
    /// 当前分支最后一条自己发的口令：复制、收藏、引用、编辑、
    /// 存为常用口令都从这里取，口径一致（交接消息不算、空
    /// 口令跳过）。
    var lastOwnPrompt: RelayMessage? {
        role?.messages.last {
            $0.isUser && $0.handoffCardIDs == nil && !$0.text.trimmed.isEmpty
        }
    }

    var lastOwnPromptText: String? {
        lastOwnPrompt?.text
    }

    /// 收藏 / 取消收藏最后一条自己发的口令（Slack 星标消息的
    /// 键盘入口）：刚下的口令想星标留着复盘时 ⌘⌥F 直接切换，
    /// 不用滚上去找那条消息的星标按钮；还没发过口令时什么
    /// 都不做。⌘F 是对话内搜索，多按一个 ⌥ 是收藏口令。
    @discardableResult
    func toggleStarLastPrompt() -> Bool {
        guard let roleID = selectedRoleID, let prompt = lastOwnPrompt else { return false }
        toggleStarred(messageID: prompt.id, for: roleID)
        return true
    }

    /// 请求引用最后一条自己发的口令（Slack / ChatGPT 引用
    /// 消息的键盘入口）：接着自己刚下的口令补一句时 ⌘⌥Q
    /// 把引用块插进输入框，不用滚上去点那条消息的引用
    /// 按钮；还没发过口令时什么都不做、返回 false。
    /// ⌘⌥⇧Q 是引用最后一条 AI 回复，少按一个 ⇧ 是口令。
    @discardableResult
    func requestQuoteLastPrompt() -> Bool {
        guard lastOwnPrompt != nil else { return false }
        lastMessageRequest = LastMessageRequest(
            counter: lastMessageRequest.counter + 1, action: .quoteLastPrompt)
        return true
    }

    /// 请求保存最后一条 AI 回复为文件（ChatGPT / Notion 把
    /// 回复带走的键盘入口）：整段方案想留一份到项目文档里
    /// 时 ⌘⌥X 直接弹保存面板，不用滚到那条回复上右键；
    /// 还没有回复时什么都不做、返回 false。⌘⇧X 是导出
    /// 当前对话，多按一个 ⌥ 是只存最后一条回复。
    @discardableResult
    func requestSaveLastReply() -> Bool {
        guard lastAssistantReply != nil else { return false }
        lastMessageRequest = LastMessageRequest(
            counter: lastMessageRequest.counter + 1, action: .saveLastReply)
        return true
    }

    /// 最后一条自己发的口令能不能填回输入框编辑：带附件的
    /// 口令改了文字附件就丢了，和右键“编辑后重新发送”同一
    /// 口径，只对纯文本口令开；没发过口令时不能编辑。
    var canEditLastPrompt: Bool {
        lastOwnPrompt.map { ($0.attachments ?? []).isEmpty } ?? false
    }

    /// 请求编辑最后一条自己发的口令（Slack / ChatGPT 改
    /// 口令的键盘入口）：口令里有个错别字或想换个说法时
    /// ⌘⌥L 把原文填回输入框改几个字就能发，不用滚上去
    /// 右键；带附件或没发过口令时什么都不做、返回 false。
    /// 填回会覆盖输入框现有草稿，和右键编辑同一口径。
    @discardableResult
    func requestEditLastPrompt() -> Bool {
        guard canEditLastPrompt else { return false }
        lastMessageRequest = LastMessageRequest(
            counter: lastMessageRequest.counter + 1, action: .editLastPrompt)
        return true
    }

    /// 最后一条自己发的口令能不能存为常用口令：开头的引用
    /// 块先剥掉，只剩引用块时不给存；已经存过的同一句也
    /// 不给存，和右键“存为常用口令”同一口径。
    var canSaveLastPromptAsTemplate: Bool {
        guard let project, let role, let prompt = lastOwnPrompt else { return false }
        let body = PromptTemplates.bodyForSaving(
            from: ConversationExport.displayText(for: prompt, from: role, in: project))
        return !body.isEmpty
            && !PromptTemplates.alreadySaved(body: body, in: data.promptTemplates)
    }

    /// 把最后一条自己发的口令存为常用口令（Raycast Snippets
    /// 从现成文本存的键盘入口）：这句口令以后还要反复发时
    /// ⌘⌥K 直接存成模板，标题先用正文首行，不用滚上去
    /// 右键；存不了时什么都不做、返回 false。没有已保存
    /// 反馈，和右键存为常用口令同一口径。
    @discardableResult
    func saveLastPromptAsTemplate() -> Bool {
        guard let project, let role, let prompt = lastOwnPrompt,
              canSaveLastPromptAsTemplate else { return false }
        let body = PromptTemplates.bodyForSaving(
            from: ConversationExport.displayText(for: prompt, from: role, in: project))
        saveTemplate(PromptTemplate(
            title: PromptTemplates.suggestedTitle(from: body), body: body))
        return true
    }

    /// 当前草稿能不能存为常用口令：开头的引用块先剥掉，
    /// 只剩引用块时不给存；已经存过的同一句也不给存，和
    /// 最后一条口令存模板同一口径。没草稿时不能存。
    var canSaveCurrentDraftAsTemplate: Bool {
        guard let draft = currentDraftText else { return false }
        let body = PromptTemplates.bodyForSaving(from: draft)
        return !body.isEmpty
            && !PromptTemplates.alreadySaved(body: body, in: data.promptTemplates)
    }

    /// 把当前草稿存为常用口令（Raycast Snippets 从现成
    /// 文本存的键盘入口）：口令还没发、写到一半发现这句
    /// 以后还要反复发时 ⌘⇧G 直接存成模板，标题先用正文
    /// 首行，不用先发出去再右键存；存不了时什么都不做、
    /// 返回 false。⌘⌥⇧G 是复制草稿，少按一个 ⌥ 是存
    /// 模板。没有已保存反馈，存完菜单项变禁用即是反馈。
    @discardableResult
    func saveCurrentDraftAsTemplate() -> Bool {
        guard let draft = currentDraftText,
              canSaveCurrentDraftAsTemplate else { return false }
        let body = PromptTemplates.bodyForSaving(from: draft)
        saveTemplate(PromptTemplate(
            title: PromptTemplates.suggestedTitle(from: body), body: body))
        return true
    }

    func isRunning(_ roleID: UUID) -> Bool { runningRoles.contains(roleID) }

    /// 一个项目里正在执行的分支数（Slack 工作区角标的思路）：项目菜单
    /// 每行写出来，切项目之前就知道哪个项目还在跑、不用一个个点进去
    /// 看；项目不存在时是 0。
    func runningCount(in projectID: UUID) -> Int {
        guard let project = data.projects.first(where: { $0.id == projectID }) else { return 0 }
        return project.roles.filter { runningRoles.contains($0.id) }.count
    }

    /// 中止一个对话分支正在执行的轮次：通知适配器停下（如结束子进程、关闭连接），
    /// 并取消等待的任务。保留用户消息和部分回复，待发消息由用户确认继续发送。
    func cancelTurn(for roleID: UUID) {
        cancelTokens[roleID]?.cancel()
        runningTasks[roleID]?.cancel()
    }

    /// 停止当前分支正在执行的轮次（macOS 里 ⌘. 是通用的“取消”）：
    /// 轮次跑太久时不用摸到鼠标点“停止”，键盘上直接停；没在执行时什么都不做。
    func cancelCurrentTurn() {
        guard let id = selectedRoleID, isRunning(id) else { return }
        cancelTurn(for: id)
    }

    /// 全部项目里正在执行的轮次总数：菜单里写出来，停之前知道
    /// 会停掉几个。
    var runningTotalCount: Int { runningRoles.count }

    /// 停止全部正在执行的轮次（Linear / Slack 批量停止的思路）：
    /// 好几个分支、甚至好几个项目同时在跑，想全停时不用一个个
    /// 切过去点“停止”；没在跑时什么都不做。排队等着发的消息
    /// 不受影响，轮次停下后照常发出，和单个停止同一口径。
    func cancelAllTurns() {
        for roleID in Array(runningRoles) {
            cancelTurn(for: roleID)
        }
    }

    private func applyProgress(_ progress: AgentProgress, for roleID: UUID, epoch: Int) {
        // 不是本轮代次的进度（上一轮迟到的回调）直接丢弃，避免把已清空的状态写回来。
        guard turnEpoch[roleID] == epoch else { return }
        streamingText[roleID] = progress.text
        if !progress.activity.isEmpty { turnActivity[roleID] = progress.activity }
    }

    func sessions(for role: RelayRole) async throws -> [SessionChoice] {
        guard let project else { return [] }
        let directory = project.directory
        // 保持 detached：这里是 @MainActor 方法，普通 Task 会继承主线程，
        // 而适配器的会话读取是阻塞式同步调用，不能占主线程。
        return try await Task.detached(priority: .userInitiated) {
            switch role.provider {
            case .codex: try CodexAdapter.sessions(directory: directory)
            case .claude: try ClaudeAdapter.sessions(directory: directory)
            case .compatible: []
            }
        }.value
    }

    func history(for role: RelayRole) async throws -> [RelayMessage] {
        guard let project, let sessionID = role.sessionID else { return role.messages }
        let directory = project.directory
        // 同上：保持 detached，避免阻塞式历史读取占主线程。
        let native = try await Task.detached(priority: .userInitiated) {
            switch role.provider {
            case .codex: try CodexAdapter.history(sessionID: sessionID, directory: directory)
            case .claude: try ClaudeAdapter.history(sessionID: sessionID, directory: directory)
            case .compatible: role.messages
            }
        }.value
        return native.isEmpty ? role.messages : native
    }

    @discardableResult
    private func startTurn(project: RelayProject, role: RelayRole, message: String, files: [RelayInputFile],
                           cardID: UUID?, onDelivery: ((Bool) -> Void)? = nil,
                           handoffTargets: [RelayRole] = [], handoffAttachments: [RelayAttachment]? = nil,
                           quoteID: UUID? = nil,
                           appendUserMessage: Bool = true) -> Bool {
        let request = message.isEmpty ? "请查看附件。" : message
        let attachments = files.isEmpty ? nil : files.map(\.attachment)
        // 用户消息与交接卡的发送状态一起落盘，保存成功后才启动模型。
        if appendUserMessage {
            guard update(project.id, { current in
                guard var bound = current.role(role.id) else { return }
                bound.messages.append(RelayMessage(isUser: true, text: request, attachments: attachments,
                                                   quoteID: quoteID,
                                                   allowsRegeneration: cardID == nil && handoffTargets.isEmpty))
                current.roles.replaceByID(bound)
                markReadIfSelected(role.id, in: &current)
                if let cardID, let index = current.cards.firstIndex(where: { $0.id == cardID }) {
                    current.cards[index].status = .sending
                    current.cards[index].updated = Date()
                    current.cards[index].detail = nil
                }
            }) else { return false }
        }
        var prompt = RelayProtocol.prompt(for: role, project: project, message: request,
                                         attachmentNotes: role.provider == .compatible ? "" : RelayInputFile.instructions(for: files),
                                         handoffTargets: handoffTargets)
        if !handoffTargets.isEmpty { prompt += RelayProtocol.handoffIntent(targets: handoffTargets) }
        let directory = project.directory
        let preservePausedQueue = cardID != nil && queuedCount(for: role.id) > 0
        runningRoles.insert(role.id)
        // 新一轮开始，上一轮的失败横幅就清掉：原因只留到下一轮开始。
        lastTurnError[role.id] = nil
        lastTurnDuration[role.id] = nil
        turnActivity[role.id] = ["AI 正在思考…"]
        streamingText[role.id] = ""
        turnStartedAt[role.id] = Date()
        let token = TurnCancellation()
        cancelTokens[role.id] = token
        // 流式进度从适配器的执行线程回调过来，用 Task 跳回主线程再写状态；只接受本轮
        // 代次的进度，轮次结束时代次加一，迟到的进度就被丢弃，不会把已清空的状态写回来。
        turnEpoch[role.id, default: 0] += 1
        let epoch = turnEpoch[role.id]!
        let progress: @Sendable (AgentProgress) -> Void = { [weak self] update in
            Task { @MainActor in self?.applyProgress(update, for: role.id, epoch: epoch) }
        }
        let context = TurnContext(progress: progress, cancellation: token)
        let task = Task { [self] in
            var shouldDrainQueue = false
            defer {
                runningRoles.remove(role.id)
                turnActivity[role.id] = nil
                streamingText[role.id] = nil
                turnStartedAt[role.id] = nil
                runningTasks[role.id] = nil
                cancelTokens[role.id] = nil
                // 轮次结束时代次加一：本轮迟到的流式进度会被 applyProgress 丢弃。
                turnEpoch[role.id, default: 0] += 1
                if shouldDrainQueue, !preservePausedQueue {
                    drainQueue(for: role.id, in: project.id)
                }
            }
            do {
                let reply = try await run(role, directory, prompt, files, context)
                let saved = finish(projectID: project.id, roleID: role.id,
                                   reply: reply, cardID: cardID, recordNativeUserID: appendUserMessage,
                                   handoffTargets: handoffTargets, handoffAttachments: handoffAttachments)
                // 上一轮用时记下来：turnStartedAt 在 defer 里才清，这里还能读到。
                // 顺手攒进分支的耗时统计：几轮、平均多久、最长多久，失败和中止不记；
                // 统计写进分支记录、随数据进磁盘，重启后还在。
                if saved, let started = turnStartedAt[role.id] {
                    let duration = Date().timeIntervalSince(started)
                    lastTurnDuration[role.id] = duration
                    _ = update(project.id) { current in
                        guard var bound = current.role(role.id) else { return }
                        var stats = bound.turnStats ?? TurnStats()
                        stats.record(duration)
                        bound.turnStats = stats
                        bound.recentTurns = TurnLog.appending(
                            TurnRecord(started: started, duration: duration, outcome: .success,
                                       model: bound.model.isEmpty ? bound.provider.title : bound.model),
                            to: bound.recentTurns)
                        current.roles.replaceByID(bound)
                    }
                }
                shouldDrainQueue = saved && !token.isCancelled
                onDelivery?(saved)
            } catch {
                if token.isCancelled || error is CancellationError {
                    // 已中止：保留已流出的部分回复文本和用户消息，不记为失败，恢复为可继续发送。
                    let partial = streamingText[role.id]?.trimmed ?? ""
                    let activity = turnActivity[role.id]
                    if !partial.isEmpty || cardID != nil {
                        _ = update(project.id) { current in
                            if !partial.isEmpty, var bound = current.role(role.id) {
                                bound.messages.append(RelayMessage(
                                    isUser: false, text: partial,
                                    activity: activity?.isEmpty == false ? activity : nil,
                                    model: bound.model.isEmpty ? bound.provider.title : bound.model,
                                    cancelled: true))
                                current.roles.replaceByID(bound)
                                markReadIfSelected(role.id, in: &current)
                            }
                            if let cardID, let index = current.cards.firstIndex(where: { $0.id == cardID }) {
                                current.cards[index].status = .uncertain
                                current.cards[index].updated = Date()
                                current.cards[index].detail = "发送已中止。请查看目标会话，核对是否已收到。"
                            }
                        }
                    }
                    recordTurn(.cancelled, for: role.id, in: project.id)
                    onDelivery?(false)
                    return
                }
                let ambiguous = error as? PartiallySent
                _ = update(project.id) { current in
                    if let binding = ambiguous?.sessionID, var bound = current.role(role.id) {
                        bound.sessionID = binding
                        current.roles.replaceByID(bound)
                    }
                    if let cardID, var card = current.cards.first(where: { $0.id == cardID }) {
                        card.status = ambiguous == nil ? .failed : .uncertain
                        card.detail = error.localizedDescription
                        current.cards.replaceByID(card)
                    }
                }
                if cardID == nil {
                    lastTurnError[role.id] = error.localizedDescription
                }
                recordTurn(.failed, for: role.id, in: project.id, error: error.localizedDescription)
                onDelivery?(false)
            }
        }
        runningTasks[role.id] = task
        return true
    }

    /// 轮次记录进分支的最近轮次列表：失败和中止走这里，成功那条在耗时统计
    /// 的同一个写盘里顺手记，不多写一次磁盘；开始时间拿不到时不记。
    /// 失败的原因一起记下来，事后翻记录才知道是断网还是服务端报错。
    private func recordTurn(_ outcome: TurnRecord.Outcome, for roleID: UUID, in projectID: UUID,
                            error: String? = nil) {
        guard let started = turnStartedAt[roleID] else { return }
        let record = TurnRecord(started: started, duration: Date().timeIntervalSince(started),
                                outcome: outcome, error: error)
        _ = update(projectID) { current in
            guard var bound = current.role(roleID) else { return }
            var recorded = record
            // 回答那轮的模型和成功那轮同一条口径：没选具体模型时记提供方名。
            recorded.model = bound.model.isEmpty ? bound.provider.title : bound.model
            bound.recentTurns = TurnLog.appending(recorded, to: bound.recentTurns)
            current.roles.replaceByID(bound)
        }
    }

    /// 清空轮次耗时统计与最近轮次记录：统计攒久了全是旧数据，换了模型、
    /// 换了做法后想从干净的基线重新算，不用等旧记录一条条被顶掉；只记
    /// 内存的“上一轮用时 / 失败原因”一起清掉，对话里不留旧数。
    /// 清掉的记录跑过的轮次不会再回来，但之后跑的新轮次照常记。
    func clearTurnHistory(for roleID: UUID) {
        guard let project else { return }
        lastTurnDuration[roleID] = nil
        lastTurnError[roleID] = nil
        _ = update(project.id) { current in
            guard var bound = current.role(roleID) else { return }
            bound.turnStats = nil
            bound.recentTurns = []
            current.roles.replaceByID(bound)
        }
    }

    private nonisolated static func runAgent(role: RelayRole, directory: String, prompt: String,
                                             files: [RelayInputFile], context: TurnContext) async throws -> AgentReply {
        // 用子任务而不是 Task.detached：取消会沿任务树传进来，适配器里的同步等待
        // 靠中止令牌打断，任务取消本身也能被各适配器的检查点感知到。
        try await Task(priority: .userInitiated) {
            switch role.provider {
            case .codex: try CodexAdapter.run(role: role, directory: directory, prompt: prompt, attachments: files, context: context)
            case .claude: try ClaudeAdapter.run(role: role, directory: directory, prompt: prompt, attachments: files, context: context)
            case .compatible: try await CompatibleAdapter.run(role: role, prompt: prompt, attachments: files, context: context)
            }
        }.value
    }

    private func finish(projectID: UUID, roleID: UUID, reply: AgentReply, cardID: UUID?,
                        recordNativeUserID: Bool,
                        handoffTargets: [RelayRole] = [], handoffAttachments: [RelayAttachment]? = nil) -> Bool {
        update(projectID) { project in
            guard var role = project.role(roleID) else { return }
            let (text, proposals) = RelayProtocol.decode(reply.text, from: role, in: project,
                                                         handoffTargets: handoffTargets)
            if let sessionID = reply.sessionID { role.sessionID = sessionID }
            // 用户消息已在 startTurn() 时写入，这里只追加 AI 回复及其活动摘要。
            // 同时把本轮的原生 ID 打到本地消息上：用户消息取 nativeUserID，回复取
            // nativeReplyID，之后合并原生历史时优先按 ID 匹配。回答模型也一起
            // 记下来：分支中途换过模型时，翻旧回复才知道那句是谁答的；没选
            // 具体模型时（走 CLI 默认模型）记提供方名，不编造模型 ID。
            role.messages.append(RelayMessage(isUser: false, text: text,
                                              activity: reply.activity.isEmpty ? nil : reply.activity,
                                              nativeID: reply.nativeReplyID,
                                              model: role.model.isEmpty ? role.provider.title : role.model))
            if let lastUser = role.messages.lastIndex(where: \.isUser) {
                if recordNativeUserID, let userNativeID = reply.nativeUserID {
                    role.messages[lastUser].nativeID = userNativeID
                }
                if !proposals.isEmpty {
                    role.messages[lastUser].allowsRegeneration = false
                }
            }
            project.roles.replaceByID(role)
            markReadIfSelected(roleID, in: &project)
            var updatedProposals = proposals
            if let handoffAttachments, !updatedProposals.isEmpty {
                for index in updatedProposals.indices { updatedProposals[index].attachments = handoffAttachments }
            }
            project.cards.append(contentsOf: updatedProposals)
            guard let cardID, var card = project.cards.first(where: { $0.id == cardID }) else { return }
            card.status = card.kind == .requirements ? .returned : .sent
            card.updated = Date()
            card.detail = text
            project.cards.replaceByID(card)
            markOriginal(card, in: &project)
            if card.kind == .task, let source = project.role(card.source), !source.archived {
                project.cards.append(RelayCard(
                    source: card.target, target: card.source, title: "回传 · " + card.title, brief: text,
                    kind: .result, original: card.id
                ))
            }
        }
    }

    private func markOriginal(_ card: RelayCard, in project: inout RelayProject) {
        if let origin = card.original, var original = project.cards.first(where: { $0.id == origin }) {
            original.status = .returned
            project.cards.replaceByID(original)
        }
    }

    private func recipient(of card: RelayCard, in project: RelayProject) throws -> RelayRole {
        guard let source = project.role(card.source), let target = project.role(card.target),
              source.id != target.id, !source.archived, !target.archived else {
            throw RelayError("请选择两个可用且不同的对话作为来源和接收方。")
        }
        if card.kind == .requirements && (source.kind != .requirement || target.kind != .business) {
            throw RelayError("子需求交接须由子需求对话发给主业务。")
        }
        return target
    }

    private func conversationKey(_ role: RelayRole) -> String {
        if role.provider == .compatible {
            if let id = role.modelConnectionID { return "compatible:" + id.uuidString + "|" + role.model }
            return legacyConversationKey(endpoint: role.endpoint, model: role.model)
        }
        return role.provider.rawValue + ":" + (role.sessionID ?? "")
    }

    private func legacyConversationKey(endpoint: String, model: String) -> String {
        "compatible:" + endpoint + "|" + model
    }

    private func resolvedRole(_ role: RelayRole) throws -> RelayRole {
        if role.provider != .compatible {
            guard role.model.isEmpty || modelCatalog.models(for: role.provider).contains(role.model) else {
                throw RelayError("当前模型已从模型配置移除，请在分支设置重新选择。")
            }
            return role
        }

        guard let connection = modelCatalog.connection(role.modelConnectionID), !role.model.isEmpty else {
            throw RelayError("请在分支设置选择一个已启用的自配模型。")
        }
        guard connection.enabledModels.contains(role.model) else {
            throw RelayError("当前模型已停用，请在模型配置重新启用，或在分支设置更换模型。")
        }
        var resolved = role
        resolved.endpoint = connection.endpoint
        return resolved
    }

    private func validDirectory(_ path: String) -> String? {
        let url = URL(fileURLWithPath: (path.trimmed as NSString).expandingTildeInPath).resolvingSymlinksInPath()
        var directory: ObjCBool = false
        guard !path.trimmed.isEmpty, FileManager.default.fileExists(atPath: url.path, isDirectory: &directory),
              directory.boolValue else {
            errorMessage = "请选择有效的工作目录。"
            return nil
        }
        return url.path
    }

    @discardableResult
    private func update(_ id: UUID, _ mutate: (inout RelayProject) -> Void) -> Bool {
        var next = data
        guard let index = next.projects.firstIndex(where: { $0.id == id }) else { return false }
        mutate(&next.projects[index])
        return apply(next)
    }

    @discardableResult
    private func apply(_ next: RelayData) -> Bool {
        guard let dataURL, !storageBlocked else {
            errorMessage = "DevRelay 数据当前无法保存。"
            return false
        }
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            // 先把上一份数据留个备份：万一新文件写坏或下次读不出来，还能从 .bak 恢复。
            // 备份失败不拦保存，尽力而为。
            if FileManager.default.fileExists(atPath: dataURL.path) {
                let backup = dataURL.appendingPathExtension("bak")
                try? Data(contentsOf: dataURL, options: .mappedIfSafe).write(to: backup, options: .atomic)
            }
            try encoder.encode(next).write(to: dataURL, options: .atomic)
            data = next
            return true
        } catch {
            errorMessage = "保存 DevRelay 数据失败。\(error.localizedDescription)"
            return false
        }
    }
}

extension Array where Element: Identifiable {
    mutating func replaceByID(_ item: Element) {
        if let index = firstIndex(where: { $0.id == item.id }) {
            self[index] = item
        } else {
            append(item)
        }
    }
}
