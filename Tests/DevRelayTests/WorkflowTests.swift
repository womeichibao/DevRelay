import Foundation

@main
@MainActor
struct WorkflowTests {
    static func main() async throws {
        let tests = Self()
        try await tests.routesApprovedTaskAndResult()
        try await tests.sendsRequirementToBusinessAndArchivesIt()
        try await tests.requiresExplicitReviewAfterAnUncertainSend()
        try await tests.recoversUnfinishedCardWithoutSendingAgain()
        try await tests.usesTheEnabledModelCatalog()
        try tests.migratesExistingModelsAndRolePrompts()
        try await tests.mentionsCreateCardsBeforeSending()
        try await tests.usesTheProjectDirectoryAndQuickModel()
        try await tests.sendsAttachmentFromItsLocalSnapshot()
        try await tests.attachesFilesToAMentionUntilApproval()
        try tests.rendersMarkdownFromConversationHistory()
        try await tests.userMessageAppearsBeforeReply()
        try await tests.mentionsAskAIBeforeCreatingCards()
        try await tests.activityIsStoredWithReply()
        try await tests.mentionsAskAIForEveryRole()
        try tests.toolActivityFromRealCalls()
        try await tests.streamingShowsPartialTextAndCancelKeepsIt()
        try tests.localUserMessageAppearsOnceAfterHistoryMerge()
        try tests.scrollStaysPutWhenScrolledUp()
        print("工作流、模型、项目设置、附件与 Markdown 19 项检查通过。")
    }

    func routesApprovedTaskAndResult() async throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let calls = Calls()
        let store = RelayStore(dataURL: storage) { role, _, prompt, _, _ in
            await calls.record(role.kind, prompt)
            if role.kind == .business && prompt.contains("分派开发") {
                let id = try require(prompt.split(separator: "\n")
                    .first { $0.hasSuffix("：开发") }?.split(separator: " ").last?.split(separator: "：").first)
                return AgentReply(text: """
                    开发任务已拟好。
                    <relay_tasks>
                    [{"target":"\(id)","title":"落地登录","brief":"实现登录表单","acceptance":"支持键盘提交"}]
                    </relay_tasks>
                    """)
            }
            return AgentReply(text: role.kind == .developer ? "已实现，交互检查通过。" : "已核对。")
        }

        store.addProject(name: "样本项目", directory: directory.path)
        store.send("分派开发")
        try await waitForTurns(store)
        let task = try require(store.project?.cards.first)
        try check(task.status == .pending)
        try check(await calls.kinds == [.business])

        store.confirmCard(task.id)
        store.confirmCard(task.id)
        try await waitForTurns(store)
        try check(store.project?.cards.first?.status == .sent)
        let result = try require(store.project?.cards.last)
        try check(result.kind == .result)
        try check(result.status == .pending)
        try check(result.brief == "已实现，交互检查通过。")
        try check(await calls.kinds == [.business, .developer])

        store.confirmCard(result.id)
        try await waitForTurns(store)
        try check(store.project?.cards.first?.status == .returned)
        try check(store.project?.cards.last?.status == .sent)
        try check(await calls.kinds == [.business, .developer, .business])

