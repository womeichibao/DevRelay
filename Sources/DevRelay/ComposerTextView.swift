import AppKit
import SwiftUI
import UniformTypeIdentifiers

struct ComposerTextView: NSViewRepresentable {
    @Binding var text: String
    @Binding var selection: NSRange?
    let placeholder: String
    let focusRequest: Int
    let onCommand: (Selector) -> Bool
    let onSubmit: () -> Void
    let acceptsEdits: Bool
    let onFiles: ([URL]) -> Void
    let onImage: (Data, UTType) -> Void
    let onDragTarget: (Bool) -> Void
    /// 内容高度变化时回调：输入框随内容在 56 到 180 之间长高，父视图据此改高度。
    var onHeight: ((CGFloat) -> Void)? = nil
    /// 回车是否发送（Slack / Telegram 的发送键设置思路）：默认回车发送；
    /// 关掉后回车只换行，⌘+回车照样发送。提及/斜杠建议打开时回车
    /// 先选建议，两种模式都一样。
    var enterSends: Bool = true

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeNSView(context: Context) -> NSScrollView {
        let scroll = NSScrollView()
        let editor = Editor(frame: .zero)
        scroll.borderType = .noBorder
        scroll.hasVerticalScroller = true
        scroll.documentView = editor
        configure(editor, in: scroll, coordinator: context.coordinator)
        return scroll
    }

    private func configure(_ editor: Editor, in scroll: NSScrollView, coordinator: Coordinator) {
        scroll.drawsBackground = false
        scroll.autohidesScrollers = true
        editor.drawsBackground = false
        editor.isRichText = false
        editor.importsGraphics = false
        editor.font = .systemFont(ofSize: 14)
        editor.textColor = .labelColor
        editor.textContainer?.lineFragmentPadding = 0
        editor.textContainerInset = .zero
        editor.textContainer?.widthTracksTextView = true
        editor.autoresizingMask = [.width]
        editor.isVerticallyResizable = true
        editor.isAutomaticQuoteSubstitutionEnabled = false
        editor.isAutomaticDashSubstitutionEnabled = false
        editor.isAutomaticTextReplacementEnabled = false
        editor.isAutomaticLinkDetectionEnabled = false
        editor.allowsUndo = true
        editor.setAccessibilityLabel(placeholder)
        editor.delegate = coordinator
        editor.registerForDraggedTypes(editor.registeredDraggedTypes + Editor.attachmentTypes)
        editor.onSubmit = { [weak coordinator] in coordinator?.parent.onSubmit() }
        editor.onFiles = { [weak coordinator] urls in coordinator?.parent.onFiles(urls) }
        editor.onImage = { [weak coordinator] data, type in coordinator?.parent.onImage(data, type) }
        editor.onDragTarget = { [weak coordinator] targeted in coordinator?.parent.onDragTarget(targeted) }
    }

    func updateNSView(_ scroll: NSScrollView, context: Context) {
        guard let editor = scroll.documentView as? Editor else { return }
        let coordinator = context.coordinator
        let previousFocus = coordinator.parent.focusRequest
        coordinator.parent = self
        editor.isEditable = acceptsEdits
        coordinator.updating = true
        defer { coordinator.updating = false }
        if !editor.hasMarkedText() {
            if editor.string != text { editor.string = text }
            if let selection, selection != editor.selectedRange(), NSMaxRange(selection) <= text.utf16.count {
                editor.setSelectedRange(selection)
                editor.scrollRangeToVisible(selection)
            }
        }
        // 程序改了文本（模板、引用、上箭头找回口令、清空）也要重算高度。
        coordinator.publishHeight(editor)
        if focusRequest != previousFocus {
            DispatchQueue.main.async { [weak editor] in
                guard let editor else { return }
                editor.window?.makeFirstResponder(editor)
            }
        }
    }

    final class Editor: NSTextView {
        private static let imageTypes: [UTType] = [.png, .jpeg, .tiff, .heic, .webP, .gif]
        static let attachmentTypes = [.fileURL] + imageTypes.map { NSPasteboard.PasteboardType($0.identifier) }

        var onSubmit: (() -> Void)?
        var onFiles: (([URL]) -> Void)?
        var onImage: ((Data, UTType) -> Void)?
        var onDragTarget: ((Bool) -> Void)?

        override func paste(_ sender: Any?) {
            if !importAttachments(from: .general) { super.paste(sender) }
        }

        override func validateUserInterfaceItem(_ item: any NSValidatedUserInterfaceItem) -> Bool {
            if item.action == #selector(paste(_:)), isEditable,
               NSPasteboard.general.availableType(from: Self.attachmentTypes) != nil { return true }
            return super.validateUserInterfaceItem(item)
        }

