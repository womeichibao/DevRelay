import Foundation

enum Provider: String, Codable, CaseIterable, Identifiable, Sendable {
    case codex, claude, compatible

    var id: Self { self }
    var title: String {
        switch self {
        case .codex: "Codex"
        case .claude: "Claude Code"
        case .compatible: "自配模型"
        }
    }
}

enum RoleKind: String, Codable, CaseIterable, Identifiable, Sendable {
    case business, developer, tester, fixer, requirement

    var id: Self { self }
    var title: String {
        switch self {
        case .business: "主业务"
        case .developer: "开发"
        case .tester: "测试"
        case .fixer: "改 Bug"
        case .requirement: "子需求"
        }
    }
    var symbol: String {
        switch self {
        case .business: "doc.text"
        case .developer: "chevron.left.forwardslash.chevron.right"
        case .tester: "checkmark.shield"
        case .fixer: "ladybug"
        case .requirement: "arrow.triangle.branch"
        }
    }
    var instructions: String {
        RolePrompts.instructions(for: self)
    }

    var legacyInstructions: String {
        switch self {
        case .business: "维护主 PRD 和开发阶段。依据已确认的需求安排开发或测试。收到测试失败或修复结果时补充复现条件、期望行为和回归范围。"
        case .developer: "按已批准的任务实施，交付时说明实际变更、验证结果和相关文件。"
        case .tester: "依据任务的验收条件验证行为，记录通过项、失败项、复现步骤和实际结果。"
        case .fixer: "按主业务确认的预期行为修复缺陷，并说明变更和回归结果。需求语义不明确时提出具体问题。"
        case .requirement: "与用户讨论子需求，维护子 PRD。确认收尾时生成一张发给主业务的任务卡，列明子 PRD 路径、已确认的决策和合并时需核对的内容。"
        }
    }
}

struct RelayProject: Codable, Identifiable, Sendable {
    var id = UUID()
    var name: String
    var directory: String
    var roles: [RelayRole] = RoleKind.allCases.filter { $0 != .requirement && $0 != .fixer }
        .map { RelayRole(kind: $0) }
    var cards: [RelayCard] = []
    /// 一句话说明这个项目是干嘛的（Linear / Notion 的项目说明思路）：侧边栏直接显示，
    /// 项目多了不用点进去才知道它是哪个。旧数据没有该字段时为空。
    var note = ""
    /// 上次看的分支（Slack / VS Code 重开回到上次位置的思路）：重启应用后
    /// 回到这个分支，不用每次都从主业务点过去；旧数据没有该字段时为空。
    var lastRole: UUID?

    /// 合成 Codable 解码时非可选字段缺键会直接抛错（即使声明里有默认值），
    /// 所以这里手写解码：缺的字段按默认值补，旧数据升级时不会整份读坏。
    /// 注意：加了 init(from:) 后合成的 memberwise 初始化就没了，这里把它补回来。
    init(id: UUID = UUID(), name: String, directory: String, note: String = "",
         lastRole: UUID? = nil,
         roles: [RelayRole] = RoleKind.allCases.filter { $0 != .requirement && $0 != .fixer }.map { RelayRole(kind: $0) },
         cards: [RelayCard] = []) {
        self.id = id
        self.name = name
        self.directory = directory
        self.note = note
        self.lastRole = lastRole
        self.roles = roles
        self.cards = cards
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        name = try c.decode(String.self, forKey: .name)
        directory = try c.decode(String.self, forKey: .directory)
        note = try c.decodeIfPresent(String.self, forKey: .note) ?? ""
        lastRole = try c.decodeIfPresent(UUID.self, forKey: .lastRole)
        roles = try c.decodeIfPresent([RelayRole].self, forKey: .roles) ?? []
        cards = try c.decodeIfPresent([RelayCard].self, forKey: .cards) ?? []
    }

    var business: RelayRole? { roles.first { $0.kind == .business } }
    func role(_ id: UUID) -> RelayRole? { roles.first { $0.id == id } }

    /// 发给该分支、等用户审核的待确认卡数量，用于侧边栏角标：一眼看出哪个分支有卡等着审。
    func pendingCardCount(for roleID: UUID) -> Int {
        cards.count { $0.target == roleID && $0.status == .pending }
    }

