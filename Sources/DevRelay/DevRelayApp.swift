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
    }
}

enum RelayPalette {
    static let paper = adaptive(light: 0xFFFFFF, dark: 0x171717)
    static let sidebar = adaptive(light: 0xFFFFFF, dark: 0x1E1D1C)
    static let pane = adaptive(light: 0xF6F6F6, dark: 0x1E1D1C)
    static let rowHighlight = adaptive(light: 0xF5F5F5, dark: 0x292826)
    static let slip = adaptive(light: 0xFFFFFF, dark: 0x292826)
    static let line = adaptive(light: 0xE5E5E5, dark: 0x3A3835)
    static let ink = adaptive(light: 0x171717, dark: 0xF5F3EF)
    static let muted = adaptive(light: 0x666666, dark: 0xB4B0A8)
    static let accent = adaptive(light: 0xA54124, dark: 0xFFC0A3)
    static let accentWash = adaptive(light: 0xFAECE4, dark: 0x3F2C26)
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
