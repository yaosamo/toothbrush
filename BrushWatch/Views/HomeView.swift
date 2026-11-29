import SwiftUI

/// The pet's room: location background, the pet, poops to tap away, the gift box, and the main actions.
struct HomeView: View {
    @Environment(GameStore.self) private var store
    @State private var brushing = false
    @State private var giftOpen = false
    @State private var sheet: Sheet?
    @State private var speech: String?
    @State private var hop = false

    enum Sheet: String, Identifiable { case feed, wardrobe; var id: String { rawValue } }

    var body: some View {
        // Redraw every second so mood follows the clock (poops turning into anger).
        TimelineView(.periodic(from: .now, by: 1)) { ctx in
            let mood = store.mood(at: ctx.date)
            ZStack {
                background
                scene(mood: mood)
                VStack {
                    topBar(mood: mood)
                    Spacer()
                    actions
                }
                .padding(16)
            }
        }
        .foregroundStyle(Color.ink)
        .task {
            while !Task.isCancelled {
                store.tick()
                try? await Task.sleep(for: .seconds(1))
            }
        }
        .fullScreenCover(isPresented: $brushing) {
            BrushingView(plan: BrushingPlan(duration: store.rules.brushDuration)) { store.completeBrushing() }
        }
        .fullScreenCover(isPresented: $giftOpen) { GiftView() }
        .sheet(item: $sheet) { s in
            switch s {
            case .feed: FeedSheet { item in say("Munch munch! \(item.glyph ?? "")"); bounce() }
            case .wardrobe: WardrobeSheet()
            }
        }
    }

    // MARK: Scene

    private var background: some View {
        let loc = store.equipped(.location)
        return ZStack(alignment: .bottom) {
            (loc?.tint ?? Color(hex: "7CC86A")).opacity(0.55)
            Rectangle().fill((loc?.tint ?? Color(hex: "7CC86A")).opacity(0.9)).frame(height: 180)
                .overlay(alignment: .top) { Rectangle().fill(Color.ink).frame(height: 3) }
            // Placeholder: big location glyph until there's pixel art for each place.
            Text(loc?.glyph ?? "").font(.system(size: 160)).opacity(0.25)
                .frame(maxHeight: .infinity, alignment: .center).offset(y: -120)
        }
        .ignoresSafeArea()
    }

    private func scene(mood: PetMood) -> some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack {
                VStack(spacing: 10) {
                    Text(speech ?? mood.line).font(.pixel(14)).multilineTextAlignment(.center)
                        .padding(10).pixelPanel()
                    PetView(mood: mood,
                            headgear: store.equipped(.headgear),
                            shirt: store.equipped(.shirt),
                            bottoms: store.equipped(.bottoms),
                            accessory: store.equipped(.accessory))
                        .frame(width: w * 0.55)
                        .offset(y: hop ? -24 : 0)
                        .onTapGesture { bounce() }
                }
                .position(x: w / 2, y: h * 0.56)

                ForEach(store.state.poops) { p in
                    let angry = mood == .angry
                    PoopView(angry: angry)
                        .frame(width: 46)
                        .padding(14)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            withAnimation(.spring) { store.clean(p.id) }
                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                            if store.state.poops.isEmpty { say("Ahh, much better!") }
                        }
                        .position(x: p.x * w, y: p.y * h)
                        .transition(.scale.combined(with: .opacity))
                }

                if store.state.pendingGifts > 0 {
                    Button { giftOpen = true } label: {
                        GiftBoxView().frame(width: 74)
                            .overlay(alignment: .topTrailing) {
                                Text("\(store.state.pendingGifts)").font(.pixel(13)).padding(4).pixelPanel(.accent).offset(x: 8, y: -8)
                            }
                    }
                    .buttonStyle(.plain)
                    .phaseAnimator([0, -10]) { v, y in v.offset(y: y) } animation: { _ in .easeInOut(duration: 0.5) }
                    .position(x: w * 0.84, y: h * 0.3)
                }
            }
        }
    }

    // MARK: HUD

    private func topBar(mood: PetMood) -> some View {
        HStack {
            Label("\(store.state.brushCount)", systemImage: "sparkles")
                .font(.pixel(16)).padding(.horizontal, 12).padding(.vertical, 8).pixelPanel()
            Spacer()
            #if DEBUG
            debugMenu
            #endif
            Text(mood.rawValue.uppercased()).font(.pixel(13))
                .padding(.horizontal, 10).padding(.vertical, 8)
                .pixelPanel(mood == .angry ? Color(hex: "F28A7A") : mood == .uneasy ? Color(hex: "F5D88A") : Color(hex: "9AF0B0"))
        }
    }

    private var actions: some View {
        VStack(spacing: 14) {
            Button { brushing = true } label: {
                Label("BRUSH TEETH", systemImage: "mouth").frame(maxWidth: .infinity)
            }
            .buttonStyle(PixelButtonStyle())
            HStack(spacing: 14) {
                Button { sheet = .feed } label: { Label("FEED", systemImage: "fork.knife").frame(maxWidth: .infinity) }
                    .buttonStyle(PixelButtonStyle(fill: Color(hex: "9AF0B0")))
                Button { sheet = .wardrobe } label: { Label("DRESS", systemImage: "tshirt").frame(maxWidth: .infinity) }
                    .buttonStyle(PixelButtonStyle(fill: Color(hex: "C8B8FF")))
            }
        }
    }

    #if DEBUG
    private var debugMenu: some View {
        Menu {
            Button("Finish brushing now") { store.completeBrushing() }
            Button("Add gift") { store.debugGiveGift() }
            Button("Drop poop") { store.debugDropPoop() }
            Button("Make poops old (angry)") { store.debugAgePoops() }
            Button("Reset game", role: .destructive) { store.reset() }
        } label: {
            Image(systemName: "ladybug").font(.pixel(16)).padding(8).pixelPanel()
        }
    }
    #endif

    // MARK: Reactions

    private func say(_ text: String) {
        speech = text
        Task {
            try? await Task.sleep(for: .seconds(2.5))
            if speech == text { speech = nil }
        }
    }

    private func bounce() {
        withAnimation(.spring(duration: 0.2)) { hop = true }
        Task {
            try? await Task.sleep(for: .seconds(0.2))
            withAnimation(.spring(duration: 0.3)) { hop = false }
        }
    }
}