    /// 全项目未读消息数，用于项目菜单角标：切项目之前就知道哪个项目有
    /// 新消息等着看，不用一个个点进去；正在看的分支读数已记满，贡献为 0。
    var unreadCount: Int { roles.reduce(0) { $0 + $1.unreadCount } }

    /// 待处理交接：按创建时间升序，最老的在最上面。审批是先来先办的队列，
    /// 最老的卡沉底最容易超期被漏掉；记录则按最新优先。
    func awaitingCards() -> [RelayCard] {
        cards.filter { [.pending, .sending, .uncertain, .failed].contains($0.status) }
            .sorted { $0.created < $1.created }
    }

    func historyCards() -> [RelayCard] {
        cards.filter { [.sent, .returned, .cancelled].contains($0.status) }
            .sorted { $0.created > $1.created }
    }
}

struct RelayRole: Codable, Identifiable, Sendable {
    var id = UUID()
    var kind: RoleKind
    var name: String
    var instructions: String
    var allowTestWorkspaceWrites: Bool?
    var provider: Provider = .codex
    var sessionID: String?
    var model = ""
    var endpoint = ""
    var modelConnectionID: UUID?
    var archived = false
    /// 置顶的分支在侧边栏排在前面（Slack / Linear 的钉选）：常用分支不用往下翻。
    /// 旧数据没有该字段时为 false。
    var pinned = false
    /// 一句话说明这个分支负责什么（Linear / Notion 的分支说明）：侧边栏直接显示，
    /// 分支多了不用点进去才知道它是干嘛的。旧数据没有该字段时为空。
    var note = ""
    /// 未读消息数：消息总数减去上次点开分支时记下的已读数（Slack / Telegram 的未读）。
    /// 旧数据没有已读数（nil）时按全部已读算，点开一次即清零，不会把历史都算成未读。
    var readCount: Int?
    /// 本分支的轮次耗时统计（Linear / GitHub Actions 的运行耗时思路）：
    /// 上一轮只记内存、重启就清，看不出跑得慢是偶然还是常态；攒进磁盘后
    /// 重启还在，几轮、平均多久、最长多久一直能看到。旧数据没有该字段时为 nil。
    var turnStats: TurnStats?
    /// 本分支最近 10 轮的记录（GitHub Actions 的运行记录思路）：耗时统计
    /// 只说几轮、平均多久，看不出上一轮什么时候跑的、跑成还是跑挂了；
    /// 最近 10 轮的时间、用时和结果列在分支设置里。旧数据没有该字段时为空。
    var recentTurns: [TurnRecord] = []
    var unreadCount: Int { max(0, messages.count - (readCount ?? messages.count)) }
    var messages: [RelayMessage] = []
    var conversationArchives: [String: [RelayMessage]]?

    init(kind: RoleKind) {
        self.kind = kind
        name = kind.title
        instructions = kind.instructions
        // 新分支创建时还没有消息，已读数记 0：之后消息送到没在看的分支时，未读才能数出来。
        readCount = 0
    }

    /// 同 RelayProject：手写解码，pinned / note 等后加字段缺键时按默认值补。
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        kind = try c.decode(RoleKind.self, forKey: .kind)
        name = try c.decode(String.self, forKey: .name)
        instructions = try c.decode(String.self, forKey: .instructions)
        allowTestWorkspaceWrites = try c.decodeIfPresent(Bool.self, forKey: .allowTestWorkspaceWrites)
        provider = try c.decodeIfPresent(Provider.self, forKey: .provider) ?? .codex
        sessionID = try c.decodeIfPresent(String.self, forKey: .sessionID)
        model = try c.decodeIfPresent(String.self, forKey: .model) ?? ""
        endpoint = try c.decodeIfPresent(String.self, forKey: .endpoint) ?? ""
        modelConnectionID = try c.decodeIfPresent(UUID.self, forKey: .modelConnectionID)
        archived = try c.decodeIfPresent(Bool.self, forKey: .archived) ?? false
        pinned = try c.decodeIfPresent(Bool.self, forKey: .pinned) ?? false
        note = try c.decodeIfPresent(String.self, forKey: .note) ?? ""
        readCount = try c.decodeIfPresent(Int.self, forKey: .readCount)
        turnStats = try c.decodeIfPresent(TurnStats.self, forKey: .turnStats)
        recentTurns = try c.decodeIfPresent([TurnRecord].self, forKey: .recentTurns) ?? []
        messages = try c.decodeIfPresent([RelayMessage].self, forKey: .messages) ?? []
        conversationArchives = try c.decodeIfPresent([String: [RelayMessage]].self, forKey: .conversationArchives)
    }

    var modelSelection: ModelSelection {
        get { ModelSelection(connectionID: modelConnectionID, model: model) }
        set {
            modelConnectionID = newValue.connectionID
            model = newValue.model
        }
    }
}

