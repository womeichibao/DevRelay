import Foundation

/// 分支的模型是否还能用（和 RelayStore.resolvedRole 同一条判断）：
/// 模型被停用或移除后，点发送才报错太晚了，侧边栏先写一句警告，
/// 点进分支前就知道这个分支现在发不出去。纯函数，方便测试。
enum ModelAvailability {
    /// 没问题时为 nil；有问题时返回一句警告文案。
    static func warning(for role: RelayRole, catalog: ModelCatalog) -> String? {
        if role.provider != .compatible {
            // 原生提供方：没选模型就是沿用 CLI 默认，能用；选了的模型
            // 必须还在模型配置里，移除了就发不出去。
            guard !role.model.isEmpty, !catalog.models(for: role.provider).contains(role.model) else { return nil }
            return "模型已移除"
        }
        // 自配模型：没绑接入或没选模型时，分支设置里会提示，先不重复警告。
        guard let connection = catalog.connection(role.modelConnectionID), !role.model.isEmpty else { return nil }
        guard connection.enabledModels.contains(role.model) else { return "模型已停用" }
        return nil
    }
}
