import Foundation

/// Every kind of thing a gift can contain. Wearables and `.location` are equipment slots:
/// the pet wears one item per slot, and the `.location` slot is the scene background.
/// `.action` items are tricks the pet can perform once unlocked.
enum ItemCategory: String, Codable, CaseIterable, Identifiable {
    case food, headgear, shirt, bottoms, accessory, location, action

    var id: String { rawValue }

    var title: String {
        switch self {
        case .food: "Food"
        case .headgear: "Hats"
        case .shirt: "Shirts"
        case .bottoms: "Pants"
        case .accessory: "Gear"
        case .location: "Places"
        case .action: "Tricks"
        }
    }

    /// Slots the player can equip, in wardrobe tab order.
    static let slots: [ItemCategory] = [.headgear, .shirt, .bottoms, .accessory, .location]

    /// Slots worn by the pet (the Dress drawer's tabs). Locations have their own drawer.
    static let wearables: [ItemCategory] = [.headgear, .shirt, .bottoms, .accessory]

    /// Collected once and kept forever (everything but food).
    static let unlockables: [ItemCategory] = slots + [.action]
}

enum Rarity: String, Codable, CaseIterable, Comparable {
    case common, rare, epic, legendary

    /// Relative chance of being picked for a gift. Tune here.
    var weight: Double {
        switch self {
        case .common: 100
        case .rare: 25
        case .epic: 8
        case .legendary: 2
        }
    }

    static func < (a: Rarity, b: Rarity) -> Bool {
        allCases.firstIndex(of: a)! < allCases.firstIndex(of: b)!
    }
}

/// One catalog entry. Static data: ownership lives in `GameState`.
struct Item: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let category: ItemCategory
    let rarity: Rarity
    /// Placeholder art (an emoji) until the pixel sprites exist.
    var glyph: String?
    /// Hex color, used to tint clothing and location backgrounds in the placeholder art.
    var color: String?
    /// Name of the pixel-art image in the asset catalog. Placeholder art is drawn when it's missing.
    var sprite: String?
    /// Tricks only: how the pet moves (`PetMotion` raw value) and the emoji that pops out.
    var motion: String?
    var effect: String?
    /// Tricks only: which recorded sound plays (`Sounds.Kind`). Missing = a silly voice.
    var sound: String?
}
