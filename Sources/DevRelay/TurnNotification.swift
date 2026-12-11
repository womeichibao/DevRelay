import Foundation
import UserNotifications

/// 轮次完成时发系统通知的偏好（Slack / Mail 的后台通知思路）：Dock 图标跳一下
/// 容易错过，切出去干别的时一条横幅写着哪个分支跑完了、成功还是失败，才够；
/// 默认开着，不想要时在“显示”菜单里关掉，偏好存在 UserDefaults，重启后还在。
enum TurnNotificationPreference {
    static let defaultsKey = "DevRelay.turnNotificationsEnabled"

    /// 没存过时默认开；存过的按存的来。
    static func load() -> Bool {
        guard let value = UserDefaults.standard.object(forKey: defaultsKey) as? Bool else { return true }
        return value
    }

    static func save(_ enabled: Bool) {
        UserDefaults.standard.set(enabled, forKey: defaultsKey)
    }
}

/// 轮次完成时的系统通知（Slack / Mail 的后台提醒思路）：应用不在前台时，
/// Dock 跳一下之外再发一条横幅，写清哪个分支、成功还是失败，失败时把原因
/// 首行写在正文里；应用在前台时不发，人正看着。轮次结束的判断复用
/// TurnAttention.shouldNudge，真正发通知的 UNUserNotificationCenter 由这里调。
enum TurnNotification {
    /// 刚跑完的分支：新记录里多出来的键；旧记录里被清掉的（新一轮开始时
    /// 清掉的）不算；按分支 id 排，顺序稳定，方便测试。
    static func finishedIDs<T>(old: [UUID: T], new: [UUID: T]) -> [UUID] {
        new.keys.filter { old[$0] == nil }.sorted { $0.uuidString < $1.uuidString }
    }

    /// 通知标题和正文：成功只写分支和“已完成一轮”，失败写分支和原因首行；
    /// 原因太长截到 80 字，不把整段报错贴进横幅；没原因时写一句兜底。
    static func content(roleName: String, outcome: TurnRecord.Outcome, error: String? = nil)
        -> (title: String, body: String) {
        switch outcome {
        case .success:
            return ("\(roleName) 已完成一轮", "点击查看回复")
        case .failed:
            let reason = error?.trimmed.components(separatedBy: .newlines)
                .first(where: { !$0.trimmed.isEmpty }) ?? ""
            return ("\(roleName) 执行失败", reason.isEmpty ? "点击查看失败原因" : String(reason.prefix(80)))
        case .cancelled:
            return ("\(roleName) 已中止", "点击查看对话")
        }
    }

    /// 发一条通知：偏好关了不发；没授权过先申请，申请到了再发；拒绝过
    /// 就静默跳过。授权申请是异步的，第一次在后台跑完一轮时会弹一次
    /// 系统授权框，之后不再弹。
    static func post(roleName: String, outcome: TurnRecord.Outcome, error: String? = nil) {
        guard TurnNotificationPreference.load() else { return }
        let content = content(roleName: roleName, outcome: outcome, error: error)
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            switch settings.authorizationStatus {
            case .authorized, .provisional:
                deliver(center: center, content: content)
            case .notDetermined:
                center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
                    guard granted else { return }
                    deliver(center: center, content: content)
                }
            default:
                break
            }
        }
    }

    private static func deliver(center: UNUserNotificationCenter, content: (title: String, body: String)) {
        let note = UNMutableNotificationContent()
        note.title = content.title
        note.body = content.body
        note.sound = .default
        let request = UNNotificationRequest(identifier: "turn-\(UUID().uuidString)",
                                            content: note, trigger: nil)
        center.add(request)
    }
}
