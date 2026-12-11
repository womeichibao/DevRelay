import Foundation

/// 空对话的快捷开场（Slack / ChatGPT 的新手引导思路）：新分支第一句话
/// 不知道从哪写起，点一下建议就填进输入框，改几个字就能发；只是填文本，
/// 发送前仍由用户确认。纯数据，方便测试。
enum ConversationStarters {
    static func suggestions(for kind: RoleKind) -> [String] {
        switch kind {
        case .business:
            return [
                "给开发生成一张任务卡：实施 PRD 下一阶段，并附上验收条件",
                "总结当前项目的开发进度和待确认事项",
                "列出所有待确认的交接卡，逐项核对",
            ]
        case .developer:
            return [
                "总结本分支最近的改动和验证结果",
                "检查当前分支还有哪些未完成的工作",
            ]
        case .tester:
            return [
                "按验收条件验证最近一次交付，列出通过项和失败项",
                "总结本轮测试的结果和复现步骤",
            ]
        case .fixer:
            return [
                "说明本次修复的改动、验证结果和回归范围",
            ]
        case .requirement:
            return [
                "整理本分支已确认的需求，生成一张发给主业务的合并任务卡",
            ]
        }
    }
}
