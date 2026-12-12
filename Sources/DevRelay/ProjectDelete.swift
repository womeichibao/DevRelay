import Foundation

/// 删除项目前的确认文案（Linear 的删除项目确认思路）：删项目是最狠的
/// 操作，全部分支、对话和交接记录一起没；光说“全部删掉”不够，写清
/// 到底是多少个分支、多少条消息、多少张卡，点下去之前心里有数。
/// 纯函数，方便测试。
enum ProjectDelete {
    static func message(for project: RelayProject) -> String {
        let messageCount = project.roles.reduce(0) { $0 + $1.messages.count }
        return "会删除「\(project.name)」的全部分支（共 \(project.roles.count) 个）、对话（共 \(messageCount) 条消息）和交接记录（共 \(project.cards.count) 张）。附件文件和本地数据目录不动。"
    }
}

/// 项目概览一行（Linear / GitHub 仓库页的统计行思路）：项目设置里
/// 只看得见名字、目录和备注，这个项目攒了多少分支、多少消息、
/// 多少张卡、几张还等着审，不打开对话和交接面板看不出来。
/// 纯函数，方便测试。
enum ProjectOverview {
    static func summary(for project: RelayProject) -> String {
        let messageCount = project.roles.reduce(0) { $0 + $1.messages.count }
        let archived = project.roles.filter(\.archived).count
        var branches = "\(project.roles.count) 个分支"
        if archived > 0 { branches += "（含已归档 \(archived) 个）" }
        var parts = [branches, "\(messageCount) 条消息", "\(project.cards.count) 张交接卡"]
        let pending = project.cards.filter { $0.status == .pending }.count
        if pending > 0 { parts.append("\(pending) 张待确认") }
        return parts.joined(separator: " · ")
    }
}
