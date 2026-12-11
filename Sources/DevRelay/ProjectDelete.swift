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
