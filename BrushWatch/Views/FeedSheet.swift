import SwiftUI

/// The pantry. Tapping a food feeds the pet, unless it's angry or full.
struct FeedSheet: View {
    @Environment(GameStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let onFed: (Item) -> Void

    var body: some View {
        VStack(spacing: 14) {
            Text("PANTRY").font(.pixel(24)).padding(.top, 20)
            if let warning {
                Text(warning).font(.pixel(14)).multilineTextAlignment(.center)
                    .padding(10).frame(maxWidth: .infinity).pixelPanel(Color(hex: "F5B8A8"))
            }
            if store.pantry.isEmpty {
                Spacer()
                Text("No food yet.\nBrush your teeth to earn gifts!").font(.pixel(16)).multilineTextAlignment(.center)
                Spacer()
            } else {
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 84), spacing: 12)], spacing: 12) {
                        ForEach(store.pantry, id: \.item.id) { entry in
                            Button { feed(entry.item) } label: {
                                VStack(spacing: 4) {
                                    ItemIcon(item: entry.item, size: 44)
                                    Text(entry.item.name).font(.pixel(10)).lineLimit(1).minimumScaleFactor(0.6)
                                    Text("x\(entry.count)").font(.pixel(12))
                                }
                                .frame(maxWidth: .infinity).padding(6)
                                .pixelPanel(entry.item.rarity == .common ? .paper : entry.item.rarity.color.opacity(0.5))
                            }
                            .buttonStyle(.plain)
                            .disabled(warning != nil)
                        }
                    }
                    .padding(6)
                }
            }
        }
        .padding(.horizontal, 16)
        .foregroundStyle(Color.ink)
        .background(Color(hex: "FFF0D8"))
    }

    private var warning: String? {
        switch store.canFeed() {
        case .angry: "I'm too grumpy to eat!\nClean up the poop first."
        case .full: "I'm full! Let me digest first."
        default: nil
        }
    }

    private func feed(_ item: Item) {
        if store.feed(item.id) == .ate {
            onFed(item)
            dismiss()
        }
    }
}
