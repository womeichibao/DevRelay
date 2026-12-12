import Foundation

/// 交接面板宽度（VS Code / Finder / Slack 的分隔线拖拽思路）：审卡时
/// 口令长、验收多，302 写不下要来回滚；对话区窄了又想把面板收窄。
/// 拖着对话区和交接面板之间的分隔线调到顺手的位置，宽度存在
/// UserDefaults，重启后还在；和侧边栏宽度同一条线。纯函数做夹取与
/// 持久化，方便测试。
enum HandoffPaneWidth {
    static let defaultsKey = "DevRelay.handoffPaneWidth"
    static let `default`: CGFloat = 302
    static let minimum: CGFloat = 240
    static let maximum: CGFloat = 460

    /// 夹在 240 到 460 之间：太窄卡片标题和口令首行全被截断，太宽
    /// 对话区没地方。
    static func clamped(_ width: CGFloat) -> CGFloat {
        min(max(width, minimum), maximum)
    }

    static func load() -> CGFloat {
        guard UserDefaults.standard.object(forKey: defaultsKey) != nil else { return `default` }
        return clamped(CGFloat(UserDefaults.standard.double(forKey: defaultsKey)))
    }

    static func save(_ width: CGFloat) {
        UserDefaults.standard.set(clamped(width), forKey: defaultsKey)
    }
}
