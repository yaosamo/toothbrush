import CoreText
import SwiftUI
import UIKit

// Pixel look: Press Start 2P everywhere, hard black borders, offset shadows.

/// Press Start 2P (SIL Open Font License, see Fonts/OFL.txt), registered at launch.
enum PixelFont {
    /// PostScript name read from the font file, so it's right whatever the file calls itself.
    static let name: String = {
        guard let url = Bundle.main.url(forResource: "PressStart2P-Regular", withExtension: "ttf") else { return "PressStart2P-Regular" }
        CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        let descriptors = CTFontManagerCreateFontDescriptorsFromURL(url as CFURL) as? [CTFontDescriptor] ?? []
        return descriptors.first.flatMap { CTFontDescriptorCopyAttribute($0, kCTFontNameAttribute) as? String } ?? "PressStart2P-Regular"
    }()

    /// Press Start 2P is much wider than a normal font at the same point size; sizes across the app
    /// were set for a regular-width font, so they're scaled to keep the same footprint.
    static let scale: CGFloat = 0.68
}

extension Font {
    /// The game's pixel font. (It has one weight; `weight` is kept for call sites and ignored.)
    static func pixel(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        // Never below 8 pt: the size Press Start 2P is drawn for, and the smallest that stays readable.
        .custom(PixelFont.name, size: max(8, (size * PixelFont.scale).rounded()))
    }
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

/// Fills are shapes, not plain colors: a plain color background next to the status bar bleeds up into it.
struct PixelPanel: ViewModifier {
    var fill: Color = .paper
    func body(content: Content) -> some View {
        content
            .background(Rectangle().fill(fill))
            .overlay(Rectangle().stroke(Color.ink, lineWidth: 3))
            .background(Rectangle().fill(Color.ink).offset(x: 4, y: 4))
    }
}

extension View {
    func pixelPanel(_ fill: Color = .paper) -> some View { modifier(PixelPanel(fill: fill)) }
}

struct PixelButtonStyle: ButtonStyle {
    var fill: Color = .accent
    /// Tighter padding and type, for a row of several buttons.
    var compact = false
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.pixel(compact ? 15 : 18))
            .lineLimit(1).minimumScaleFactor(0.7)
            .foregroundStyle(Color.ink)
            .padding(.horizontal, compact ? 4 : 14).padding(.vertical, 12)
            .background(Rectangle().fill(fill))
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
    /// Locked: drawn as a dark silhouette (places as a dark, grey thumbnail).
    var silhouette = false

    var body: some View {
        Group {
            if let name = item.sprite, UIImage(named: name) != nil {
                if item.category == .location {
                    // Thumbnail of the scene around its floor line.
                    Image(name).interpolation(.none).resizable().scaledToFill()
                        .frame(width: size, height: size, alignment: .center).clipped()
                        .saturation(silhouette ? 0 : 1)
                        .brightness(silhouette ? -0.55 : 0)
                } else if silhouette {
                    // The sprite's shape in solid ink.
                    Image(name).renderingMode(.template).interpolation(.none).resizable().scaledToFit()
                        .foregroundStyle(Color.ink.opacity(0.85))
                } else {
                    Image(name).interpolation(.none).resizable().scaledToFit()
                }
            } else if silhouette {
                PixelIconView(icon: .star, size: size * 0.6).colorMultiply(.black).opacity(0.85)
            } else {
                // Every item has pixel art; this only shows if an image goes missing.
                PixelIconView(icon: .star, size: size * 0.6)
            }
        }
        .frame(width: size, height: size)
    }
}