struct RelayMessage: Codable, Identifiable, Sendable {
    var id = UUID()
    var isUser: Bool
    var text: String
    var handoffCardIDs: [UUID]?
    var attachments: [RelayAttachment]?
    // AI 回复的思路与工具调用摘要；旧数据没有该字段时解码为 nil。
    var activity: [String]?
    /// 原生会话历史里对应这条消息的 ID（Codex 的 item id、Claude 的 transcript uuid）。
    /// 合并时优先按 nativeID 匹配，匹配不上再回退到文本匹配；旧数据没有该字段时为 nil。
    var nativeID: String?
    /// 收藏（Slack / ChatGPT 的星标）：好回复留着以后找；旧数据没有该字段时为 false。
    var starred = false
    /// 消息发出 / 收到时的时间（Slack / Telegram 的时间线思路）：对话按天分组、
    /// 每条消息带时间，翻长对话时知道这句话是哪天几点说的；旧数据没有该字段
    /// 时按解码时的时间算，归到“今天”那组，不编造具体时间。
    var created = Date()
    /// 回答这条 AI 回复时用的模型（ChatGPT / Claude 桌面端每条回复旁都写
    /// 模型名）：分支中途换过模型时，翻旧回复才知道那句是谁答的；旧数据
    /// 没有该字段时为 nil，不显示；用户消息和原生历史合并进来的消息没有。
    var model: String?
    /// 这条 AI 回复是中止后留下的半截（ChatGPT / Slack 的“已停止”提示
    /// 思路）：停下来时已流出的部分照样存进对话，但不标一下，事后翻
    /// 到这句会以为 AI 自己说完了；旧数据没有该字段时为 false，不显示。
    var cancelled = false
    /// 这条用户消息引用的是哪条原文（Slack / ChatGPT 的引用回复思路）：
    /// 引用块本身只是插进输入框的 "> ..." 文本，翻到这条消息时不知道
    /// 引的是哪句；记下原文 id 才能点一下跳回去；旧数据没有该字段时
    /// 为 nil，不显示。只记同一对话里的消息 id。
    var quoteID: UUID?
    /// 普通对话口令可重新生成。派单、交接和导入的历史保留原有发送语义。
    var allowsRegeneration: Bool?

    /// 同 RelayProject：手写解码，starred 等后加字段缺键时按默认值补。
    /// 加了 init(from:) 后合成的 memberwise 初始化就没了，这里把它补回来。
    init(id: UUID = UUID(), isUser: Bool, text: String, handoffCardIDs: [UUID]? = nil,
         attachments: [RelayAttachment]? = nil, activity: [String]? = nil,
         nativeID: String? = nil, starred: Bool = false, created: Date = Date(),
         model: String? = nil, cancelled: Bool = false, quoteID: UUID? = nil,
         allowsRegeneration: Bool? = nil) {
        self.id = id
        self.isUser = isUser
        self.text = text
        self.handoffCardIDs = handoffCardIDs
        self.attachments = attachments
        self.activity = activity
        self.nativeID = nativeID
        self.starred = starred
        self.created = created
        self.model = model
        self.cancelled = cancelled
        self.quoteID = quoteID
        self.allowsRegeneration = allowsRegeneration
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        isUser = try c.decode(Bool.self, forKey: .isUser)
        text = try c.decode(String.self, forKey: .text)
        handoffCardIDs = try c.decodeIfPresent([UUID].self, forKey: .handoffCardIDs)
        attachments = try c.decodeIfPresent([RelayAttachment].self, forKey: .attachments)
        activity = try c.decodeIfPresent([String].self, forKey: .activity)
        nativeID = try c.decodeIfPresent(String.self, forKey: .nativeID)
        starred = try c.decodeIfPresent(Bool.self, forKey: .starred) ?? false
        created = try c.decodeIfPresent(Date.self, forKey: .created) ?? Date()
        model = try c.decodeIfPresent(String.self, forKey: .model)
        cancelled = try c.decodeIfPresent(Bool.self, forKey: .cancelled) ?? false
        quoteID = try c.decodeIfPresent(UUID.self, forKey: .quoteID)
        allowsRegeneration = try c.decodeIfPresent(Bool.self, forKey: .allowsRegeneration)
    }
}

