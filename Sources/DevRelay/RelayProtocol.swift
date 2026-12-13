import Foundation

private struct TaskProposal: Decodable {
    var target: String
    var title: String
    var brief: String
    var acceptance: String?
}

enum RelayProtocol {
    static func prompt(for role: RelayRole, project: RelayProject, message: String, attachmentNotes: String = "",
                       handoffTargets: [RelayRole] = []) -> String {
        let recipients = project.roles.filter { !$0.archived && $0.id != role.id }
        let directory = role.provider == .compatible ? "" : "\n工作目录：\(project.directory)"
        let roleList = recipients.map { "- \($0.id.uuidString)：\($0.name)" }.joined(separator: "\n")
        let taskRules: String
        // 主业务/子需求本来就能生成任务卡；其他角色在 @提及交接时也要先理解请求再用
        // <relay_tasks> 生成待确认卡，所以有交接意向时同样给任务卡规则。
        if role.kind == .business || role.kind == .requirement || !handoffTargets.isEmpty {
            taskRules = """
            只有当下面的请求明确要求交接，且已有足够信息时，才生成待审批任务卡。
            将 JSON 数组放在回复末尾的 <relay_tasks> 和 </relay_tasks> 之间，每项含 target、title、brief、acceptance，直接填写合法 JSON。
            target 使用下面列表中的 UUID。任务卡由用户审核后发送。brief 写成接收方可直接执行的完整口令。
            \(role.kind == .requirement ? "子需求的正式交接目标为主业务，交付内容须包含子 PRD 路径或完整需求内容。" : "")
            可用接收方
            \(roleList)
            """
        } else {
            taskRules = "执行结束后输出可交接的结果小结，包含实际结果、执行过的验证和仍需处理的事项。"
        }
        return """
        [DevRelay 角色]
        项目：\(project.name)
        当前角色：\(role.name)\(directory)
        角色指令
        \(role.instructions)

        工作区约定
        \(RolePrompts.workspace)

        \(taskRules)\(attachmentNotes)

        [本轮请求]
        \(message)
        """
    }

    static func handoffIntent(targets: [RelayRole]) -> String {
        guard !targets.isEmpty else { return "" }
        let list = targets.map { "- \($0.id.uuidString)：\($0.name)" }.joined(separator: "\n")
        return """

        [交接意向]
        用户希望把这件事交给下面列出的会话，而不是直接按原文建卡。请先理解请求内容：例如“第一阶段”要到 PRD 或项目文档里查它指什么、包含哪些内容和验收条件，再按上面的交接规则用 <relay_tasks> 生成待确认任务卡，brief 和验收条件由你组织成接收方可直接执行的完整口令，不要直接复述用户原文。卡片由用户审核后才发送。
        \(list)
        """
    }

    static func delivery(_ card: RelayCard, project: RelayProject, nickname: String) -> String {
        let source = project.role(card.source)?.name ?? "项目成员"
        let expectation = card.acceptance.isEmpty ? "" : "\n\n验收条件\n\(card.acceptance)"
        let instruction = switch card.kind {
        case .task: "请按任务执行并返回结果小结。"
        case .result: "请核对结果。需要继续派单时生成新的待审批任务卡。"
        case .requirements: "请核对子 PRD 与主 PRD，合并已确认内容并说明合并结果及待决事项。"
        }
        return """
        \(deliveryHeading(card.kind))
        来源：\(source)
        接收：\(nickname)
        主题：\(card.title)

        \(card.brief)\(expectation)

        \(instruction)
        """
    }

    static func isDelivery(_ text: String) -> Bool {
        CardKind.allCases.contains { text.hasPrefix(deliveryHeading($0) + "\n") }
    }

    private static func deliveryHeading(_ kind: CardKind) -> String {
        switch kind {
        case .task: "已确认的任务"
        case .result: "已确认的任务回传"
        case .requirements: "已确认的子需求交接"
        }
    }

    static func decode(_ reply: String, from source: RelayRole, in project: RelayProject,
                       handoffTargets: [RelayRole] = []) -> (String, [RelayCard]) {
        guard source.kind == .business || source.kind == .requirement || !handoffTargets.isEmpty,
              let start = reply.range(of: "<relay_tasks>", options: .backwards),
              let end = reply.range(of: "</relay_tasks>", range: start.upperBound..<reply.endIndex)
        else { return (reply, []) }

        // 块后面的文字也有意义（比如 AI 在块后补的提醒），别因为它在就整段丢弃。
        let before = reply[..<start.lowerBound].trimmingCharacters(in: .whitespacesAndNewlines)
        let after = reply[end.upperBound...].trimmingCharacters(in: .whitespacesAndNewlines)
        let bodyBase = [before, after].filter { !$0.isEmpty }.joined(separator: "\n")
        guard let proposals = try? JSONDecoder().decode(
            [TaskProposal].self, from: Data(reply[start.upperBound..<end.lowerBound].utf8)
        ), !proposals.isEmpty else {
            // 块在但 JSON 读不懂：以前会悄悄一张卡都不出，用户只看到一段没卡的回复，
            // 不知道交接丢了。现在把原因写进正文，让用户知道要让 AI 重新生成。
            let note = "（交接解析失败：AI 返回的任务卡格式有误，请让它重新生成。）"
            return (bodyBase.isEmpty ? note : bodyBase + "\n" + note, [])
        }

        var cards: [RelayCard] = []
        var seen: Set<String> = []
        var truncated = false
        for proposal in proposals {
            // AI 一次返回两张完全相同的卡时只留一张：按目标+标题+口令去重。
            let key = proposal.target + "\n" + proposal.title.trimmed + "\n" + proposal.brief.trimmed
            guard seen.insert(key).inserted else { continue }
            guard let destination = UUID(uuidString: proposal.target),
                  destination != source.id,
                  let role = project.role(destination), !role.archived,
                  source.kind != .requirement || role.kind == .business,
                  !proposal.title.trimmed.isEmpty, !proposal.brief.trimmed.isEmpty
            else {
                // 以前只要有一张卡无效就整批丢弃；现在只跳过无效的那张，有效的照常出卡。
                continue
            }
            if cards.count == 8 { truncated = true; continue }
            cards.append(RelayCard(
                source: source.id, target: destination,
                title: proposal.title.trimmed, brief: proposal.brief.trimmed,
                acceptance: proposal.acceptance?.trimmed ?? "",
                kind: source.kind == .requirement ? .requirements : .task
            ))
        }
        if cards.isEmpty {
            // 块在、JSON 能读，但每张卡都无效：同样别悄悄丢卡，把原因写进正文。
            let note = "（交接解析失败：任务卡的目标或内容无效，请让 AI 重新生成。）"
            return (bodyBase.isEmpty ? note : bodyBase + "\n" + note, [])
        }
        var body = bodyBase.isEmpty ? "已生成 \(cards.count) 张待确认任务卡。" : bodyBase
        if truncated { body += "\n（一次最多保留 8 张任务卡，其余的请分批生成。）" }
        return (body, cards)
    }
}
