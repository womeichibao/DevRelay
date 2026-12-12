import Foundation

/// 对话内按类跳转（Slack 跳到下一条收藏 / Telegram 跳到下一条自己发的
/// 思路）：长对话里收藏的好回复、自己下的口令、交接消息散在各处，
/// 只看收藏筛选会把上下文一起筛掉，逐条滚又太慢；按 ⌘⇧J 一条一条
/// 跳过去看，看到最后一条再按回到第一条。纯函数，方便测试。
enum MessageJump {
    /// 上次跳到的那条之后，下一条符合条件的消息 id：还没跳过、或上次
    /// 那条已经不在这个对话里（切了分支、消息被清掉）时从第一条算起；
    /// 后面没有了就绕回第一条；一条符合的都没有时返回 nil，菜单项
    /// 跟着禁用，不用点了才发现什么都不发生。
    static func next(in messages: [RelayMessage], after id: UUID?,
                     where matches: (RelayMessage) -> Bool) -> UUID? {
        let candidates = messages.indices.filter { matches(messages[$0]) }
        guard let first = candidates.first else { return nil }
        guard let id, let current = messages.firstIndex(where: { $0.id == id }) else {
            return messages[first].id
        }
        let next = candidates.first { $0 > current } ?? first
        return messages[next].id
    }

    /// 上次跳到的那条之前，上一条符合条件的消息 id（Slack 上一条
    /// 收藏、⇧⌘G 上一个匹配的思路）：还没跳过、或上次那条已经不在
    /// 这个对话里时从最后一条算起；前面没有了就绕回最后一条；一条
    /// 符合的都没有时返回 nil。⌘⇧J 跳过头了不用绕一整圈回来，
    /// ⌘⌥⇧J 直接退回去。
    static func previous(in messages: [RelayMessage], before id: UUID?,
                         where matches: (RelayMessage) -> Bool) -> UUID? {
        let candidates = messages.indices.filter { matches(messages[$0]) }
        guard let last = candidates.last else { return nil }
        guard let id, let current = messages.firstIndex(where: { $0.id == id }) else {
            return messages[last].id
        }
        let previous = candidates.last { $0 < current } ?? last
        return messages[previous].id
    }
}
