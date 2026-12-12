import Foundation

/// 模型快速切换（Raycast 循环切换的思路）：模型菜单要点开再选，
//  手里正写口令、想换个模型试一下时多一步；⌘⌥M 在当前提供方的
/// 可用模型里循环切，绕一圈回到开头。纯函数，方便测试。
enum ModelCycle {
    /// 当前模型之后的下一个；到了末尾绕回第一个；当前不在列表里时从第一个开始。
    static func next(choices: [ModelChoice], current: ModelSelection) -> ModelChoice? {
        guard !choices.isEmpty else { return nil }
        guard let index = choices.firstIndex(where: { $0.selection == current }) else {
            return choices.first
        }
        return choices[(index + 1) % choices.count]
    }

    /// 当前模型之前的上一个；到了开头绕回最后一个；当前不在
    /// 列表里时从最后一个开始。⌘⌥M 切过头时退回来，不用再
    /// 绕一整圈。
    static func previous(choices: [ModelChoice], current: ModelSelection) -> ModelChoice? {
        guard !choices.isEmpty else { return nil }
        guard let index = choices.firstIndex(where: { $0.selection == current }) else {
            return choices.last
        }
        return choices[(index + choices.count - 1) % choices.count]
    }
}