struct SessionChoice: Identifiable, Sendable {
    var id: String
    var title: String
    var directory: String
    /// 会话最后活动时间（VS Code 最近打开 / Finder 按修改时间排的思路）：
    /// 标题相似的会话好几个时，先看最近动过哪个；拿不到时间时为 nil，不显示。
    var lastActive: Date? = nil
}

enum CardKind: String, Codable, CaseIterable, Sendable {
    case task, result, requirements
}

enum CardStatus: String, Codable, Sendable {
    case pending, sending, sent, returned, cancelled, uncertain, failed

    var title: String {
        switch self {
        case .pending: "待确认"
        case .sending: "执行中"
        case .sent: "已送达"
        case .returned: "已回传"
        case .cancelled: "已撤销"
        case .uncertain: "发送状态待核对"
        case .failed: "执行失败"
        }
    }
}

struct RelayCard: Codable, Identifiable, Sendable {
    var id = UUID()
    var source: UUID
    var target: UUID
    var title: String
    var brief: String
    var acceptance = ""
    var kind: CardKind = .task
    var original: UUID?
    var status: CardStatus = .pending
    var created = Date()
    /// 最近一次状态变化的时间（Linear / GitHub 的时间线思路）：创建是一定有的节点，
    /// 状态变化是第二个节点。旧数据没有该时间时为 nil，时间线只显示创建节点，不编造。
    var updated: Date?
    var detail: String?
    var attachments: [RelayAttachment]?
    /// 验收清单里已勾选的项（下标）：验收条件按行拆，审卡时一项一项打勾；
    /// 旧数据没有该字段时为空。下标按拆分后的顺序记，改了验收条件文字后
    /// 勾选可能错位，改验收条件时应以新清单为准。
    var checkedAcceptance: [Int] = []
    /// 审卡人自己写的备注（Linear / Notion 的私人备注思路）：这张卡为什么
    /// 先不确认、要等谁、有什么顾虑，写下来下次打开还记得；和系统写的
    /// detail（失败原因、发送回执）不是一回事，详情页里分开展示。
    /// 旧数据没有该字段时为空。
    var note = ""

    /// 同 RelayProject：手写解码，updated 等后加字段缺键时按默认值补。
    /// 加了 init(from:) 后合成的 memberwise 初始化就没了，这里把它补回来。
    init(id: UUID = UUID(), source: UUID, target: UUID, title: String, brief: String,
         acceptance: String = "", kind: CardKind = .task, original: UUID? = nil,
         status: CardStatus = .pending, created: Date = Date(), updated: Date? = nil,
         detail: String? = nil, attachments: [RelayAttachment]? = nil,
         checkedAcceptance: [Int] = [], note: String = "") {
        self.id = id
        self.source = source
        self.target = target
        self.title = title
        self.brief = brief
        self.acceptance = acceptance
        self.kind = kind
        self.original = original
        self.status = status
        self.created = created
        self.updated = updated
        self.detail = detail
        self.attachments = attachments
        self.checkedAcceptance = checkedAcceptance
        self.note = note
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        source = try c.decode(UUID.self, forKey: .source)
        target = try c.decode(UUID.self, forKey: .target)
        title = try c.decode(String.self, forKey: .title)
        brief = try c.decode(String.self, forKey: .brief)
        acceptance = try c.decodeIfPresent(String.self, forKey: .acceptance) ?? ""
        kind = try c.decodeIfPresent(CardKind.self, forKey: .kind) ?? .task
        original = try c.decodeIfPresent(UUID.self, forKey: .original)
        status = try c.decodeIfPresent(CardStatus.self, forKey: .status) ?? .pending
        created = try c.decodeIfPresent(Date.self, forKey: .created) ?? Date()
        updated = try c.decodeIfPresent(Date.self, forKey: .updated)
        detail = try c.decodeIfPresent(String.self, forKey: .detail)
        attachments = try c.decodeIfPresent([RelayAttachment].self, forKey: .attachments)
        checkedAcceptance = try c.decodeIfPresent([Int].self, forKey: .checkedAcceptance) ?? []
        note = try c.decodeIfPresent(String.self, forKey: .note) ?? ""
    }
}