        let reopened = RelayStore(dataURL: storage)
        try check(reopened.project?.cards.first?.status == .returned)
    }

    func sendsRequirementToBusinessAndArchivesIt() async throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let calls = Calls()
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { role, _, prompt, _, _ in
            await calls.record(role.kind, prompt)
            return AgentReply(text: "已合并 PRD。")
        }
        store.addProject(name: "样本项目", directory: directory.path)
        store.addRole(kind: .requirement, name: "登录改造")
        let requirement = try require(store.role)
        let business = try require(store.project?.business)
        let developer = try require(store.project?.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: requirement.id, target: developer.id, title: "合并需求", brief: "docs/login.md", kind: .requirements))
        try check(store.project?.cards.isEmpty == true)
        store.saveCard(RelayCard(source: requirement.id, target: business.id, title: "合并需求", brief: "docs/login.md", kind: .requirements))
        let card = try require(store.project?.cards.first)
        try check(await calls.kinds.isEmpty)
        store.confirmCard(card.id)
        try await waitForTurns(store)
        try check(store.project?.cards.first?.status == .returned)
        try check(await calls.kinds == [.business])
        store.archiveRole(requirement.id)
        try check(store.role?.archived == true)
        try check(store.project?.cards.first?.detail == "已合并 PRD。")
    }

    func requiresExplicitReviewAfterAnUncertainSend() async throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let calls = Calls()
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { role, _, prompt, _, _ in
            await calls.record(role.kind, prompt)
            throw PartiallySent(message: "连接在确认前中断", sessionID: "native-session")
        }
        store.addProject(name: "样本项目", directory: directory.path)
        let project = try require(store.project)
        let source = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        store.saveCard(RelayCard(source: source.id, target: developer.id, title: "开发", brief: "执行开发任务"))
        let card = try require(store.project?.cards.first)
        store.confirmCard(card.id)
        try await waitForTurns(store)
        try check(store.project?.cards.first?.status == .uncertain)
        try check(store.project?.role(developer.id)?.sessionID == "native-session")
        store.confirmCard(card.id)
        try check(await calls.kinds == [.developer])
        store.resolveUncertainCard(card.id, delivered: false)
        try check(store.project?.cards.first?.status == .pending)
        try check(await calls.kinds == [.developer])
    }

    func recoversUnfinishedCardWithoutSendingAgain() async throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        var project = RelayProject(name: "样本项目", directory: directory.path)
        let business = try require(project.business)
        let developer = try require(project.roles.first { $0.kind == .developer })
        let card = RelayCard(source: business.id, target: developer.id, title: "开发", brief: "执行开发任务", status: .sending)
        project.cards = [card]
        try JSONEncoder().encode(RelayData(projects: [project], lastProject: project.id)).write(to: storage)

        let calls = Calls()
        let reopened = RelayStore(dataURL: storage) { role, _, prompt, _, _ in
            await calls.record(role.kind, prompt)
            return AgentReply(text: "测试不应发送。")
        }
        try check(reopened.project?.cards.first?.status == .uncertain)
        reopened.confirmCard(card.id)
        try check(await calls.kinds.isEmpty)
    }

    func usesTheEnabledModelCatalog() async throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let calls = ModelCalls()
        let store = RelayStore(dataURL: storage) { role, _, prompt, _, _ in
            await calls.record(role, prompt: prompt)
            return AgentReply(text: "收到。")
        }
        var connection = ModelConnection(
            name: "测试网关", endpoint: "http://127.0.0.1:8081/v1",
            discoveredModels: ["model-a", "model-b", "model-c"], enabledModels: ["model-a", "model-b"]
        )
        try store.saveConnection(connection, key: "")
        store.addProject(name: "样本项目", directory: directory.path)
        var business = try require(store.role)
        var developer = try require(store.project?.roles.first { $0.kind == .developer })
        for var role in [business, developer] {
            role.provider = .compatible
            role.modelConnectionID = connection.id
            role.model = role.kind == .business ? "model-a" : "model-b"
            try check(store.saveRole(role))
        }
        business = try require(store.project?.role(business.id))
        developer = try require(store.project?.role(developer.id))
        store.send("梳理本期需求")
        try await waitForTurns(store)
        let request = try require(await calls.requests.first)
        try check(request.role.model == "model-a")
        try check(request.role.endpoint == connection.endpoint)
        try check(request.role.modelConnectionID == connection.id)
        try check(request.prompt.contains("只修改主 PRD 和业务文档"))
        try check(request.prompt.contains(".devrelay/"))
        try check(store.role?.endpoint.isEmpty == true)

        let card = RelayCard(source: business.id, target: developer.id, title: "实现", brief: "实施已确认任务")
        store.saveCard(card)
        connection.enabledModels = ["model-a"]
        try store.saveConnection(connection, key: "")
        store.confirmCard(card.id)
        try check(store.project?.cards.first?.status == .pending)
        try check(store.errorMessage?.contains("已停用") == true)
        try check(await calls.requests.count == 1)
        store.errorMessage = nil
        connection.enabledModels.append("model-b")
        try store.saveConnection(connection, key: "")
        store.confirmCard(card.id)
        try await waitForTurns(store)
        let delivery = try require(await calls.requests.last)
        try check(delivery.role.model == "model-b")
        try check(delivery.role.modelConnectionID == connection.id)
        try check(delivery.prompt.contains("维护开发文档"))

        let reopened = RelayStore(dataURL: storage)
        try check(reopened.modelCatalog.connection(connection.id)?.enabledModels == ["model-a", "model-b"])
        try check(reopened.project?.role(business.id)?.messages.count == 2)
        try check(reopened.project?.role(developer.id)?.messages.count == 2)
    }

    func migratesExistingModelsAndRolePrompts() throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        var project = RelayProject(name: "旧项目", directory: directory.path)
        var business = try require(project.business)
        business.instructions = RoleKind.business.legacyInstructions
        business.provider = .compatible
        business.endpoint = "http://localhost:8080/v1"
        business.model = "legacy-model"
        business.messages = [RelayMessage(isUser: true, text: "保留当前对话")]
        business.conversationArchives = ["compatible:\(business.endpoint)|older-model": [
            RelayMessage(isUser: false, text: "保留旧对话")
        ]]
        var developer = try require(project.roles.first { $0.kind == .developer })
        developer.instructions = "项目自定义开发规范"
        developer.model = "native-model"
        project.roles = [business, developer]
        try JSONEncoder().encode(RelayData(projects: [project], lastProject: project.id)).write(to: storage)

        let store = RelayStore(dataURL: storage)
        let migrated = try require(store.project?.business)
        var connection = try require(store.modelCatalog.connection(migrated.modelConnectionID))
        try check(connection.id == business.id)
        try check(connection.endpoint == business.endpoint)
        try check(connection.enabledModels == ["legacy-model"])
        try check(migrated.instructions == RoleKind.business.instructions)
        try check(migrated.messages.first?.text == "保留当前对话")
        try check(store.project?.role(developer.id)?.instructions == developer.instructions)
        try check(store.modelCatalog.models(for: .codex) == ["native-model"])

        connection.enabledModels.append("older-model")
        try store.saveConnection(connection, key: "")
        var role = migrated
        role.model = "older-model"
        try check(store.saveRole(role))
        try check(store.role?.messages.first?.text == "保留旧对话")
        role.model = "legacy-model"
        try check(store.saveRole(role))
        try check(store.role?.messages.first?.text == "保留当前对话")
    }

    func mentionsCreateCardsBeforeSending() async throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let calls = Calls()
        let store = RelayStore(dataURL: storage) { role, _, prompt, _, _ in
            await calls.record(role.kind, prompt)
            // 开发角色的 @提及也先由当前 AI 理解请求，再用 <relay_tasks> 生成待确认卡。
            try check(prompt.contains("交接意向"))
            guard prompt.contains("核对退款规则") else {
                return AgentReply(text: "请补充要交给所提及会话的内容。")
            }
            let fixerID = try require(prompt.split(separator: "\n")
                .first { $0.hasSuffix("：改 Bug") }?.split(separator: " ").last?.split(separator: "：").first)
            let testerID = try require(prompt.split(separator: "\n")
                .first { $0.hasSuffix("：测试") }?.split(separator: " ").last?.split(separator: "：").first)
            return AgentReply(text: """
                已确认要核对退款规则。
                <relay_tasks>
                [{"target":"\(fixerID)","title":"核对退款规则","brief":"核对退款规则","acceptance":""},
                 {"target":"\(testerID)","title":"核对退款规则","brief":"核对退款规则","acceptance":""}]
                </relay_tasks>
                """)
        }
        store.addProject(name: "示例", directory: directory.path)
        let source = try require(store.project?.roles.first { $0.kind == .developer })
        store.addRole(kind: .fixer, name: "改 Bug")
        store.selectRole(source.id)
        let project = try require(store.project)
        let recipients = ConversationMentions.eligible(in: project, excluding: source.id)
        let partial = "🧪请 @改 B"
        let query = try require(ConversationMentions.query(
            in: partial, at: NSRange(location: partial.utf16.count, length: 0), recipients: recipients
        ))
        try check(query.recipients.map(\.name) == ["改 Bug"])
        try check(query.range.location == "🧪请 ".utf16.count)
        try check(ConversationMentions.handoff(in: "team@开发.example", recipients: recipients).targetIDs.isEmpty)
        try check(store.send("@测试"))
        try await waitForTurns(store)
        try check(store.project?.cards.isEmpty == true)
        try check(await calls.kinds == [.developer])
        store.errorMessage = nil

        try check(store.send("@改 Bug @测试 @测试：核对退款规则"))
        // @提及没有直接建卡，而是先走了一轮开发角色的 AI。
        try check(store.project?.cards.isEmpty == true)
        try await waitForTurns(store)
        let cards = try require(store.project?.cards)
        try check(cards.count == 2)
        try check(cards.allSatisfy { $0.source == source.id && $0.status == .pending && $0.brief == "核对退款规则" })
        try check(await calls.kinds == [.developer, .developer])
        try check(store.role?.messages.last?.text == "已确认要核对退款规则。")
        try check(store.role?.messages.count == 4)

        try store.saveNativeModels(["native-model"], for: .codex)
        store.switchModel(ModelSelection(model: "native-model"), for: source.id)
        try check(store.role?.messages.count == 4)
        let reopened = RelayStore(dataURL: storage) { role, _, prompt, _, _ in
            await calls.record(role.kind, prompt)
            return AgentReply(text: "已核对。")
        }
        reopened.confirmCard(cards[0].id)
        try await waitForTurns(reopened)
        try check(await calls.kinds == [.developer, .developer, .fixer])
        try check(reopened.project?.cards.first?.status == .sent)
    }

    func usesTheProjectDirectoryAndQuickModel() async throws {
        let directory = try fixture()
        let nextDirectory = directory.appending(path: "next")
        try FileManager.default.createDirectory(at: nextDirectory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let file = directory.appending(path: "local.json")
        let initial = RelayStore(dataURL: file)
        initial.addProject(name: "项目", directory: directory.path)
        let project = try require(initial.project)
        var legacy = try require(JSONSerialization.jsonObject(with: Data(contentsOf: file)) as? [String: Any])
        var projects = try require(legacy["projects"] as? [[String: Any]])
        var roles = try require(projects[0]["roles"] as? [[String: Any]])
        roles[0]["workspace"] = "/legacy/role-only-directory"
        projects[0]["roles"] = roles
        legacy["projects"] = projects
        try JSONSerialization.data(withJSONObject: legacy).write(to: file)

        let calls = ModelCalls()
        let store = RelayStore(dataURL: file) { role, cwd, prompt, _, _ in
            await calls.record(role, directory: cwd, prompt: prompt)
            return AgentReply(text: "已核对。")
        }
        let source = try require(store.role)
        try store.saveNativeModels(["second-model"], for: .codex)
        store.switchModel(ModelSelection(model: "second-model"), for: source.id)
        try check(store.role?.model == "second-model")
        try check(store.send("核对原目录"))
        try await waitForTurns(store)
        try check(await calls.requests.first?.directory == project.directory)
        try check(store.saveProject(project.id, name: project.name, directory: nextDirectory.path))
        try check(store.send("核对新目录"))
        try await waitForTurns(store)
        let request = try require(await calls.requests.last)
        try check(request.directory == nextDirectory.resolvingSymlinksInPath().path)
        try check(request.role.model == "second-model")
        try check(request.prompt.contains("工作目录：\(request.directory)"))
        try check(store.role?.messages.count == 4)
    }

    func sendsAttachmentFromItsLocalSnapshot() async throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let file = directory.appending(path: "workspace.json")
        let original = directory.appending(path: "退款规则.txt")
        try Data("结账后十分钟内可取消".utf8).write(to: original)
        let calls = AttachmentCalls()
        let store = RelayStore(dataURL: file) { _, _, prompt, files, _ in
            try await calls.record(prompt, files: files)
            if await calls.requests.count == 1 { throw RelayError("接入暂时失败。") }
            return AgentReply(text: "已读取退款规则。")
        }
        store.addProject(name: "附件样本", directory: directory.path)
        let role = try require(store.role)
        try store.addAttachment(to: role.id) { try AttachmentDraft(file: original) }
        try FileManager.default.removeItem(at: original)
        try check(store.send(""))
        try await waitForTurns(store)
        try check(store.attachmentDrafts[role.id]?.count == 1)
        // 用户消息发送后立即写入，AI 失败时也保留；只有 AI 回复尚未追加。
        try check(store.role?.messages.count == 1)
        try check(store.role?.messages.first?.isUser == true)

        try check(store.send(""))
        try await waitForTurns(store)
        let request = try require(await calls.requests.last)
        try check(request.prompt.contains("请查看附件。") && request.prompt.contains("退款规则.txt"))
        try check(request.contents == ["结账后十分钟内可取消"])
        try check(store.attachmentDrafts[role.id]?.isEmpty == true)
        try check(store.role?.messages.count == 3)

        let reopened = RelayStore(dataURL: file)
        let attachment = try require(reopened.role?.messages.first?.attachments?.first)
        let saved = try require(reopened.attachmentURL(attachment))
        try check(try String(contentsOf: saved, encoding: .utf8) == request.contents.first)
    }

    func attachesFilesToAMentionUntilApproval() async throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let file = directory.appending(path: "workspace.json")
        let calls = Calls()
        let store = RelayStore(dataURL: file) { role, _, prompt, _, _ in
            await calls.record(role.kind, prompt)
            // 开发角色的 @提及也先由当前 AI 理解请求，再用 <relay_tasks> 生成待确认卡。
            try check(prompt.contains("交接意向"))
            let testerID = try require(prompt.split(separator: "\n")
                .first { $0.hasSuffix("：测试") }?.split(separator: " ").last?.split(separator: "：").first)
            let businessID = try require(prompt.split(separator: "\n")
                .first { $0.hasSuffix("：主业务") }?.split(separator: " ").last?.split(separator: "：").first)
            return AgentReply(text: """
                已按附件整理交接。
                <relay_tasks>
                [{"target":"\(testerID)","title":"核对附件","brief":"按验收.md 核对","acceptance":"验收通过"},
                 {"target":"\(businessID)","title":"核对附件","brief":"按验收.md 核对","acceptance":"验收通过"}]
                </relay_tasks>
                """)
        }
        store.addProject(name: "交接附件样本", directory: directory.path)
        // 附件随 AI 生成的卡带上，卡仍需确认后才发送。
        let role = try require(store.project?.roles.first { $0.kind == .developer })
        store.selectRole(role.id)
        try store.addAttachment(to: role.id) { try AttachmentDraft(name: "验收.md", data: Data("验收条件".utf8)) }
        try check(store.send("@测试 @主业务"))
        // @提及没有直接建卡，而是先走了一轮开发角色的 AI。
        try check(store.project?.cards.isEmpty == true)
        try await waitForTurns(store)
        try check(await calls.kinds == [.developer])
        let cards = try require(store.project?.cards)
        try check(cards.count == 2 && cards.allSatisfy { $0.status == .pending && $0.attachments?.count == 1 })
        try check(store.role?.messages.first(where: \.isUser)?.attachments?.first?.name == "验收.md")

        let attachmentCalls = AttachmentCalls()
        let reopened = RelayStore(dataURL: file) { _, _, prompt, files, _ in
            try await attachmentCalls.record(prompt, files: files)
            return AgentReply(text: "附件确认有效。")
        }
        try check(await attachmentCalls.requests.isEmpty)
        reopened.confirmCard(cards[0].id)
        try await waitForTurns(reopened)
        try check(await attachmentCalls.requests.first?.contents == ["验收条件"])
        try check(reopened.project?.role(cards[0].target)?.messages.first?.attachments?.first?.name == "验收.md")
        try check(reopened.project?.cards.dropFirst().first?.status == .pending)
    }

    func rendersMarkdownFromConversationHistory() throws {
        let source = """
        # 验收记录

        第一行
        第二行含 **重点** 和 [参考](https://example.com)。

        3. 运行测试
           - [x] 登录
           - [ ] 退款

        > 查看运行记录

        ```swift
        print("完成")
        ```

        | 分支 | 结果 |
        | :--- | ---: |
        | 测试 | `42` |
        """
        let message = RelayMessage(isUser: false, text: source)
        let saved = try JSONEncoder().encode(message)
        let restored = try JSONDecoder().decode(RelayMessage.self, from: saved)
        let blocks = MessageMarkdown.parse(restored.text)
        try check(blocks.count == 6)
        try check(blocks[0].kind == .header(level: 1) && String(blocks[0].text.characters) == "验收记录")
        try check(String(blocks[1].text.characters).hasPrefix("第一行\n第二行"))
        try check(blocks[1].text.runs.contains { $0.inlinePresentationIntent?.contains(.stronglyEmphasized) == true })
        try check(blocks[1].text.runs.contains { $0.link?.host == "example.com" })
        let firstItem = try require(blocks[2].children.first)
        try check(firstItem.kind == .listItem(ordinal: 3))
        try check(firstItem.children.last?.children.map(\.taskCompleted) == [true, false])
        try check(blocks[3].kind == .blockQuote)
        try check(blocks[4].kind == .codeBlock(languageHint: "swift"))
        try check(String(blocks[4].text.characters) == "print(\"完成\")\n")
        try check(blocks[5].children.map { $0.children.count } == [2, 2])
        try check(MessageMarkdown.webLink(URL(string: "file:///tmp/附件")!) == nil)
    }

    func userMessageAppearsBeforeReply() async throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, _ in
            AgentReply(text: "已核对。")
        }
        store.addProject(name: "示例", directory: directory.path)
        try check(store.send("先显示这条"))
        // 发送后、AI 回完前，用户消息已在对话里。
        try check(store.role?.messages.count == 1)
        try check(store.role?.messages.first?.isUser == true)
        try check(store.role?.messages.first?.text == "先显示这条")
        try await waitForTurns(store)
        try check(store.role?.messages.count == 2)
        try check(store.role?.messages.last?.isUser == false)
        try check(store.role?.messages.last?.text == "已核对。")
    }

    func mentionsAskAIBeforeCreatingCards() async throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let calls = Calls()
        let store = RelayStore(dataURL: storage) { role, _, prompt, _, _ in
            await calls.record(role.kind, prompt)
            try check(prompt.contains("第一阶段"))
            try check(prompt.contains("交接意向"))
            let id = try require(prompt.split(separator: "\n")
                .first { $0.hasSuffix("：开发") }?.split(separator: " ").last?.split(separator: "：").first)
            return AgentReply(text: """
                第一阶段是登录改造，已查 PRD。
                <relay_tasks>
                [{"target":"\(id)","title":"实施 PRD 第一阶段：登录","brief":"按 PRD 第一阶段实施登录表单，支持键盘提交","acceptance":"支持键盘提交"}]
                </relay_tasks>
                """)
        }
        store.addProject(name: "示例", directory: directory.path)
        let role = try require(store.role)
        try store.addAttachment(to: role.id) { try AttachmentDraft(name: "验收.md", data: Data("验收条件".utf8)) }
        try check(store.send("第一阶段发送给@开发"))
        // @提及没有直接建卡，而是先走了一轮主业务 AI。
        try check(store.project?.cards.isEmpty == true)
        try await waitForTurns(store)
        try check(await calls.kinds == [.business])
        let card = try require(store.project?.cards.first)
        try check(store.project?.cards.count == 1)
        try check(card.status == .pending)
        try check(card.title == "实施 PRD 第一阶段：登录")
        try check(card.brief == "按 PRD 第一阶段实施登录表单，支持键盘提交")
        try check(card.acceptance == "支持键盘提交")
        try check(card.attachments?.first?.name == "验收.md")
        try check(store.role?.messages.last?.text == "第一阶段是登录改造，已查 PRD。")
    }

    func activityIsStoredWithReply() async throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let storage = directory.appending(path: "local.json")
        let store = RelayStore(dataURL: storage) { _, _, _, _, _ in
            AgentReply(text: "已完成。", activity: ["思考：先看 PRD", "执行命令：npm test"])
        }
        store.addProject(name: "示例", directory: directory.path)
        try check(store.send("做完发我"))
        try await waitForTurns(store)
        try check(store.role?.messages.count == 2)
        try check(store.role?.messages.last?.activity == ["思考：先看 PRD", "执行命令：npm test"])
        let reopened = RelayStore(dataURL: storage)
        try check(reopened.role?.messages.last?.activity == ["思考：先看 PRD", "执行命令：npm test"])
    }

    func mentionsAskAIForEveryRole() async throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let calls = Calls()
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { role, _, prompt, _, _ in
            await calls.record(role.kind, prompt)
            // 测试角色的 @提及也先由当前 AI 理解请求，再用 <relay_tasks> 生成待确认卡。
            try check(prompt.contains("交接意向"))
            let developerID = try require(prompt.split(separator: "\n")
                .first { $0.hasSuffix("：开发") }?.split(separator: " ").last?.split(separator: "：").first)
            return AgentReply(text: """
                已查到登录模块的回归范围。
                <relay_tasks>
                [{"target":"\(developerID)","title":"回归登录模块","brief":"按回归范围验证登录模块","acceptance":"登录回归通过"}]
                </relay_tasks>
                """)
        }
        store.addProject(name: "示例", directory: directory.path)
        let tester = try require(store.project?.roles.first { $0.kind == .tester })
        store.selectRole(tester.id)
        try check(store.send("登录回归发给@开发"))
        try check(store.project?.cards.isEmpty == true)
        try await waitForTurns(store)
        try check(await calls.kinds == [.tester])
        let card = try require(store.project?.cards.first)
        try check(card.status == .pending)
        try check(card.title == "回归登录模块")
        try check(card.brief == "按回归范围验证登录模块")
        try check(card.acceptance == "登录回归通过")
    }

    func toolActivityFromRealCalls() throws {
        // Claude：stream-json 里 assistant 事件的 tool_use 是真实工具调用。
        let claude = """
            {"type":"system","subtype":"init","session_id":"00000000-0000-0000-0000-000000000000"}
            {"type":"assistant","message":{"id":"msg-1","content":[{"type":"text","text":"先看登录代码。"},{"type":"tool_use","id":"toolu-1","name":"Read","input":{"file_path":"src/login.ts"}}]}}
            {"type":"assistant","message":{"id":"msg-1","content":[{"type":"text","text":"先看登录代码，再跑测试。"},{"type":"tool_use","id":"toolu-1","name":"Read","input":{"file_path":"src/login.ts"}},{"type":"tool_use","id":"toolu-2","name":"Bash","input":{"command":"npm test"}}]}}
            {"type":"assistant","message":{"id":"msg-2","content":[{"type":"text","text":"测试通过。"}]}}
            {"type":"result","result":"测试通过。","session_id":"00000000-0000-0000-0000-000000000000"}
            """.data(using: .utf8) ?? Data()
        try check(ClaudeAdapter.toolActivity(from: claude) == ["调用工具：Read", "调用工具：Bash"])
        try check(ClaudeAdapter.streamEvents(from: claude).text == "先看登录代码，再跑测试。\n\n测试通过。")
        try check(ClaudeAdapter.toolActivity(from: Data("{\"type\":\"result\",\"result\":\"ok\"}\n".utf8)).isEmpty)

        // 自配模型：SSE 事件里 delta.tool_calls 是真实工具调用；没有工具调用时不编造。
        let first = CompatibleAdapter.parseSSELine("data: {\"choices\":[{\"delta\":{\"tool_calls\":[{\"index\":0,\"id\":\"call-1\",\"function\":{\"name\":\"get_weather\",\"arguments\":\"\"}}]}}]}")
        try check(first.toolCall?.name == "get_weather")
        try check(first.content == nil)
        let second = CompatibleAdapter.parseSSELine("data: {\"choices\":[{\"delta\":{\"content\":\"今天晴。\"},\"finish_reason\":\"stop\"}]}")
        try check(second.content == "今天晴。")
        try check(second.done)
        try check(CompatibleAdapter.parseSSELine("data: [DONE]").done)
        try check(CompatibleAdapter.parseSSELine(": ping").content == nil)
        let fallback = CompatibleAdapter.parseSSELine("data: {\"choices\":[{\"message\":{\"content\":\"完整回复\"}}]}")
        try check(fallback.completion == "完整回复")
    }

    func streamingShowsPartialTextAndCancelKeepsIt() async throws {
        let directory = try fixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let attempts = Attempts()
        let store = RelayStore(dataURL: directory.appending(path: "local.json")) { _, _, _, _, context in
            if await attempts.next() > 1 { return AgentReply(text: "第二条已收到。") }
            // 模拟流式：先上报一部分，再等中止。
            context.progress(AgentProgress(text: "部分回复", activity: ["思考：先看 PRD"]))
            for _ in 0..<200 {
                if context.cancellation.isCancelled { throw CancellationError() }
                try await Task.sleep(for: .milliseconds(10))
            }
            return AgentReply(text: "完整回复")
        }
        store.addProject(name: "示例", directory: directory.path)
        let role = try require(store.role)
        try check(store.send("慢慢写"))
        // 等流式进度落到主线程，再中止。
        for _ in 0..<100 {
            if store.streamingText[role.id] == "部分回复" { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        try check(store.streamingText[role.id] == "部分回复")
        try check(store.turnActivity[role.id] == ["思考：先看 PRD"])
        try check(store.isRunning(role.id))
        store.cancelTurn(for: role.id)
        try await waitForTurns(store)
        try check(!store.isRunning(role.id))
        try check(store.streamingText[role.id] == nil)
        // 中止后保留已流出的部分文本和用户消息，状态恢复为可继续发送。
        try check(store.role?.messages.count == 2)
        try check(store.role?.messages.first?.isUser == true)
        try check(store.role?.messages.last?.text == "部分回复")
        try check(store.role?.messages.last?.activity == ["思考：先看 PRD"])
        try check(store.send("再发一条"))
        try await waitForTurns(store)
        try check(store.role?.messages.count == 4)
        try check(store.role?.messages.last?.text == "第二条已收到。")
    }

    func localUserMessageAppearsOnceAfterHistoryMerge() throws {
        let firstUser = RelayMessage(isUser: true, text: "你好")
        let firstReply = RelayMessage(isUser: false, text: "已核对")
        let secondUser = RelayMessage(isUser: true, text: "第二条")
        // 原生历史已有第一轮，本地刚发的第二条尚未写入原生历史：合并后只出现一次。
        let merged = ConversationMerge.merge(
            local: [firstUser, firstReply, secondUser],
            remote: [firstUser, firstReply], displayText: \.text)
        try check(merged.count == 3)
        try check(merged.map(\.text) == ["你好", "已核对", "第二条"])
        try check(merged.filter { $0.text == "第二条" }.count == 1)

        // 两次相同的提问：按文本+下一条回复匹配，不会错位或重复。
        let repeated = ConversationMerge.merge(
            local: [RelayMessage(isUser: true, text: "重复"), RelayMessage(isUser: false, text: "答一"),
                    RelayMessage(isUser: true, text: "重复"), RelayMessage(isUser: false, text: "答二")],
            remote: [RelayMessage(isUser: true, text: "重复"), RelayMessage(isUser: false, text: "答一"),
                     RelayMessage(isUser: true, text: "重复"), RelayMessage(isUser: false, text: "答二")],
            displayText: \.text)
        try check(repeated.count == 4)
        try check(repeated.map(\.text) == ["重复", "答一", "重复", "答二"])

        // 原生历史为空时直接用本地记录。
        try check(ConversationMerge.merge(local: [firstUser], remote: [], displayText: \.text).count == 1)
    }

    func scrollStaysPutWhenScrolledUp() throws {
        // 内容底端在可视区域内或刚超出一点时可以自动滚到底；已上翻很远时不能自动滚。
        try check(ConversationScroll.isNearBottom(endMaxY: 700, viewportHeight: 700))
        try check(ConversationScroll.isNearBottom(endMaxY: 800, viewportHeight: 700))
        try check(!ConversationScroll.isNearBottom(endMaxY: 1200, viewportHeight: 700))
        try check(ConversationScroll.isNearBottom(endMaxY: 820, viewportHeight: 700, threshold: 120))
        try check(!ConversationScroll.isNearBottom(endMaxY: 821, viewportHeight: 700, threshold: 120))
    }

    private func fixture() throws -> URL {
        let folder = FileManager.default.temporaryDirectory.appending(path: "devrelay-test-" + UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder
    }

    private func waitForTurns(_ store: RelayStore) async throws {
        for _ in 0..<200 {
            if store.project?.roles.contains(where: { store.isRunning($0.id) }) == false { return }
            try await Task.sleep(for: .milliseconds(10))
        }
        throw RelayError("等待测试轮次完成超时。")
    }
}

private actor Attempts {
    private(set) var count = 0

    func next() -> Int {
        count += 1
        return count
    }
}

private actor AttachmentCalls {
    struct Request: Sendable {
        let prompt: String
        let contents: [String]
    }

    private(set) var requests: [Request] = []

    func record(_ prompt: String, files: [RelayInputFile]) throws {
        requests.append(Request(prompt: prompt, contents: try files.map { try $0.text() }))
    }
}

private actor ModelCalls {
    struct Request: Sendable {
        let role: RelayRole
        let directory: String
        let prompt: String
    }

    private(set) var requests: [Request] = []

    func record(_ role: RelayRole, directory: String = "", prompt: String) {
        requests.append(Request(role: role, directory: directory, prompt: prompt))
    }
}

private actor Calls {
    private(set) var kinds: [RoleKind] = []

    func record(_ kind: RoleKind, _ prompt: String) {
        if !prompt.isEmpty { kinds.append(kind) }
    }
}

private func require<T>(_ value: T?, line: Int = #line) throws -> T {
    guard let value else { throw RelayError("第 \(line) 行缺少预期数据。") }
    return value
}

private func check(_ condition: Bool, line: Int = #line) throws {
    guard condition else { throw RelayError("第 \(line) 行检查失败。") }
}
