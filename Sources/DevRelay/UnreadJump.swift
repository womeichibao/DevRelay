import Foundation

/// 第一条未读消息（Slack / Telegram 的“回到未读”思路）：点开一个有未读角标的
/// 分支时，直接滚到第一条没看过的消息，不用从底部往上翻；上面再画一条
/// “N 条未读”分隔线，看一眼就知道从哪开始是新的。
/// 纯函数：readCount 是点开前记下的已读数，旧数据没有已读数（nil）时按全部已读算。
enum UnreadJump {
    /// 返回第一条未读的 id 和未读条数；没有未读时返回 nil。
    static func firstUnread(in messages: [RelayMessage], readCount: Int?) -> (id: UUID, count: Int)? {
        let read = readCount ?? messages.count
        guard read < messages.count else { return nil }
        return (messages[read].id, messages.count - read)
    }
}