struct RelayData: Codable {
    var projects: [RelayProject] = []
    var lastProject: UUID?
    var modelCatalog: ModelCatalog?
    /// 常用口令模板（Raycast / Slack 的 Snippets 思路）：写一次存下来，
    /// 以后点一下就填进输入框。旧数据没有该字段时为空。
    var promptTemplates: [PromptTemplate] = []

    /// 同 RelayProject：手写解码，缺键时按默认值补。
    /// 加了 init(from:) 后合成的 memberwise 初始化就没了，这里把它补回来。
    init(projects: [RelayProject] = [], lastProject: UUID? = nil, modelCatalog: ModelCatalog? = nil,
         promptTemplates: [PromptTemplate] = []) {
        self.projects = projects
        self.lastProject = lastProject
        self.modelCatalog = modelCatalog
        self.promptTemplates = promptTemplates
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        projects = try c.decodeIfPresent([RelayProject].self, forKey: .projects) ?? []
        lastProject = try c.decodeIfPresent(UUID.self, forKey: .lastProject)
        modelCatalog = try c.decodeIfPresent(ModelCatalog.self, forKey: .modelCatalog)
        promptTemplates = try c.decodeIfPresent([PromptTemplate].self, forKey: .promptTemplates) ?? []
    }
}

struct ModelCatalog: Codable, Equatable, Sendable {
    var connections: [ModelConnection] = []
    var nativeModels: [String: [String]] = [:]

    /// 同 RelayProject：手写解码，缺键时按默认值补。
    /// 加了 init(from:) 后合成的 memberwise 初始化就没了，这里把它补回来。
    init(connections: [ModelConnection] = [], nativeModels: [String: [String]] = [:]) {
        self.connections = connections
        self.nativeModels = nativeModels
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        connections = try c.decodeIfPresent([ModelConnection].self, forKey: .connections) ?? []
        nativeModels = try c.decodeIfPresent([String: [String]].self, forKey: .nativeModels) ?? [:]
    }

    func models(for provider: Provider) -> [String] { nativeModels[provider.rawValue] ?? [] }

    func connection(_ id: UUID?) -> ModelConnection? { connections.first { $0.id == id } }

    func choices(for provider: Provider) -> [ModelChoice] {
        if provider == .compatible {
            return connections.flatMap { connection in
                connection.enabledModels.map { model in
                    ModelChoice(selection: ModelSelection(connectionID: connection.id, model: model),
                                title: "\(model) · \(connection.name)")
                }
            }
        }
        return [ModelChoice(selection: ModelSelection(), title: "沿用提供方默认")]
            + models(for: provider).map { ModelChoice(selection: ModelSelection(model: $0), title: $0) }
    }
}

struct ModelSelection: Hashable {
    var connectionID: UUID?
    var model = ""
}

struct ModelChoice: Identifiable {
    let selection: ModelSelection
    let title: String

    var id: ModelSelection { selection }
}

struct ModelConnection: Codable, Identifiable, Equatable, Sendable {
    var id = UUID()
    var name = ""
    var endpoint = ""
    var discoveredModels: [String] = []
    var manualModels: [String] = []
    var enabledModels: [String] = []

