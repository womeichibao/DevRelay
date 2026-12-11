import SwiftUI

extension View {
    func relayGlass<S: InsettableShape>(in shape: S, interactive: Bool = false) -> some View {
        modifier(RelayGlassSurface(shape: shape, interactive: interactive))
    }

    func relayAction(prominent: Bool = false) -> some View {
        buttonStyle(RelayActionStyle(prominent: prominent))
    }
}

private struct RelayActionStyle: ButtonStyle {
    @Environment(\.isEnabled) private var enabled
    @Environment(\.controlSize) private var controlSize
    let prominent: Bool

    func makeBody(configuration: Configuration) -> some View {
        let capsule = Capsule()
        let isPrimary = prominent && enabled
        let large = controlSize == .large || controlSize == .extraLarge
        configuration.label
            .font(.system(size: large ? 13 : 12, weight: .semibold))
            .foregroundStyle(isPrimary ? RelayPalette.paper : enabled ? RelayPalette.ink : RelayPalette.muted)
            .padding(.horizontal, large ? 15 : 12)
            .frame(minHeight: large ? 36 : 30)
            .background {
                if isPrimary {
                    capsule.fill(RelayPalette.ink)
                } else {
                    capsule.fill(RelayPalette.slip.opacity(0.4))
                        .relayGlass(in: capsule, interactive: enabled)
                        .overlay { capsule.strokeBorder(RelayPalette.line).allowsHitTesting(false) }
                }
            }
            .contentShape(capsule)
            .opacity(configuration.isPressed ? 0.74 : enabled ? 1 : 0.62)
    }
}

private struct RelayGlassSurface<S: InsettableShape>: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    let shape: S
    let interactive: Bool

    func body(content: Content) -> some View {
        if reduceTransparency {
            content
                .background(RelayPalette.slip, in: shape)
                .overlay { shape.strokeBorder(RelayPalette.line).allowsHitTesting(false) }
        } else if #available(macOS 26.0, *) {
            content
                .glassEffect(.regular.interactive(interactive), in: shape)
        } else {
            content
                .background(.regularMaterial, in: shape)
                .overlay { shape.strokeBorder(RelayPalette.line).allowsHitTesting(false) }
        }
    }
}

struct RelaySegment {
    var title: String
    var count: Int
}

struct RelaySegmentedControl: View {
    let first: RelaySegment
    let second: RelaySegment
    @Binding var showsSecond: Bool
    @Namespace private var lens
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    // Liquid Glass Slider 的透镜思路：切换时选中药丸先胀开再弹簧回弹，
    // 像按住的玻璃拇指张成透镜；减弱动效时不做胀开。
    @State private var lensOpen = false

    var body: some View {
        HStack(spacing: 2) {
            segment(first, selected: !showsSecond) { select(second: false) }
            segment(second, selected: showsSecond) { select(second: true) }
        }
        .padding(3)
        .background(RelayPalette.pane, in: Capsule())
        .overlay { Capsule().strokeBorder(RelayPalette.line).allowsHitTesting(false) }
        .accessibilityElement(children: .contain)
    }

    private func segment(_ segment: RelaySegment, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Text(segment.title)
                    .font(.system(size: 12, weight: .semibold))
                Text(segment.count.formatted())
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .monospacedDigit()
                    .foregroundStyle(RelayPalette.muted)
            }
            .lineLimit(1)
            .frame(maxWidth: .infinity)
            .frame(height: 29)
            .foregroundStyle(selected ? RelayPalette.ink : RelayPalette.muted)
            .background {
                if selected {
                    Capsule()
                        .fill(RelayPalette.slip.opacity(0.55))
                        .relayGlass(in: Capsule(), interactive: true)
                        .matchedGeometryEffect(id: "selection", in: lens)
                        .scaleEffect(x: 1, y: lensOpen ? 1.32 : 1)
                        .animation(.spring(response: 0.34, dampingFraction: 0.55), value: lensOpen)
                }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(segment.title)，\(segment.count) 张")
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func select(second: Bool) {
        if !reduceMotion {
            lensOpen = true
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(240))
                lensOpen = false
            }
        }
        withAnimation(reduceMotion ? nil : .smooth(duration: 0.25)) {
            showsSecond = second
        }
    }
}
