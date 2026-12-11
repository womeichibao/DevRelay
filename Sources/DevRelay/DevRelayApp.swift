import AppKit
import SwiftUI

@main
struct DevRelayApp: App {
    @State private var store = RelayStore()

    var body: some Scene {
        Window("DevRelay", id: "workspace") {
            WorkspaceView(store: store)
                .frame(minWidth: 940, minHeight: 600)
                .tint(RelayPalette.ink)
                .background(RelayPalette.paper)
        }
        .defaultSize(width: 1220, height: 780)
        .commands {
            CommandMenu("前往") {
                Button("快速切换分支…") { store.showQuickSwitcher = true }
                    .keyboardShortcut("k", modifiers: .command)
                Button("全局搜索…") { store.showGlobalSearch = true }
                    .keyboardShortcut("f", modifiers: [.command, .shift])
                Button("待处理总览…") { store.showPendingOverview = true }
                    .keyboardShortcut("t", modifiers: [.command, .shift])
                Divider()
                Button("上一个项目") { store.selectAdjacentProject(step: -1) }
                    .keyboardShortcut(.leftArrow, modifiers: [.command, .option])
                    .disabled(store.data.projects.count < 2)
                Button("下一个项目") { store.selectAdjacentProject(step: 1) }
                    .keyboardShortcut(.rightArrow, modifiers: [.command, .option])
                    .disabled(store.data.projects.count < 2)
            }
            CommandMenu("对话") {
                // 停止当前轮次（macOS 里 ⌘. 是通用的“取消”）：轮次跑太久时
                // 键盘上直接停，不用摸到鼠标点“停止”。
                Button("停止当前轮次") { store.cancelCurrentTurn() }
                    .keyboardShortcut(".", modifiers: .command)
                    .disabled(store.selectedRoleID.map { !store.isRunning($0) } ?? true)
            }
            CommandMenu("模型") {
                Button("下一个模型") { store.cycleModel() }
                    .keyboardShortcut("m", modifiers: [.command, .option])
                    .disabled(store.role == nil || store.role.map { store.isRunning($0.id) } == true)
            }
            CommandMenu("帮助") {
                Button("快捷键一览…") { store.showShortcuts = true }
                Button("诊断日志…") { store.showDiagnostics = true }
            }
        }
    }
}

// 配色往 Grokbot 的风格靠：近白画布、近黑墨色、单灰辅助、发丝线、
// 暖橙只做点缀（待确认、主操作），深色模式保持现有的近黑。
enum RelayPalette {
    static let paper = adaptive(light: 0xFCFCFC, dark: 0x171717)
    static let sidebar = adaptive(light: 0xFCFCFC, dark: 0x1E1D1C)
    static let pane = adaptive(light: 0xF4F4F3, dark: 0x1E1D1C)
    static let rowHighlight = adaptive(light: 0xF1F1F0, dark: 0x292826)
    static let slip = adaptive(light: 0xFFFFFF, dark: 0x292826)
    static let line = adaptive(light: 0xE6E5E3, dark: 0x3A3835)
    static let ink = adaptive(light: 0x050505, dark: 0xF5F3EF)
    static let muted = adaptive(light: 0x636363, dark: 0xB4B0A8)
    static let accent = adaptive(light: 0xE85A24, dark: 0xFFC0A3)
    static let accentWash = adaptive(light: 0xFDEEE6, dark: 0x3F2C26)
    static let warning = adaptive(light: 0x8C401B, dark: 0xF4B188)
    static let sent = adaptive(light: 0x236551, dark: 0x94CFBC)

    private static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let supportsDark = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
            let hex = supportsDark ? dark : light
            return NSColor(
                srgbRed: Double((hex >> 16) & 255) / 255,
                green: Double((hex >> 8) & 255) / 255,
                blue: Double(hex & 255) / 255,
                alpha: 1
            )
        })
    }
}

extension CardKind {
    var title: String {
        switch self {
        case .task: "派单"
        case .result: "回传"
        case .requirements: "子需求合并"
        }
    }
}
