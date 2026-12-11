import Foundation

enum MessageMarkdown {
    final class Block: Identifiable {
        let id: Int
        let kind: PresentationIntent.Kind?
        fileprivate(set) var text = AttributedString()
        fileprivate(set) var children: [Block] = []
        fileprivate(set) var taskCompleted: Bool?

        init(id: Int, kind: PresentationIntent.Kind? = nil) {
            self.id = id
            self.kind = kind
        }
    }

    static func webLink(_ url: URL) -> URL? {
        guard let scheme = url.scheme?.lowercased(), ["http", "https", "mailto"].contains(scheme) else { return nil }
        return url
    }

    static func parse(_ source: String) -> [Block] {
        guard let parsed = try? AttributedString(markdown: source),
              !parsed.characters.isEmpty else {
            let block = Block(id: 0)
            block.text = AttributedString(source)
            return [block]
        }

        var roots: [Block] = []
        var blocks: [Int: Block] = [:]
        for run in parsed.runs {
            var leaf: Block?
            if let components = run.presentationIntent?.components {
                for component in components.reversed() {
                    if let existing = blocks[component.identity] {
                        leaf = existing
                    } else {
                        let block = Block(id: component.identity, kind: component.kind)
                        blocks[block.id] = block
                        if let leaf {
                            leaf.children.append(block)
                        } else {
                            roots.append(block)
                        }
                        leaf = block
                    }
                }
            }
            if leaf == nil {
                if let last = roots.last, last.kind == nil {
                    leaf = last
                } else {
                    let block = Block(id: -roots.count - 1)
                    roots.append(block)
                    leaf = block
                }
            }

            let fragment = run.inlinePresentationIntent?.contains(.softBreak) == true
                ? AttributedString("\n") : AttributedString(parsed[run.range])
            leaf?.text += fragment
        }
        formatTasks(in: roots)
        return roots
    }

    private static func formatTasks(in blocks: [Block]) {
        for block in blocks {
            if block.kind == .unorderedList {
                for item in block.children {
                    guard let paragraph = item.children.first, paragraph.kind == .paragraph else { continue }
                    let prefix = String(paragraph.text.characters.prefix(4)).lowercased()
                    guard prefix == "[x] " || prefix == "[ ] " else { continue }
                    item.taskCompleted = prefix == "[x] "
                    let start = paragraph.text.characters.index(paragraph.text.startIndex, offsetBy: 4)
                    paragraph.text = AttributedString(paragraph.text[start...])
                }
            }
            formatTasks(in: block.children)
        }
    }
}
