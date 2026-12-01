import SwiftUI

/// A player's avatar: the pixel panda's head on their color.
struct ProfileAvatar: View {
    let profile: Profile
    var size: CGFloat = 44

    var body: some View {
        PixelSprite(rows: Panda.headSparkly, palette: Panda.palette)
            .padding(size * 0.12)
            .frame(width: size, height: size)
            .background(Rectangle().fill(Color(hex: profile.color)))
            .overlay(Rectangle().stroke(Color.ink, lineWidth: 2))
    }
}

/// "Who's brushing?": switch, add, rename and delete players.
struct ProfilesSheet: View {
    @Environment(ProfileStore.self) private var profiles
    @Environment(\.dismiss) private var dismiss

    private enum Naming: Identifiable {
        case add, rename(Profile)
        var id: String { if case .rename(let p) = self { p.id.uuidString } else { "add" } }
    }
    @State private var naming: Naming?
    @State private var nameText = ""
    @State private var deleting: Profile?

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("WHO'S BRUSHING?").font(.pixel(24))
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark").font(.system(size: 14, weight: .black))
                        .frame(width: 34, height: 34).pixelPanel()
                }
                .buttonStyle(.plain)
            }
            ScrollView {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 14) {
                    ForEach(profiles.profiles) { card($0) }
                    addCard
                }
                .padding(4)
            }
        }
        .padding(20)
        .foregroundStyle(Color.ink)
        .background(Color.paper.ignoresSafeArea())
        .alert(namingTitle, isPresented: Binding(get: { naming != nil }, set: { if !$0 { naming = nil } })) {
            TextField("Name", text: $nameText)
                .accessibilityIdentifier("profile.nameField")
            Button("OK") { commitName() }
            Button("Cancel", role: .cancel) { naming = nil }
        }
        .confirmationDialog(deleting.map { "Delete \($0.name)? Their pet and progress will be gone." } ?? "",
                            isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } }),
                            titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                if let d = deleting { profiles.delete(d.id) }
                deleting = nil
            }
        }
    }

    private var namingTitle: String {
        if case .rename(let p) = naming { return "Rename \(p.name)" }
        return "New player"
    }

    private func commitName() {
        switch naming {
        case .add:
            profiles.add(name: nameText)
            naming = nil
            dismiss()
        case .rename(let p):
            profiles.rename(p.id, to: nameText)
            naming = nil
        case nil:
            break
        }
    }

    private func card(_ p: Profile) -> some View {
        let current = p.id == profiles.currentID
        return VStack(spacing: 8) {
            ProfileAvatar(profile: p, size: 72)
            Text(p.name).font(.pixel(16)).lineLimit(1).minimumScaleFactor(0.6)
            Text("STREAK \(profiles.brushCount(of: p.id))").font(.pixel(11)).opacity(0.7)
            HStack(spacing: 8) {
                Button { nameText = p.name; naming = .rename(p) } label: {
                    Image(systemName: "pencil").font(.system(size: 12, weight: .black)).frame(width: 28, height: 24).pixelPanel()
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("profile.rename.\(p.name)")
                if profiles.profiles.count > 1 {
                    Button { deleting = p } label: {
                        Image(systemName: "trash").font(.system(size: 12, weight: .black)).frame(width: 28, height: 24).pixelPanel()
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("profile.delete.\(p.name)")
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .pixelPanel(current ? Color(hex: p.color) : .white)
        .overlay(alignment: .topTrailing) {
            if current { Text("PLAYING").font(.pixel(10)).foregroundStyle(.white).padding(.horizontal, 4).background(Color.ink).offset(x: 4, y: -6) }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            profiles.switchTo(p.id)
            dismiss()
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("profile.card.\(p.name)")
    }

    private var addCard: some View {
        Button { nameText = ""; naming = .add } label: {
            VStack(spacing: 8) {
                Image(systemName: "plus").font(.system(size: 30, weight: .black)).frame(width: 72, height: 72)
                Text("New player").font(.pixel(16))
            }
            .frame(maxWidth: .infinity, minHeight: 168)
            .padding(12)
            .pixelPanel(Color(hex: "EDE9E0"))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("profile.add")
    }
}
