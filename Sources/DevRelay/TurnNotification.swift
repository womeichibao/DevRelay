import Foundation
import UserNotifications

/// 轮次完成时发系统通知的偏好（Slack / Mail 的后台通知思路）：Dock 图标跳一下
/// 容易错过，切出去干别的时一条横幅写着哪个分支跑完了、成功还是失败，才够；
/// 默认开着，不想要时在“显示”菜单里关掉，偏好存在 UserDefaults，重启后还在。
enum TurnNotificationPreference {
    static let defaultsKey = "DevRelay.turnNotificationsEnabled"
    static let failureOnlyKey = "DevRelay.turnNotificationsFailureOnly"

    /// 没存过时默认开；存过的按存的来。
    static func load() -> Bool {
        guard let value = UserDefaults.standard.object(forKey: defaultsKey) as? Bool else { return true }
        return value
    }

    static func save(_ enabled: Bool) {
        UserDefaults.standard.set(enabled, forKey: defaultsKey)
    }

    /// 切换轮次完成通知（Slack 通知开关的键盘入口）：开着
    /// 会议、切出去干别的时 ⌘⇧I 直接关掉横幅，忙完再按
    /// 打开，不用开“显示”菜单找开关；切换后存盘，返回
    /// 新档位给菜单标题用。
    @discardableResult
    static func toggle() -> Bool {
        let next = !load()
        save(next)
        return next
    }

    /// 只在失败时发通知（Slack 只提醒要紧事的思路）：成功轮次多时
    /// 横幅一条接一条，真正要人处理的是失败；没存过时默认成功失败
    /// 都发，和以前一样。
    static func loadFailureOnly() -> Bool {
        UserDefaults.standard.bool(forKey: failureOnlyKey)
    }

    static func saveFailureOnly(_ failureOnly: Bool) {
        UserDefaults.standard.set(failureOnly, forKey: failureOnlyKey)
    }

    /// 切换只在失败时发通知（Slack 只提醒要紧事的键盘
    /// 入口）：成功轮次多时 ⌘⇧Q 切到只报失败，想盯着
    /// 每轮结果时再按切回成功失败都发，不用开“显示”
    /// 菜单找开关；切换后存盘，返回新档位给菜单标题用。
    @discardableResult
    static func toggleFailureOnly() -> Bool {
        let next = !loadFailureOnly()
        saveFailureOnly(next)
        return next
    }
}

/// 轮次完成时的系统通知（Slack / Mail 的后台提醒思路）：应用不在前台时，
/// Dock 跳一下之外再发一条横幅，写清哪个分支、成功还是失败，失败时把原因
/// 首行写在正文里；应用在前台时不发，人正看着。轮次结束的判断复用
/// TurnAttention.shouldNudge，真正发通知的 UNUserNotificationCenter 由这里调。
enum TurnNotification {
    /// 点了通知横幅后跳到跑完的分支（Slack / Mail 点通知进对话的思路）：
    /// 横幅本身只打开应用等于白点，点一下要直接落在那个分支的对话里；
    /// 通知的 userInfo 里带项目和分支 id，点通知时 AppDelegate 记下来，
    /// 工作台收到后切过去。应用启动时还没挂好界面也可能点进来，所以
    /// 目标先写进 UserDefaults，工作台出现时再取、取完清掉。
    static let didReceiveNotification = Notification.Name("DevRelay.turnNotificationReceived")
    static let pendingTargetKey = "DevRelay.pendingNotificationTarget"

    /// 从通知的 userInfo 里取回项目和分支 id：缺字段、不是 UUID 字符串
    /// 时返回 nil，不跳、也不报错，横幅就当普通通知用。
    static func target(from userInfo: [AnyHashable: Any]) -> (projectID: UUID, roleID: UUID)? {
        guard let projectText = userInfo["projectID"] as? String,
              let roleText = userInfo["roleID"] as? String,
              let projectID = UUID(uuidString: projectText),
              let roleID = UUID(uuidString: roleText) else { return nil }
        return (projectID, roleID)
    }

    /// 记下待跳转的目标：AppDelegate 在通知被点时调；工作台出现时取走。
    static func savePendingTarget(projectID: UUID, roleID: UUID,
                                  defaults: UserDefaults = .standard) {
        defaults.set(["projectID": projectID.uuidString, "roleID": roleID.uuidString],
                     forKey: pendingTargetKey)
    }

    /// 取走待跳转的目标，取完清掉，免得下次打开应用又跳一次；没有目标
    /// 或存的值读不懂时返回 nil。
    static func takePendingTarget(defaults: UserDefaults = .standard) -> (projectID: UUID, roleID: UUID)? {
        guard let stored = defaults.dictionary(forKey: pendingTargetKey) else { return nil }
        defaults.removeObject(forKey: pendingTargetKey)
        return target(from: stored)
    }
    /// 刚跑完的分支：新记录里多出来的键；旧记录里被清掉的（新一轮开始时
    /// 清掉的）不算；按分支 id 排，顺序稳定，方便测试。
    static func finishedIDs<T>(old: [UUID: T], new: [UUID: T]) -> [UUID] {
        new.keys.filter { old[$0] == nil }.sorted { $0.uuidString < $1.uuidString }
    }

