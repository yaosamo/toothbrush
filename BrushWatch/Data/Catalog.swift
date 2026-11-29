import Foundation

/// All items in the game, loaded from `Catalog.json`. Add food, clothes or places by editing that file.
/// IDs are what the save file stores, so never rename or reuse one.
struct Catalog {
    let items: [Item]
    private let byID: [String: Item]
    private let byCategory: [ItemCategory: [Item]]

    init(items: [Item]) {
        self.items = items
        byID = Dictionary(items.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        byCategory = Dictionary(grouping: items, by: \.category)
    }

    subscript(id: String) -> Item? { byID[id] }

    func items(in category: ItemCategory) -> [Item] { byCategory[category] ?? [] }

    private struct File: Decodable { let items: [Item] }

    static func load(from url: URL) throws -> Catalog {
        Catalog(items: try JSONDecoder().decode(File.self, from: Data(contentsOf: url)).items)
    }

    static let bundled: Catalog = {
        guard let url = Bundle.main.url(forResource: "Catalog", withExtension: "json"),
              let catalog = try? load(from: url) else {
            assertionFailure("Catalog.json missing or invalid")
            return Catalog(items: [])
        }
        return catalog
    }()
}
