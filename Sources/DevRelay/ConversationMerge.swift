import Foundation

/// 本地对话记录与原生会话历史的合并。
///
/// 原生历史（Codex/Claude Code 会话）是权威的已完成轮次；本地记录里已写入原生历史的
/// 消息不再重复出现，尚未写入原生历史的本地消息（进行中的轮次、刚发送的用户消息、
/// 以及文本与原生历史对不上的消息）按原顺序追加在末尾，绝不丢弃。
///
/// 匹配用“显示文本 + 下一条回复”双重校验：只看用户消息的文本会把两次相同的提问
/// 认成同一条，所以匹配时还要求下一条 AI 回复的文本也相同（附件消息只看用户文本，
/// 因为原生历史不存附件）。
enum ConversationMerge {
    static func merge(local: [RelayMessage], remote: [RelayMessage],
                      displayText: (RelayMessage) -> String) -> [RelayMessage] {
        let displayedRemote = remote.map { displayText($0).trimmed }
        var insertions: [Int: [RelayMessage]] = [:]
        var attached: [Int: [RelayAttachment]] = [:]
        var consumed: Set<Int> = []
        var remoteEnd = remote.count
        for index in local.indices.reversed() {
            if local[index].handoffCardIDs != nil {
                insertions[remoteEnd, default: []].append(local[index])
                consumed.insert(index)
            } else if index + 1 < local.count, local[index].isUser, !local[index + 1].isUser,
                      let match = remote.indices.prefix(remoteEnd).last(where: { candidate in
                          guard remote[candidate].isUser, displayedRemote[candidate] == local[index].text.trimmed
                          else { return false }
                          return local[index].attachments != nil
                              || (candidate + 1 < remoteEnd && !remote[candidate + 1].isUser
                                  && displayedRemote[candidate + 1] == local[index + 1].text.trimmed)
                      }) {
                consumed.insert(index)
                consumed.insert(index + 1)
                attached[match] = local[index].attachments
                remoteEnd = match
            }
        }
        var transcript = remote.indices.flatMap { index in
            var message = remote[index]
            if let attachments = attached[index] { message.attachments = attachments }
            return Array((insertions[index] ?? []).reversed()) + [message]
        }
        transcript.append(contentsOf: (insertions[remote.count] ?? []).reversed())
        // 未被原生历史覆盖的本地消息（进行中的轮次、刚发的用户消息）按原顺序追加，
        // 这样立即显示的用户消息在历史合并后只出现一次，也不会被丢掉。
        for index in local.indices where !consumed.contains(index) && local[index].handoffCardIDs == nil {
            transcript.append(local[index])
        }
        return transcript
    }
}