    /// 通知标题和正文：成功写分支和“已完成一轮”，正文带回复首行
    /// 摘要（Slack 通知带消息预览的思路）：横幅只写“点击查看回复”
    /// 还得点进去才知道跑出了什么，首行写在正文里扫一眼就够决定
    /// 要不要马上看；摘要取回复第一行非空行，去掉 Markdown 标题、
    /// 列表、引用标记，太长截到 80 字；没摘要时退回“点击查看回复”。
    /// 失败写分支和原因首行；原因太长截到 80 字，不把整段报错贴进
    /// 横幅；没原因时写一句兜底。标题带上项目名（Slack 通知带频道
    /// 上下文的思路）：每个项目都有“开发”“测试”分支，只写分支名
    /// 分不清是哪个项目跑完了；项目名为空时退回只写分支名，不编造。
    static func content(roleName: String, projectName: String = "",
                        outcome: TurnRecord.Outcome, error: String? = nil,
                        summary: String? = nil)
        -> (title: String, body: String) {
        let subject = projectName.trimmed.isEmpty
            ? roleName : "\(projectName.trimmed) · \(roleName)"
        switch outcome {
        case .success:
            let preview = summaryPreview(summary)
            return ("\(subject) 已完成一轮", preview.isEmpty ? "点击查看回复" : preview)
        case .failed:
            let reason = error?.trimmed.components(separatedBy: .newlines)
                .first(where: { !$0.trimmed.isEmpty }) ?? ""
            return ("\(subject) 执行失败", reason.isEmpty ? "点击查看失败原因" : String(reason.prefix(80)))
        case .cancelled:
            return ("\(subject) 已中止", "点击查看对话")
        }
    }

    /// 回复摘要预览：取第一行非空行，去掉行首的 Markdown 标题、列表、
    /// 引用标记（横幅里露着“##”和“-”只占地方），截到 80 字；回复
    /// 为空或只有标记时返回空串，调用方退回兜底文案。
    static func summaryPreview(_ summary: String?) -> String {
        guard let summary else { return "" }
        for rawLine in summary.components(separatedBy: .newlines) {
            var line = rawLine.trimmed
            while let first = line.first, "#->*".contains(first) {
                line = String(line.dropFirst()).trimmed
            }
            if !line.isEmpty { return String(line.prefix(80)) }
        }
        return ""
    }

    /// 这条通知发不发：偏好关了不发；开了“只在失败时发”时成功和
    /// 中止都不发，只有失败发。纯函数，方便测试。
    static func shouldPost(outcome: TurnRecord.Outcome, enabled: Bool,
                           failureOnly: Bool) -> Bool {
        guard enabled else { return false }
        return !failureOnly || outcome == .failed
    }

    /// 发一条通知：偏好关了不发；没授权过先申请，申请到了再发；拒绝过
    /// 就静默跳过。授权申请是异步的，第一次在后台跑完一轮时会弹一次
    /// 系统授权框，之后不再弹。通知里带项目和分支 id，点横幅时按这个
    /// 跳过去；标识按分支固定，同一分支的新通知顶掉旧的，不在通知中心
    /// 里攒一排。
    static func post(roleName: String, projectName: String = "", projectID: UUID, roleID: UUID,
                     outcome: TurnRecord.Outcome, error: String? = nil,
                     summary: String? = nil) {
        guard shouldPost(outcome: outcome,
                         enabled: TurnNotificationPreference.load(),
                         failureOnly: TurnNotificationPreference.loadFailureOnly()) else { return }
        let content = content(roleName: roleName, projectName: projectName,
                              outcome: outcome, error: error, summary: summary)
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            switch settings.authorizationStatus {
            case .authorized, .provisional:
                deliver(center: center, content: content, projectID: projectID, roleID: roleID)
            case .notDetermined:
                center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
                    guard granted else { return }
                    deliver(center: center, content: content, projectID: projectID, roleID: roleID)
                }
            default:
                break
            }
        }
    }

    private static func deliver(center: UNUserNotificationCenter, content: (title: String, body: String),
                                projectID: UUID, roleID: UUID) {
        let note = UNMutableNotificationContent()
        note.title = content.title
        note.body = content.body
        note.sound = .default
        note.userInfo = ["projectID": projectID.uuidString, "roleID": roleID.uuidString]
        let request = UNNotificationRequest(identifier: "turn-\(roleID.uuidString)",
                                            content: note, trigger: nil)
        center.add(request)
    }
}
