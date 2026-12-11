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

/// 代码块保存成文件时的建议文件名（VS Code / GitHub 的思路）：AI 贴了一段
/// 代码，复制了还得自己新建文件、挑后缀、再贴进去；直接存成文件，语言栏
/// 里写的语言决定后缀，不认识的语言和没写语言的都存成 .txt，不猜错后缀。
/// 纯函数，方便测试；写文件由界面层用 NSSavePanel 做。
enum CodeBlockFile {
    static func suggestedFilename(language: String?) -> String {
        let key = language?.split(whereSeparator: \.isWhitespace).first.map { $0.lowercased() } ?? ""
        let ext: String
        switch key {
        case "swift": ext = "swift"
        case "python", "py": ext = "py"
        case "javascript", "js": ext = "js"
        case "typescript", "ts": ext = "ts"
        case "java": ext = "java"
        case "kotlin", "kt": ext = "kt"
        case "go": ext = "go"
        case "rust", "rs": ext = "rs"
        case "c": ext = "c"
        case "cpp", "c++", "cxx": ext = "cpp"
        case "csharp", "c#": ext = "cs"
        case "ruby", "rb": ext = "rb"
        case "sh", "bash", "zsh": ext = "sh"
        case "json": ext = "json"
        case "yaml", "yml": ext = "yaml"
        case "html": ext = "html"
        case "css": ext = "css"
        case "sql": ext = "sql"
        case "markdown", "md": ext = "md"
        case "xml": ext = "xml"
        default: ext = "txt"
        }
        return "代码.\(ext)"
    }
}
