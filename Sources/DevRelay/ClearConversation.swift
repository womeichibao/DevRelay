import Foundation

/// 清空对话前的确认文案（Slack / Telegram 的清空确认思路）：收藏的
/// 消息是对话里的要点，清空会把它们一起删掉；确认框现在只写了总
/// 条数，有收藏时再补一句“其中 N 条已收藏，也会一起删掉”，免得
/// 点下去才发现要点没了。没有收藏时不写多余的话。纯函数，方便测试。
enum ClearConversation {
    static func message(roleName: String, messageCount: Int, starredCount: Int) -> String {
        var text = "会删除「\(roleName)」当前对话里的全部消息（共 \(messageCount) 条）。"
        if starredCount > 0 {
            text += "其中 \(starredCount) 条已收藏，也会一起删掉。选「保留收藏并清空」可把已收藏的消息留下来。"
        }
        text += "归档的旧会话记录不受影响，换个会话绑定还能再读回来。"
        return text
    }
}
