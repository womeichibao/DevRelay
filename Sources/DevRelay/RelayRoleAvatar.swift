import SwiftUI
import QuartzCore

struct RelayRoleAvatar: View {
    enum Presence {
        case still, present, working
    }

    let kind: RoleKind
    let size: CGFloat
    var presence: Presence = .still
    var reactsToHover = false

    @State private var pointer: CGPoint?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase

    private var motionAllowed: Bool { !reduceMotion && scenePhase == .active }

    var body: some View {
        Group {
            if let bot = ReferenceArtwork.bot(for: kind) {
                RoleBotArtwork(
                    bot: bot,
                    phaseOffset: stagger,
                    presence: presence,
                    pointer: reactsToHover ? pointer : nil,
                    motionAllowed: motionAllowed
                )
                .id(kind)
            } else {
                Image(systemName: kind.symbol)
                    .font(.system(size: size * 0.48, weight: .semibold))
                    .foregroundStyle(RelayPalette.accent)
            }
        }
        .frame(width: size, height: size)
        .contentShape(Rectangle())
        .overlay(alignment: .bottomTrailing) {
            if presence == .working {
                Circle()
                    .fill(RelayPalette.sent)
                    .padding(1.5)
                    .background(RelayPalette.paper, in: Circle())
                    .frame(width: size * 0.25, height: size * 0.25)
            }
        }
        .onContinuousHover { phase in
            guard reactsToHover, motionAllowed else { return }
            switch phase {
            case .active(let location):
                pointer = CGPoint(x: location.x / size - 0.5, y: location.y / size - 0.5)
            case .ended:
                pointer = nil
            }
        }
        .onChange(of: motionAllowed) { _, allowed in
            if !allowed { pointer = nil }
        }
        .accessibilityHidden(true)
    }

    private var stagger: Double {
        switch kind {
        case .business: 0
        case .developer: 0.7
        case .tester: 1.5
        case .fixer: 2.1
        case .requirement: 2.8
        }
    }
}

private struct RoleBotArtwork: NSViewRepresentable {
    let bot: ReferenceArtwork.Drawing
    let phaseOffset: Double
    let presence: RelayRoleAvatar.Presence
    let pointer: CGPoint?
    let motionAllowed: Bool

    func makeNSView(context: Context) -> BotLayerView {
        BotLayerView(bot: bot, phaseOffset: phaseOffset)
    }

    func updateNSView(_ view: BotLayerView, context: Context) {
        view.update(
            presence: motionAllowed ? presence : .still,
            pointer: motionAllowed ? pointer : nil,
            animateGaze: motionAllowed
        )
    }
}

private final class BotLayerView: NSView {
    private let drawing: ReferenceArtwork.Drawing
    private let phaseOffset: Double
    private let swayLayer = CALayer()
    private let gazeLayer = CALayer()
    private let blinkLayer = CALayer()
    private let shapes: [CAShapeLayer]

    private var presence: RelayRoleAvatar.Presence = .still
    private var pointer: CGPoint?
    private var layoutSize = CGSize.zero

    override var isFlipped: Bool { true }

    init(bot: ReferenceArtwork.Drawing, phaseOffset: Double) {
        drawing = bot
        self.phaseOffset = phaseOffset
        shapes = bot.parts.map { part in
            let shape = CAShapeLayer()
            shape.fillColor = part.color
            shape.fillRule = part.evenOdd ? .evenOdd : .nonZero
            return shape
        }
        super.init(frame: .zero)
        wantsLayer = true
        layer?.addSublayer(swayLayer)
        if let body = shapes.first { swayLayer.addSublayer(body) }
        swayLayer.addSublayer(gazeLayer)
        gazeLayer.addSublayer(blinkLayer)
        shapes.dropFirst().forEach { blinkLayer.addSublayer($0) }
    }

    required init?(coder: NSCoder) { nil }

