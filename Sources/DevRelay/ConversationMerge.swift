import Foundation

/// 本地对话记录与原生会话历史的合并。
///
/// 原生历史（Codex/Claude Code 会话）是权威的已完成轮次；本地记录里已写入原生历史的
/// 消息不再重复出现，尚未写入原生历史的本地消息（进行中的轮次、刚发送的用户消息、
/// 以及文本与原生历史对不上的消息）按原顺序追加在末尾，绝不丢弃。
///
/// 匹配分两级：先按 nativeID 精确匹配——每条本地消息在轮次结束时会被打上原生历史里
/// 对应记录的 ID（Codex 的 item id、Claude 的 transcript uuid），两次文本完全相同的
/// 提问也能靠 ID 区分；没有 nativeID 的消息（旧数据、取不到 ID 的轮次）再回退到
/// “显示文本 + 下一条回复”双重校验（附件消息只看用户文本，因为原生历史不存附件）。
enum ConversationMerge {
    static func merge(local: [RelayMessage], remote: [RelayMessage],
                      displayText: (RelayMessage) -> String) -> [RelayMessage] {
        let displayedRemote = remote.map { displayText($0).trimmed }
        var nativeIDs: [String: Int] = [:]
        for index in remote.indices where remote[index].nativeID != nil {
            nativeIDs[remote[index].nativeID!] = index
        }
        var insertions: [Int: [RelayMessage]] = [:]
        var attached: [Int: [RelayAttachment]] = [:]
        var matchedReplyIDs: [Int: UUID] = [:]
        var consumed: Set<Int> = []
        var remoteEnd = remote.count
        for index in local.indices.reversed() {
            if local[index].handoffCardIDs != nil {
                insertions[remoteEnd, default: []].append(local[index])
                consumed.insert(index)
            } else if let nativeID = local[index].nativeID,
                      let match = nativeIDs[nativeID], match < remoteEnd {
                // 按原生 ID 精确匹配：同一轮的用户消息和 AI 回复各自按自己的 ID 对上，
                // 文本完全相同的两轮也不会错位或重复。
                consumed.insert(index)
                if local[index].attachments != nil { attached[match] = local[index].attachments }
                remoteEnd = match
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
                let localReply = local[index + 1]
                let remoteReply = match + 1
                // 两段正文都匹配时保留本地回复标识，界面可定位重新生成对应的轮次。
                if localReply.nativeID == nil, localReply.handoffCardIDs == nil,
                   remoteReply < remoteEnd, !remote[remoteReply].isUser,
                   displayedRemote[remoteReply] == localReply.text.trimmed {
                    matchedReplyIDs[remoteReply] = localReply.id
                }
                remoteEnd = match
            }
        }
        var transcript = remote.indices.flatMap { index in
            var message = remote[index]
            if let attachments = attached[index] { message.attachments = attachments }
            if let replyID = matchedReplyIDs[index] { message.id = replyID }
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
