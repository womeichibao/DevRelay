import SwiftUI

struct ModelSettingsSheet: View {
    private enum Section: Equatable {
        case native(Provider)
        case connection(UUID)
    }

    let store: RelayStore

    @Environment(\.dismiss) private var dismiss
    @State private var section: Section
    @State private var connection: ModelConnection?
    @State private var nativeIDs = ""
    @State private var secret = ""
    @State private var filter = ""
    @State private var newModel = ""
    @State private var refreshID: UUID?
    @State private var testingID: UUID?
    @State private var confirmDeleteConnection = false
    @State private var error: String?
    @State private var notice: String?

    init(store: RelayStore, provider: Provider? = nil) {
        self.store = store
        if let provider, provider != .compatible {
            _section = State(initialValue: .native(provider))
        } else if let existing = store.modelCatalog.connections.first {
            _section = State(initialValue: .connection(existing.id))
        } else if provider == .compatible {
            _section = State(initialValue: .connection(UUID()))
        } else {
            _section = State(initialValue: .native(.codex))
        }
    }

    var body: some View {
        DialogFrame(title: "模型配置", symbol: "slider.horizontal.3", width: 760) {
            HStack(spacing: 0) {
                sidebar.frame(width: 213)
                Divider()
                VStack(alignment: .leading, spacing: 14) {
                    switch section {
                    case .native(let provider):
                        nativeEditor(provider)
                    case .connection:
                        if let snapshot = connection {
                            connectionEditor(snapshot)
                        }
                    }
                    if let error {
                        Text(error)
                            .font(.caption)
                            .foregroundStyle(RelayPalette.warning)
                            .textSelection(.enabled)
                    } else if let notice {
                        Text(notice)
                            .font(.caption)
                            .foregroundStyle(RelayPalette.muted)
                    }
                }
                .padding(22)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .background(RelayPalette.paper)
            }
            .frame(height: 478)
        } actions: {
            Button("关闭") { dismiss() }.relayAction().keyboardShortcut(.cancelAction)
            Button("保存配置", action: save)
                .relayAction(prominent: true)
                .disabled(!canSave || refreshID != nil)
        }
        .onAppear { loadEditor() }
        .onChange(of: section) { _, _ in loadEditor() }
        .task(id: refreshID) { await refreshModels() }
        .task(id: testingID) { await testConnection() }
        .confirmationDialog("删除这个 API 接入？", isPresented: $confirmDeleteConnection) {
            Button("删除接入", role: .destructive) { deleteConnection() }
            Button("取消", role: .cancel) {}
        } message: {
            if let connection {
                Text("会删除「\(connection.name)」和它在钥匙串里的密钥。还在用这个接入的分支要先换掉模型。")
            }
        }
    }

    private var canSave: Bool {
        switch section {
        case .native:
            true
        case .connection:
            connection?.name.trimmed.isEmpty == false && connection?.endpoint.trimmed.isEmpty == false
        }
    }

