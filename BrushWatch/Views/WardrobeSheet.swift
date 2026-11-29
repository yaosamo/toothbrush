import SwiftUI

/// Dress the pet and pick the location. Locked items show as "?" so players see what's left to collect.
struct WardrobeSheet: View {
    @Environment(GameStore.self) private var store
    @State private var slot: ItemCategory = .headgear

    var body: some View {
        let items = store.catalog.items(in: slot)
        let owned = items.filter(store.isUnlocked).count
        VStack(spacing: 12) {
            PetView(mood: store.mood,
                    headgear: store.equipped(.headgear),
                    shirt: store.equipped(.shirt),
                    bottoms: store.equipped(.bottoms),
                    accessory: store.equipped(.accessory))
                .frame(height: 140)
                .padding(.top, 34)

            HStack(spacing: 6) {
                ForEach(ItemCategory.slots) { s in
                    Button { slot = s } label: {
                        Text(s.title).font(.pixel(12)).lineLimit(1).minimumScaleFactor(0.7)
                            .frame(maxWidth: .infinity).padding(.vertical, 8)
                            .pixelPanel(s == slot ? .accent : .paper)
                    }
                    .buttonStyle(.plain)
                }
            }

            Text("\(owned)/\(items.count) collected").font(.pixel(12))

            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 80), spacing: 12)], spacing: 12) {
                    ForEach(items) { item in cell(item) }
                }
                .padding(6)
            }
        }
        .padding(.horizontal, 16)
        .foregroundStyle(Color.ink)
        .background(Color(hex: "E8E0FF"))
    }

    private func cell(_ item: Item) -> some View {
        let unlocked = store.isUnlocked(item)
        let on = store.equipped(item.category)?.id == item.id
        return Button { store.toggle(item) } label: {
            VStack(spacing: 4) {
                if unlocked {
                    ItemIcon(item: item, size: 40)
                    Text(item.name).font(.pixel(10)).lineLimit(1).minimumScaleFactor(0.6)
                } else {
                    Text("?").font(.pixel(30)).frame(height: 40)
                    Text(item.rarity.rawValue).font(.pixel(10))
                }
            }
            .frame(maxWidth: .infinity).padding(6)
            .pixelPanel(on ? .accent : unlocked ? .paper : Color(hex: "9A9AAA"))
            .overlay(alignment: .topTrailing) {
                if on { Text("ON").font(.pixel(9)).padding(2).pixelPanel(Color(hex: "9AF0B0")).offset(x: 4, y: -6) }
            }
        }
        .buttonStyle(.plain)
        .disabled(!unlocked)
    }
}