    /// 同 RelayProject：手写解码，缺键时按默认值补。
    /// 加了 init(from:) 后合成的 memberwise 初始化就没了，这里把它补回来。
    init(id: UUID = UUID(), name: String = "", endpoint: String = "",
         discoveredModels: [String] = [], manualModels: [String] = [], enabledModels: [String] = []) {
        self.id = id
        self.name = name
        self.endpoint = endpoint
        self.discoveredModels = discoveredModels
        self.manualModels = manualModels
        self.enabledModels = enabledModels
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? ""
        endpoint = try c.decodeIfPresent(String.self, forKey: .endpoint) ?? ""
        discoveredModels = try c.decodeIfPresent([String].self, forKey: .discoveredModels) ?? []
        manualModels = try c.decodeIfPresent([String].self, forKey: .manualModels) ?? []
        enabledModels = try c.decodeIfPresent([String].self, forKey: .enabledModels) ?? []
    }

    var models: [String] { modelIDs(discoveredModels + manualModels + enabledModels) }
}

func modelIDs(_ values: [String]) -> [String] {
    var seen: Set<String> = []
    return values.map(\.trimmed).filter { !$0.isEmpty && seen.insert($0).inserted }
        .sorted { $0.localizedStandardCompare($1) == .orderedAscending }
}

/// 适配器解析时遇到未知字段/事件的诊断记录：只记到系统日志，不抛错、不编造数据。
/// 同一标签在一次进程内只记一次，避免刷屏。
/// 诊断日志也留一份在内存里（最近 100 条，带时间），帮助菜单的“诊断日志”能
/// 直接看到：轮次丢了工具调用、历史里冒出不认识的内容时，不用再去翻系统日志。
struct DiagnosticEntry: Equatable, Sendable {
    var date: Date
    var label: String
    /// 哪家适配器记的：Codex、Claude、自配模型；诊断日志按来源筛时用它。
    var source: String
}

enum AdapterDiagnostics {
    static let maximumEntries = 100

    private final class NotedSet: @unchecked Sendable {
        private let lock = NSLock()
        private var set: Set<String> = []
        func insert(_ value: String) -> Bool {
            lock.lock()
            defer { lock.unlock() }
            return set.insert(value).inserted
        }
        func clear() {
            lock.lock()
            defer { lock.unlock() }
            set.removeAll()
        }
    }

    private final class EntryLog: @unchecked Sendable {
        private let lock = NSLock()
        private var entries: [DiagnosticEntry] = []
        func append(_ entry: DiagnosticEntry) {
            lock.lock()
            defer { lock.unlock() }
            entries.append(entry)
            if entries.count > AdapterDiagnostics.maximumEntries {
                entries.removeFirst(entries.count - AdapterDiagnostics.maximumEntries)
            }
        }
        func snapshot() -> [DiagnosticEntry] {
            lock.lock()
            defer { lock.unlock() }
            return entries
        }
        func clear() {
            lock.lock()
            defer { lock.unlock() }
            entries.removeAll()
        }
    }

    private static let noted = NotedSet()
    private static let log = EntryLog()

    static func note(_ label: String, source: String) {
        guard noted.insert(label) else { return }
        log.append(DiagnosticEntry(date: Date(), label: label, source: source))
        NSLog("DevRelay: 忽略未知内容：%@", label)
    }

    /// 内存里的诊断记录，按时间升序；同一标签只留第一次出现的那条。
    static func entries() -> [DiagnosticEntry] { log.snapshot() }

    /// 按来源筛选：Codex、Claude、自配模型的未知内容混在一起时，只看其中
    /// 一家的；nil 为全部。再叠加关键字搜索（Xcode 控制台的过滤框思路）：
    /// 记下某个未知字段名时直接搜它，不用一百条一行行扫；不区分大小写，
    /// 来源名也参与匹配。纯函数，方便测试。
    static func filtered(_ entries: [DiagnosticEntry], source: String?, query: String = "") -> [DiagnosticEntry] {
        var result = entries
        if let source { result = result.filter { $0.source == source } }
        let keyword = query.trimmed
        guard !keyword.isEmpty else { return result }
        return result.filter {
            $0.label.localizedCaseInsensitiveContains(keyword)
                || $0.source.localizedCaseInsensitiveContains(keyword)
        }
    }

    /// 是否有筛选动过默认（Linear 清除筛选的思路，和待处理
    /// 总览、全局搜索、⌘K 一键清除筛选同一条线）：按来源筛着
    /// 时想回到全看，不用再点开菜单选回全部；关键字有自己的
    /// 清空按钮，不算在这里，清除筛选也不动关键字。纯函数，
    /// 方便测试。
    static func hasActiveFilter(source: String? = nil) -> Bool {
        source != nil
    }

