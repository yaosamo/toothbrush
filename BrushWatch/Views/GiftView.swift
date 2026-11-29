import SwiftUI
import UIKit

/// Tap the box to open a gift and see what's inside. Can open several in a row.
struct GiftView: View {
    @Environment(GameStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var rewards: [Reward]?
    @State private var shake = false

    var body: some View {
        VStack(spacing: 24) {
            if let rewards {
                Text("YOU GOT").font(.pixel(28))
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 14)], spacing: 14) {
                    ForEach(Array(rewards.enumerated()), id: \.element.id) { i, r in
                        RewardCard(reward: r)
                            .transition(.scale.combined(with: .opacity).animation(.spring.delay(Double(i) * 0.15)))
                    }
                }
                HStack(spacing: 14) {
                    if store.state.pendingGifts > 0 {
                        Button("Open next (\(store.state.pendingGifts))") { withAnimation { self.rewards = nil } }
                            .buttonStyle(PixelButtonStyle(fill: Color(hex: "9AD8F2")))
                    }
                    Button("Done") { dismiss() }.buttonStyle(PixelButtonStyle())
                }
            } else {
                Text("TAP TO OPEN").font(.pixel(24))
                GiftBoxView()
                    .frame(width: 180)
                    .rotationEffect(.degrees(shake ? 6 : -6))
                    .animation(.easeInOut(duration: 0.12).repeatForever(), value: shake)
                    .onAppear { shake = true }
                    .onTapGesture(perform: open)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(hex: "FFE7A8"))
        .foregroundStyle(Color.ink)
    }

    private func open() {
        guard let r = store.openGift() else { dismiss(); return }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        withAnimation { rewards = r }
    }
}

struct RewardCard: View {
    let reward: Reward
    var body: some View {
        VStack(spacing: 6) {
            ItemIcon(item: reward.item, size: 52)
            Text(reward.item.name).font(.pixel(12)).multilineTextAlignment(.center).lineLimit(2)
            Text(reward.item.category == .food ? "x\(reward.quantity)" : reward.item.category.title.uppercased())
                .font(.pixel(11))
        }
        .frame(maxWidth: .infinity, minHeight: 120)
        .padding(6)
        .pixelPanel(reward.item.rarity.color.opacity(0.55))
        .overlay(alignment: .topTrailing) {
            if reward.isNew {
                Text("NEW").font(.pixel(10)).padding(3).pixelPanel(.accent).offset(x: 6, y: -8)
            }
        }
    }
}