        override func draggingEntered(_ sender: any NSDraggingInfo) -> NSDragOperation {
            if acceptsAttachments(sender) {
                onDragTarget?(true)
                return .copy
            }
            return super.draggingEntered(sender)
        }

        override func draggingUpdated(_ sender: any NSDraggingInfo) -> NSDragOperation {
            acceptsAttachments(sender) ? .copy : super.draggingUpdated(sender)
        }

        override func draggingExited(_ sender: (any NSDraggingInfo)?) {
            onDragTarget?(false)
            super.draggingExited(sender)
        }

        override func prepareForDragOperation(_ sender: any NSDraggingInfo) -> Bool {
            if acceptsAttachments(sender) {
                sender.animatesToDestination = false
                return true
            }
            return super.prepareForDragOperation(sender)
        }

        override func performDragOperation(_ sender: any NSDraggingInfo) -> Bool {
            onDragTarget?(false)
            if importAttachments(from: sender.draggingPasteboard) { return true }
            return super.performDragOperation(sender)
        }

        private func acceptsAttachments(_ sender: any NSDraggingInfo) -> Bool {
            isEditable && sender.draggingPasteboard.availableType(from: Self.attachmentTypes) != nil
        }

        private func importAttachments(from pasteboard: NSPasteboard) -> Bool {
            guard isEditable else { return false }
            let files = pasteboard.readObjects(forClasses: [NSURL.self], options: [.urlReadingFileURLsOnly: true]) as? [URL]
            if let files, !files.isEmpty {
                onFiles?(files)
                return true
            }
            if let type = Self.imageTypes.first(where: {
                pasteboard.availableType(from: [NSPasteboard.PasteboardType($0.identifier)]) != nil
            }), let data = pasteboard.data(forType: NSPasteboard.PasteboardType(type.identifier)) {
                onImage?(data, type)
                return true
            }
            return false
        }

        override func keyDown(with event: NSEvent) {
            let modifiers = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
            if modifiers == .command, event.charactersIgnoringModifiers == "\r", !hasMarkedText() {
                onSubmit?()
            } else if modifiers == .control, event.charactersIgnoringModifiers == "\r", !hasMarkedText() {
                // Ctrl+回车换行，不提交。
                insertText("\n", replacementRange: selectedRange())
            } else if modifiers == .shift, event.charactersIgnoringModifiers == "\r", !hasMarkedText() {
                // Shift+回车换行（Slack / ChatGPT / Telegram 的惯例）：回车是
                // 发送，换行要加修饰键；Ctrl+回车已经是换行，Shift+回车是
                // 更常用的那一个，以前没接住会直接把话发出去了。
                insertText("\n", replacementRange: selectedRange())
            } else {
                super.keyDown(with: event)
            }
        }
    }

    @MainActor
    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: ComposerTextView
        var updating = false
        private var lastHeight: CGFloat = 56

        init(_ parent: ComposerTextView) { self.parent = parent }

        func textDidChange(_ notification: Notification) {
            guard !updating, let editor = notification.object as? NSTextView else { return }
            parent.text = editor.string
            publishSelection(editor)
            publishHeight(editor)
        }

        /// 按内容算输入框高度：太矮写长口令憋屈，太高又挤占对话区，
        /// 56 到 180 之间自适应，超过 180 在框内滚动。高度没变时不回调，
        /// 免得父视图反复重算、和 SwiftUI 的布局来回推。
        func publishHeight(_ editor: NSTextView) {
            guard let layout = editor.layoutManager, let container = editor.textContainer else { return }
            layout.ensureLayout(for: container)
            let height = min(max(layout.usedRect(for: container).height, 56), 180)
            guard abs(height - lastHeight) > 0.5 else { return }
            lastHeight = height
            parent.onHeight?(height)
        }

        func textViewDidChangeSelection(_ notification: Notification) {
            guard !updating, let editor = notification.object as? NSTextView else { return }
            publishSelection(editor)
        }

        func textView(_ textView: NSTextView, doCommandBy commandSelector: Selector) -> Bool {
            guard !textView.hasMarkedText() else { return false }
            if commandSelector == #selector(NSResponder.insertNewline(_:)) {
                // 回车发送；提及建议打开时回车先选提及。Ctrl+回车和
                // Shift+回车换行，不走这里（keyDown 里直接插换行）。
                // 关掉回车发送时回车只换行：建议没接住就返回 false，
                // 交给 NSTextView 自己插换行，发送走 ⌘+回车。
                if parent.onCommand(commandSelector) { return true }
                guard parent.enterSends else { return false }
                parent.onSubmit()
                return true
            }
            return parent.onCommand(commandSelector)
        }

        private func publishSelection(_ editor: NSTextView) {
            let newValue = editor.hasMarkedText() ? nil : editor.selectedRange()
            if parent.selection != newValue { parent.selection = newValue }
        }
    }
}
