import SwiftUI
import UIKit

// Placeholder pixel look: chunky monospaced type, hard black borders, offset shadows.
// Swap for a real pixel font and 9-slice sprites in the graphics pass.

extension Font {
    static func pixel(_ size: CGFloat) -> Font { .system(size: size, weight: .heavy, design: .monospaced) }
}

extension Color {
    init(hex: String) {
        var v: UInt64 = 0
        Scanner(string: hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))).scanHexInt64(&v)
        self.init(red: Double((v >> 16) & 0xFF) / 255, green: Double((v >> 8) & 0xFF) / 255, blue: Double(v & 0xFF) / 255)
    }

    static let ink = Color(hex: "1B1B2A")
    static let paper = Color(hex: "FFF6E0")
    static let accent = Color(hex: "FF8A3D")
}

extension Rarity {
    var color: Color {
        switch self {
        case .common: Color(hex: "B8B8C8")
        case .rare: Color(hex: "4A8CF0")
        case .epic: Color(hex: "A65CF0")
        case .legendary: Color(hex: "F2C230")
        }
    }
}

extension Item {
    var tint: Color { color.map(Color.init(hex:)) ?? rarity.color }
}

struct PixelPanel: ViewModifier {
    var fill: Color = .paper
    func body(content: Content) -> some View {
        content
            .background(fill)
            .overlay(Rectangle().stroke(Color.ink, lineWidth: 3))
            .background(Rectangle().fill(Color.ink).offset(x: 4, y: 4))
    }
}

extension View {
    func pixelPanel(_ fill: Color = .paper) -> some View { modifier(PixelPanel(fill: fill)) }
}

struct PixelButtonStyle: ButtonStyle {
    var fill: Color = .accent
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.pixel(16))
            .foregroundStyle(Color.ink)
            .padding(.horizontal, 14).padding(.vertical, 12)
            .background(fill)
            .overlay(Rectangle().stroke(Color.ink, lineWidth: 3))
            .background(Rectangle().fill(Color.ink).offset(x: configuration.isPressed ? 1 : 4, y: configuration.isPressed ? 1 : 4))
            .offset(x: configuration.isPressed ? 3 : 0, y: configuration.isPressed ? 3 : 0)
    }
}

/// Draws a pixel sprite from text rows: each character is one pixel, looked up in `palette`; unknown = transparent.
struct PixelSprite: View {
    let rows: [String]
    let palette: [Character: Color]

    var body: some View {
        let w = rows.map(\.count).max() ?? 0
        Canvas { ctx, size in
            let px = min(size.width / CGFloat(w), size.height / CGFloat(rows.count))
            let ox = (size.width - px * CGFloat(w)) / 2, oy = (size.height - px * CGFloat(rows.count)) / 2
            for (y, row) in rows.enumerated() {
                for (x, ch) in row.enumerated() {
                    guard let c = palette[ch] else { continue }
                    // Slight overlap avoids hairline seams between pixels.
                    ctx.fill(Path(CGRect(x: ox + CGFloat(x) * px, y: oy + CGFloat(y) * px, width: px + 0.5, height: px + 0.5)), with: .color(c))
                }
            }
        }
        .aspectRatio(CGFloat(w) / CGFloat(max(rows.count, 1)), contentMode: .fit)
    }
}

/// An item's picture: its pixel sprite from the asset catalog if there is one, otherwise the placeholder glyph.
struct ItemIcon: View {
    let item: Item
    var size: CGFloat = 44

    var body: some View {
        Group {
            if let name = item.sprite, UIImage(named: name) != nil {
                Image(name).interpolation(.none).resizable().scaledToFit()
            } else {
                Text(item.glyph ?? item.effect ?? (item.category == .action ? "⭐" : String(item.name.prefix(1))))
                    .font(.system(size: size * 0.62))
                    .minimumScaleFactor(0.3)
            }
        }
        .frame(width: size, height: size)
    }
}