    private var sidebar: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 4) {
                FormLabel("本机会话").padding(.horizontal, 9).padding(.bottom, 4)
                ForEach([Provider.codex, .claude]) { provider in
                    sidebarButton(.native(provider), title: provider.title, symbol: "terminal")
                }

                FormLabel("API 接入").padding(.horizontal, 9).padding(.top, 16).padding(.bottom, 4)
                ForEach(store.modelCatalog.connections) { item in
                    sidebarButton(.connection(item.id), title: item.name, symbol: "network")
                        // 右键复制接入名称和 API 地址（VS Code 设置项复制
                        // 的思路，和模型行复制模型 ID 同一条线）：汇报或
                        // 查文档时写这个接入叫什么、地址是什么，不用点
                        // 进去再对着截断的地址选；密钥不在这里，不会
                        // 被顺手抄走。
                        .contextMenu {
                            Button("复制接入名称") { _ = copyMessageText(item.name) }
                            if !item.endpoint.trimmed.isEmpty {
                                Button("复制 API 地址") { _ = copyMessageText(item.endpoint.trimmed) }
                            }
                        }
                }
                if let connection, store.modelCatalog.connection(connection.id) == nil {
                    sidebarButton(.connection(connection.id), title: "新接入", symbol: "network")
                }
                Button {
                    if let connection, store.modelCatalog.connection(connection.id) == nil { return }
                    section = .connection(UUID())
                } label: {
                    Label("添加 API 接入", systemImage: "plus")
                        .font(.system(size: 12, weight: .medium))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                        .padding(.horizontal, 9)
                        .padding(.vertical, 9)
                }
                .buttonStyle(.plain)
                .disabled(connection.map { store.modelCatalog.connection($0.id) == nil } == true)
            }
            .padding(12)
        }
        .background(RelayPalette.pane)
    }

    private func sidebarButton(_ target: Section, title: String, symbol: String) -> some View {
        Button {
            section = target
        } label: {
            Label(title, systemImage: symbol)
                .font(.system(size: 13, weight: section == target ? .semibold : .regular))
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 9)
                .padding(.vertical, 8)
                .background(section == target ? RelayPalette.slip : .clear, in: RoundedRectangle(cornerRadius: 9))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(title)
        .accessibilityAddTraits(section == target ? .isSelected : [])
    }

    private func nativeEditor(_ provider: Provider) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            Text(provider.title).font(.system(size: 19, weight: .semibold))
            Text("分支可沿用提供方默认模型。每行填一个模型 ID，分支也可以从这里选择。")
                .font(.system(size: 12))
                .foregroundStyle(RelayPalette.muted)
                .fixedSize(horizontal: false, vertical: true)
            FormLabel("可选模型 ID").padding(.top, 8)
            RelayTextArea(text: $nativeIDs, title: "可选模型 ID", minimumHeight: 210)
        }
    }

    private func connectionEditor(_ snapshot: ModelConnection) -> some View {
        let saved = store.modelCatalog.connection(snapshot.id) != nil
        return VStack(alignment: .leading, spacing: 10) {
            FormLabel("接入名称")
            TextField("例如：团队模型网关", text: draftField(\.name))
                .relayInput()
                .accessibilityLabel("接入名称")

            FormLabel("API 地址")
            if saved {
                Text(snapshot.endpoint)
                    .font(.system(size: 12, design: .monospaced))
                    .lineLimit(1)
                    .truncationMode(.middle)
                    .textSelection(.enabled)
                    .help(snapshot.endpoint)
                    // 右键复制 API 地址：地址中间截断显示，拖选容易
                    // 只选到半截，右键整段带走，和侧边栏接入行同一
                    // 口径。
                    .contextMenu {
                        Button("复制 API 地址") { _ = copyMessageText(snapshot.endpoint.trimmed) }
                    }
            } else {
                TextField("https://example.com/v1", text: draftField(\.endpoint))
                    .relayInput()
                    .disabled(refreshID != nil)
                    .accessibilityLabel("API 地址")
            }

            FormLabel("API 密钥")
            SecureField(saved ? "留空时沿用已存密钥" : "按服务要求填写，保存在钥匙串", text: $secret)
                .relayInput()
                .disabled(refreshID != nil)
                .accessibilityLabel("API 密钥")

            HStack {
                FormLabel("模型").accessibilityLabel("启用模型")
                Text("已启用 \(snapshot.enabledModels.count) 个")
                    .font(.caption)
                    .monospacedDigit()
                    .foregroundStyle(RelayPalette.muted)
                Spacer()
                if refreshID != nil || testingID != nil { ProgressView().controlSize(.small) }
                Button("获取模型列表") { refreshID = UUID() }
                    .relayAction()
                    .disabled(snapshot.endpoint.trimmed.isEmpty || refreshID != nil || testingID != nil)
                // 测试连接（VS Code / JetBrains 的 Test Connection 思路）：获取模型列表
                // 只验证 GET /models，真正发一条 ping 才能确认聊天接口、密钥和模型都通；
                // 用第一个已启用的模型测，测完写明模型名和用时。
                Button("测试连接") { testingID = UUID() }
                    .relayAction()
                    .disabled(snapshot.endpoint.trimmed.isEmpty || snapshot.enabledModels.isEmpty
                              || refreshID != nil || testingID != nil)
                    .help("用第一个已启用的模型发一条 ping，确认聊天接口、密钥和模型都通")
            }
            .padding(.top, 3)

            if snapshot.models.isEmpty {
                Text("获取服务返回的模型，或手动添加模型 ID。")
                    .font(.system(size: 12))
                    .foregroundStyle(RelayPalette.muted)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            } else {
                modelList(snapshot)
            }

            HStack {
                TextField("手动添加模型 ID", text: $newModel)
                    .relayInput()
                    .accessibilityLabel("手动添加模型 ID")
                Button("添加模型", action: addModel)
                    .relayAction()
                    .disabled(newModel.trimmed.isEmpty)
            }

            // 删除接入（Linear / VS Code 的设置删除思路）：加进来的接入就该删得掉；
            // 还有分支在用时删不掉，store 会写明是哪些分支。
            if saved {
                Button("删除接入…") { confirmDeleteConnection = true }
                    .buttonStyle(.borderless)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(RelayPalette.warning)
                    .help("删除这个 API 接入，钥匙串里的密钥一起清掉")
                    .accessibilityLabel("删除接入")
            }
        }
    }

    private func modelList(_ snapshot: ModelConnection) -> some View {
        let visible = snapshot.models.filter { filter.trimmed.isEmpty || $0.localizedCaseInsensitiveContains(filter.trimmed) }
        return VStack(alignment: .leading, spacing: 6) {
            if snapshot.models.count > 8 {
                HStack(spacing: 6) {
                    TextField("搜索模型", text: $filter)
                        .relayInput()
                        .accessibilityLabel("搜索模型")
                    // 搜索框清空（和全局搜索、会话选择器同一条线）：模型
                    // 一多搜完一轮想换个词，点一下叉号清空，不用按住
                    // 删除键一个个删；没敲字时不占位。
                    if !filter.isEmpty {
                        Button { filter = "" } label: {
                            Label("清空搜索", systemImage: "xmark.circle.fill").labelStyle(.iconOnly)
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(RelayPalette.muted)
                        .help("清空搜索")
                        .accessibilityLabel("清空搜索")
                    }
                }
            }
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(visible, id: \.self) { model in
                        Toggle(isOn: Binding(
                            get: { connection?.enabledModels.contains(model) == true },
                            set: { setEnabled($0, model: model) }
                        )) {
                            Text(model).font(.system(size: 12, design: .monospaced))
                        }
                        .toggleStyle(.checkbox)
                        .padding(.vertical, 4)
                        .padding(.horizontal, 10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        // 复制模型 ID（VS Code 复制模型标识的思路，和侧边栏
                        // 右键复制模型名同一条线）：配置里对着一长串模型 ID，
                        // 写口令或查文档时右键直接抄，不用在等宽字里逐字选。
                        .contextMenu {
                            Button("复制模型 ID") { _ = copyMessageText(model) }
                        }
                    }
                    if visible.isEmpty {
                        Text("没有匹配的模型")
                            .font(.caption)
                            .foregroundStyle(RelayPalette.muted)
                            .padding(10)
                    }
                }
                .padding(.vertical, 4)
            }
            .frame(minHeight: 62, maxHeight: .infinity)
            .background(RelayPalette.pane, in: RoundedRectangle(cornerRadius: 9))
        }
    }

    private func draftField(_ field: WritableKeyPath<ModelConnection, String>) -> Binding<String> {
        Binding(get: { connection?[keyPath: field] ?? "" }, set: { connection?[keyPath: field] = $0 })
    }

    private func loadEditor() {
        secret = ""
        filter = ""
        newModel = ""
        refreshID = nil
        error = nil
        notice = nil
        switch section {
        case .native(let provider):
            connection = nil
            nativeIDs = store.modelCatalog.models(for: provider).joined(separator: "\n")
        case .connection(let id):
            connection = store.modelCatalog.connection(id) ?? ModelConnection(id: id)
        }
    }

    private func addModel() {
        let model = newModel.trimmed
        guard !model.isEmpty else { return }
        connection?.manualModels.append(model)
        setEnabled(true, model: model)
        newModel = ""
        filter = ""
    }

    private func setEnabled(_ enabled: Bool, model: String) {
        guard var current = connection else { return }
        if enabled, !current.enabledModels.contains(model) { current.enabledModels.append(model) }
        if !enabled { current.enabledModels.removeAll { $0 == model } }
        connection = current
    }

    private func refreshModels() async {
        guard let task = refreshID, let snapshot = connection else { return }
        let key = secret
        error = nil
        notice = nil
        defer { if refreshID == task { refreshID = nil } }
        do {
            let discovered = try await CompatibleAdapter.models(for: snapshot, keyOverride: key)
            guard !Task.isCancelled, refreshID == task else { return }
            connection?.discoveredModels = discovered
            notice = discovered.isEmpty ? "服务返回了空列表。可以手动添加模型 ID。" : "已获取 \(discovered.count) 个模型。"
        } catch {
            guard !Task.isCancelled, refreshID == task else { return }
            self.error = error.localizedDescription
        }
    }

    private func testConnection() async {
        guard let task = testingID, let snapshot = connection else { return }
        let key = secret
        let model = snapshot.enabledModels.first ?? ""
        error = nil
        notice = nil
        defer { if testingID == task { testingID = nil } }
        guard !model.isEmpty else { return }
        do {
            let result = try await CompatibleAdapter.testConnection(for: snapshot, keyOverride: key, model: model)
            guard !Task.isCancelled, testingID == task else { return }
            notice = ConnectionTest.summary(result)
        } catch {
            guard !Task.isCancelled, testingID == task else { return }
            self.error = error.localizedDescription
        }
    }

    private func save() {
        error = nil
        notice = nil
        do {
            switch section {
            case .native(let provider):
                try store.saveNativeModels(nativeIDs.components(separatedBy: .newlines), for: provider)
            case .connection(let id):
                guard let connection else { return }
                try store.saveConnection(connection, key: secret)
                self.connection = store.modelCatalog.connection(id)
                secret = ""
            }
            notice = "模型配置已保存。"
        } catch {
            self.error = error.localizedDescription
        }
    }

    private func deleteConnection() {
        guard let connection else { return }
        error = nil
        notice = nil
        do {
            try store.deleteConnection(connection.id)
            // 删完切到剩下的第一个接入，没有就回本机会话；section 一变 loadEditor 重读。
            if let next = store.modelCatalog.connections.first {
                section = .connection(next.id)
            } else {
                section = .native(.codex)
            }
        } catch {
            self.error = error.localizedDescription
        }
    }
}
