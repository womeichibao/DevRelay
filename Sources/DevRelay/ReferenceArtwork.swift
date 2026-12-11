import AppKit

@MainActor
enum ReferenceArtwork {
    private struct Collection: Decodable {
        let roles: [String: Drawing]
        let welcome: [Drawing]
    }

    struct Drawing: Decodable {
        let parts: [Part]
        let eyeX: CGFloat?
        let eyeY: CGFloat?

        var eyeCenter: CGPoint {
            CGPoint(x: eyeX ?? 0.5, y: eyeY ?? 0.5)
        }
    }

    struct Part: Decodable {
        let path: CGPath
        let color: CGColor
        let evenOdd: Bool

        private enum CodingKeys: String, CodingKey { case path, color, evenOdd }

        init(from decoder: Decoder) throws {
            let values = try decoder.container(keyedBy: CodingKeys.self)
            let rgb = try values.decode(UInt32.self, forKey: .color)
            color = NSColor(
                srgbRed: CGFloat((rgb >> 16) & 255) / 255,
                green: CGFloat((rgb >> 8) & 255) / 255,
                blue: CGFloat(rgb & 255) / 255,
                alpha: 1
            ).cgColor
            evenOdd = try values.decode(Bool.self, forKey: .evenOdd)

            let commands = try values.decode([[CGFloat]].self, forKey: .path)
            let outline = CGMutablePath()
            for command in commands {
                func point(_ index: Int) -> CGPoint {
                    CGPoint(x: command[index], y: command[index + 1])
                }

                switch (command.first, command.count) {
                case (0, 3): outline.move(to: point(1))
                case (1, 3): outline.addLine(to: point(1))
                case (2, 7): outline.addCurve(to: point(5), control1: point(1), control2: point(3))
                case (3, 5): outline.addQuadCurve(to: point(3), control: point(1))
                case (4, 1): outline.closeSubpath()
                default:
                    throw DecodingError.dataCorruptedError(
                        forKey: .path, in: values, debugDescription: "Invalid avatar path command."
                    )
                }
            }
            path = outline
        }
    }

    static func bot(for kind: RoleKind) -> Drawing? { artwork?.roles[kind.rawValue] }
    static var welcome: [Drawing] { artwork?.welcome ?? [] }

    // The bundled paths and colors come from the SVG artwork at https://grok.com/product/bot.
    private static let artwork: Collection? = {
        let resources = Bundle.main.bundleURL.pathExtension == "app" ? Bundle.main : Bundle.module
        guard let url = resources.url(forResource: "bot-artwork", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(Collection.self, from: data)
    }()
}