    static func clear() {
        // 清掉“记过一次”的集合：清空日志后，同样的未知内容再出现会重新记一条。
        noted.clear()
        log.clear()
    }
}

struct RelayError: LocalizedError, Sendable {
    let message: String
    var errorDescription: String? { message }

    init(_ message: String) { self.message = message }
}

struct PartiallySent: LocalizedError, Sendable {
    let message: String
    var sessionID: String?
    var errorDescription: String? { message }
}

struct AgentReply: Sendable {
    var text: String
    var sessionID: String?
    // 本轮 AI 的思路与工具调用摘要；没有可展示的活动时为空。
    var activity: [String] = []
    /// 本轮用户消息在原生会话历史里的 ID（Codex item id / Claude transcript uuid），
    /// 用于把立即显示的本地消息和原生历史按 ID 对上；取不到时为 nil，合并回退到文本匹配。
    var nativeUserID: String?
    /// 本轮 AI 回复在原生会话历史里的 ID，同上。
    var nativeReplyID: String?
}

/// 一轮执行中流出的部分结果：已出的回复文本和当前的思路与工具调用摘要。
struct AgentProgress: Sendable {
    var text: String
    var activity: [String]
}

/// 一轮执行的中止令牌。适配器在令牌上登记中止动作（如结束子进程、关闭连接），
/// 工作台取消轮次时调用 cancel()，适配器据此尽快停下并抛出 CancellationError。
final class TurnCancellation: @unchecked Sendable {
    private let lock = NSLock()
    private var handlers: [() -> Void] = []
    private(set) var isCancelled = false

    func register(_ handler: @escaping () -> Void) {
        lock.lock()
        defer { lock.unlock() }
        if isCancelled { handler() } else { handlers.append(handler) }
    }

    func cancel() {
        lock.lock()
        let pending = handlers
        handlers.removeAll()
        isCancelled = true
        lock.unlock()
        for handler in pending { handler() }
    }
}

/// 一轮执行传给适配器的上下文：流式进度回调和中止令牌。
struct TurnContext: Sendable {
    var progress: @Sendable (AgentProgress) -> Void
    var cancellation: TurnCancellation

    static let inactive = TurnContext(progress: { _ in }, cancellation: TurnCancellation())
}

/// 相对时间文案：卡片列表里一眼看出哪张卡放了多久。
enum RelayTime {
    static func agoString(from date: Date, now: Date = Date()) -> String {
        let seconds = max(0, Int(now.timeIntervalSince(date)))
        if seconds < 60 { return "刚刚" }
        if seconds < 3600 { return "\(seconds / 60)分钟前" }
        if seconds < 86400 { return "\(seconds / 3600)小时前" }
        return "\(seconds / 86400)天前"
    }

    /// 执行中已用时间：轮次跑了多久一眼看到，跑得久了就知道该等还是该停。
    static func elapsedString(from date: Date, now: Date = Date()) -> String {
        durationString(seconds: max(0, Int(now.timeIntervalSince(date))))
    }

    /// 一段时长：60 秒内只显示秒，60 秒以上显示分和秒，1 小时以上显示小时和分。
    /// 上一轮用时和执行中计时共用，免得两处文案写岔。
    static func durationString(seconds: Int) -> String {
        let seconds = max(0, seconds)
        if seconds < 60 { return "\(seconds) 秒" }
        if seconds < 3600 { return "\(seconds / 60) 分 \(String(format: "%02d", seconds % 60)) 秒" }
        return "\(seconds / 3600) 小时 \(seconds % 3600 / 60) 分"
    }

    /// 消息上的时刻：只显示时和分，如 14:32，日期由按天分组的分隔线承担。
    static func clockString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }

    /// 时刻悬停时的完整日期时间：只看“14:32”不知道是哪一天，往前翻几天
    /// 前的消息时鼠标停在时刻上看一眼就知道，不用再去找日期分隔线。
    static func fullString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月d日 HH:mm"
        return formatter.string(from: date)
    }
}

extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }

    func capped(_ maximum: Int) -> String {
        count <= maximum ? self : String(prefix(maximum)) + "…"
    }
}
