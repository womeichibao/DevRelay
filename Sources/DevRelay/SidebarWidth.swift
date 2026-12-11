import Foundation

/// 侧边栏宽度（VS Code / Finder / Slack 的分隔线拖拽思路）：分支名长了
/// 224 写不下、窄了又浪费对话区，拖着分隔线调到顺手的位置；宽度
/// 存在 UserDefaults，重启后还在。纯函数做夹取与持久化，方便测试。
enum SidebarWidth {
    static let defaultsKey = "DevRelay.sidebarWidth"
    static let `default`: CGFloat = 224
    static let minimum: CGFloat = 180
    static let maximum: CGFloat = 320

    /// 夹在 180 到 320 之间：太窄分支名全被截断，太宽对话区没地方。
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