    override func hitTest(_ point: NSPoint) -> NSView? { nil }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        updateBackingScale()
        updateMotion()
    }

    override func viewDidChangeBackingProperties() {
        super.viewDidChangeBackingProperties()
        updateBackingScale()
    }

    override func layout() {
        super.layout()
        guard bounds.size != layoutSize else { return }
        layoutSize = bounds.size
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        swayLayer.frame = bounds
        gazeLayer.bounds = bounds
        gazeLayer.position = CGPoint(x: bounds.midX, y: bounds.midY)
        blinkLayer.bounds = bounds
        blinkLayer.anchorPoint = drawing.eyeCenter
        blinkLayer.position = CGPoint(x: bounds.width * drawing.eyeCenter.x, y: bounds.height * drawing.eyeCenter.y)

        var scale = CGAffineTransform(scaleX: bounds.width, y: bounds.height)
        for (part, shape) in zip(drawing.parts, shapes) {
            shape.frame = bounds
            shape.path = part.path.copy(using: &scale)
        }
        updateGaze(animated: false)
        CATransaction.commit()

        swayLayer.removeAnimation(forKey: "sway")
        updateMotion()
    }

    func update(presence: RelayRoleAvatar.Presence, pointer: CGPoint?, animateGaze: Bool) {
        let swayChanged = presence != self.presence
        let gazeChanged = pointer != self.pointer
        self.presence = presence
        self.pointer = pointer

        if swayChanged { swayLayer.removeAnimation(forKey: "sway") }
        if gazeChanged || !animateGaze { updateGaze(animated: animateGaze) }
        updateMotion()
    }

    private func updateBackingScale() {
        let scale = window?.backingScaleFactor ?? 1
        for shape in shapes { shape.contentsScale = scale }
    }

    private func updateGaze(animated: Bool) {
        let gaze = pointer ?? .zero
        let transform = CGAffineTransform(
            translationX: min(max(gaze.x, -0.5), 0.5) * bounds.width * 0.06,
            y: min(max(gaze.y, -0.5), 0.5) * bounds.height * 0.06
        )
        let from = gazeLayer.presentation()?.transform ?? gazeLayer.transform
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        gazeLayer.setAffineTransform(transform)
        CATransaction.commit()
        gazeLayer.removeAnimation(forKey: "gaze")

        if animated, window != nil {
            let slide = CABasicAnimation(keyPath: "transform")
            slide.fromValue = NSValue(caTransform3D: from)
            slide.duration = 0.12
            slide.timingFunction = CAMediaTimingFunction(name: .easeOut)
            gazeLayer.add(slide, forKey: "gaze")
        }
    }

    private func updateMotion() {
        guard window != nil, layoutSize.width > 0 else {
            swayLayer.removeAnimation(forKey: "sway")
            blinkLayer.removeAnimation(forKey: "blink")
            return
        }
        if presence == .still {
            swayLayer.removeAnimation(forKey: "sway")
        } else if swayLayer.animation(forKey: "sway") == nil {
            let working = presence == .working
            let angle = (working ? 8.0 : 3.5) * .pi / 180
            let rise = layoutSize.height * (working ? 0.08 : 0.035)
            let rotation = sway(keyPath: "transform.rotation.z", amplitude: angle)
            let vertical = sway(keyPath: "transform.translation.y", amplitude: rise)
            let loop = CAAnimationGroup()
            loop.duration = working ? 1.7 : 4.8
            rotation.duration = loop.duration
            vertical.duration = loop.duration
            loop.animations = [rotation, vertical]
            loop.repeatCount = .infinity
            swayLayer.add(loop, forKey: "sway")
        }

        if presence == .still, pointer == nil {
            blinkLayer.removeAnimation(forKey: "blink")
        } else if blinkLayer.animation(forKey: "blink") == nil {
            let blink = CAKeyframeAnimation(keyPath: "transform.scale.y")
            blink.values = [1, 1, 0.16, 1, 1]
            blink.keyTimes = [0, 0.874, 0.895, 0.919, 1]
            blink.duration = 4.3
            blink.timeOffset = phaseOffset
            blink.repeatCount = .infinity
            blinkLayer.add(blink, forKey: "blink")
        }
    }

    private func sway(keyPath: String, amplitude: CGFloat) -> CAKeyframeAnimation {
        let animation = CAKeyframeAnimation(keyPath: keyPath)
        animation.values = [0, amplitude, 0, -amplitude, 0]
        animation.keyTimes = [0, 0.25, 0.5, 0.75, 1]
        animation.timingFunctions = [.easeOut, .easeIn, .easeOut, .easeIn].map(CAMediaTimingFunction.init(name:))
        return animation
    }
}

struct WelcomeBotRow: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false
    @State private var hovering = false

    // The landing page offsets are scaled to fit the native welcome panel.
    private let poses: [(y: CGFloat, angle: Double, rise: CGFloat)] = [
        (-12, -4, 56), (24, 3, 56), (-8, -3, 56),
        (22, 4, 56), (-12, 0, 56), (20, -4, 28),
        (-4, 3, 0), (16, -3, 0), (6, 4, 0),
    ]

    var body: some View {
        HStack(spacing: 8) {
            ForEach(Array(zip(ReferenceArtwork.welcome, poses).enumerated()), id: \.offset) { index, artwork in
                let (drawing, pose) = artwork
                Canvas { context, size in
                    let scale = CGAffineTransform(scaleX: size.width, y: size.height)
                    for part in drawing.parts {
                        let outline = Path(part.path).applying(scale)
                        context.fill(outline, with: .color(Color(cgColor: part.color)),
                                     style: FillStyle(eoFill: part.evenOdd))
                    }
                }
                .aspectRatio(1, contentMode: .fit)
                .frame(maxWidth: 52)
                .rotationEffect(.degrees(pose.angle))
                .opacity(appeared || reduceMotion ? 1 : 0)
                .offset(y: pose.y * 0.4 + offset(rise: pose.rise))
                .animation(reduceMotion ? nil : .easeOut(duration: 0.34).delay(Double(index) * 0.027),
                           value: appeared)
                .animation(reduceMotion ? nil : .easeOut(duration: 0.25), value: hovering)
            }
        }
        .frame(height: 86)
        .contentShape(Rectangle())
        .onHover { hovering = $0 }
        .onAppear { appeared = true }
        .accessibilityHidden(true)
    }

    private func offset(rise: CGFloat) -> CGFloat {
        guard !reduceMotion else { return 0 }
        return (appeared ? 0 : 16) - (hovering ? rise * 0.28 : 0)
    }
}
