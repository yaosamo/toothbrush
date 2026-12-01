import SwiftUI
import UIKit

/// A gift box that falls from the top of the screen and lands in front of the pet, then wobbles until tapped.
struct DroppingGift: View {
    /// How far above its resting spot it starts.
    let fallFrom: CGFloat
    let count: Int
    var rainbow = false
    let onTap: () -> Void
    @State private var landed = false

    var body: some View {
        GiftBoxView(rainbow: rainbow)
            .frame(width: rainbow ? 100 : 84)
            .overlay(alignment: .topTrailing) {
                if count > 1 {
                    Text("\(count)").font(.pixel(13)).padding(4).pixelPanel(.accent).offset(x: 8, y: -8)
                }
            }
            .phaseAnimator([-4.0, 4.0]) { v, angle in
                v.rotationEffect(.degrees(landed ? angle : 0), anchor: .bottom)
            } animation: { _ in .easeInOut(duration: 0.35) }
            .offset(y: landed ? 0 : -fallFrom)
            .contentShape(Rectangle())
            .onTapGesture(perform: onTap)
            .onAppear {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.45)) { landed = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                    UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                }
            }
    }
}

/// What came out of the gift, shown over the home screen.
struct GiftOverlay: View {
    let rewards: [Reward]
    var rainbow = false
    let onCollect: () -> Void
    @State private var shown = false

    var body: some View {
        ZStack {
            Color.black.opacity(shown ? 0.45 : 0).ignoresSafeArea()
                .onTapGesture(perform: onCollect)
            VStack(spacing: 16) {
                Text(rainbow ? "RAINBOW BOX!" : "YOU GOT!").font(.pixel(26))
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: 12)], spacing: 12) {
                    ForEach(Array(rewards.enumerated()), id: \.element.id) { i, r in
                        RewardCard(reward: r)
                            .scaleEffect(shown ? 1 : 0.2)
                            .opacity(shown ? 1 : 0)
                            .animation(.spring(response: 0.4, dampingFraction: 0.6).delay(0.1 + Double(i) * 0.12), value: shown)
                    }
                }
                Button("Collect", action: onCollect).buttonStyle(PixelButtonStyle())
            }
            .padding(18)
            .pixelPanel(Color(hex: "FFE7A8"))
            .padding(22)
            .scaleEffect(shown ? 1 : 0.6)
            .animation(.spring(response: 0.35, dampingFraction: 0.7), value: shown)
        }
        .foregroundStyle(Color.ink)
        .onAppear {
            shown = true
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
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
