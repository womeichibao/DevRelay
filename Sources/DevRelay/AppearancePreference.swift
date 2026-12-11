import Foundation
import SwiftUI

/// 外观偏好（ChatGPT / Linear / VS Code 的外观设置思路）：系统跟随是
/// 默认，白天在明亮的办公室用浅色、晚上想省眼就切深色，不用去系统
/// 设置里改。调色板 RelayPalette 本来就是深浅两套色，切换只改
/// preferredColorScheme，不用动任何一处颜色。纯函数做映射与持久化，方便测试。
enum AppearancePreference: String, CaseIterable, Identifiable {
    case system, light, dark

    var id: Self { self }

    var title: String {
        switch self {
        case .system: "跟随系统"
        case .light: "浅色"
        case .dark: "深色"
        }
    }

    /// SwiftUI 的 preferredColorScheme：跟随系统时传 nil，别传 .light/.dark。
    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }

    static let defaultsKey = "DevRelay.appearance"

    /// 没存过或存了不认识的值时回退到跟随系统，不让坏偏好把界面锁死。
    static func load() -> AppearancePreference {
        guard let raw = UserDefaults.standard.string(forKey: defaultsKey),
              let value = AppearancePreference(rawValue: raw) else { return .system }
        return value
    }

    static func save(_ preference: AppearancePreference) {
        UserDefaults.standard.set(preference.rawValue, forKey: defaultsKey)
    }
}
