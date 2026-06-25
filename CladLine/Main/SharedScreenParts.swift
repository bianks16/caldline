import SwiftUI

// MARK: - Active wall picker (used on engine tabs)

struct ActiveWallPicker: View {
    @EnvironmentObject var store: AppStore
    var body: some View {
        Menu {
            ForEach(store.walls) { w in
                Button(action: { store.activeWallID = w.id }) {
                    Label("\(w.title) — \(w.projectName)", systemImage: store.activeWallID == w.id ? "checkmark" : "square")
                }
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "square.split.2x2").foregroundColor(CL.primary)
                VStack(alignment: .leading, spacing: 1) {
                    Text(store.activeWall?.title ?? "No wall")
                        .font(.system(size: 15, weight: .bold)).foregroundColor(CL.title)
                    Text(store.activeWall?.projectName ?? "Create one in Walls")
                        .font(.system(size: 11)).foregroundColor(CL.muted)
                }
                Spacer()
                Image(systemName: "chevron.up.chevron.down").font(.system(size: 12)).foregroundColor(CL.muted)
            }
            .padding(12)
            .background(RoundedRectangle(cornerRadius: 14).fill(CL.card))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(CL.border, lineWidth: 1))
        }
    }
}

// MARK: - Tool card for hub navigation

struct ToolCard<Destination: View>: View {
    let title: String
    let subtitle: String
    let icon: String
    var tint: Color = CL.primary
    var badge: String? = nil
    let destination: Destination

    init(title: String, subtitle: String, icon: String, tint: Color = CL.primary,
         badge: String? = nil, @ViewBuilder destination: () -> Destination) {
        self.title = title; self.subtitle = subtitle; self.icon = icon
        self.tint = tint; self.badge = badge; self.destination = destination()
    }

    var body: some View {
        NavigationLink(destination: destination) {
            HStack(spacing: 13) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12).fill(tint.opacity(0.14)).frame(width: 46, height: 46)
                    Image(systemName: icon).font(.system(size: 19, weight: .semibold)).foregroundColor(tint)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.system(size: 16, weight: .bold)).foregroundColor(CL.title)
                    Text(subtitle).font(.system(size: 12)).foregroundColor(CL.muted).lineLimit(2)
                }
                Spacer()
                if let badge = badge {
                    Text(badge).font(.system(size: 12, weight: .bold)).foregroundColor(tint)
                }
                Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundColor(CL.inactive)
            }
            .padding(13)
            .background(RoundedRectangle(cornerRadius: 16).fill(CL.card))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(CL.border, lineWidth: 1))
        }
        .buttonStyle(PressableStyle(scale: 0.98))
    }
}

// MARK: - Empty state

struct EmptyWallsState: View {
    var message: String = "No wall yet"
    var hint: String = "Add a wall on the Walls tab to start planning the cladding."
    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle().fill(CL.primary.opacity(0.12)).frame(width: 90, height: 90)
                Image(systemName: "square.split.2x2").font(.system(size: 36, weight: .semibold)).foregroundColor(CL.primary)
            }
            Text(message).font(.system(size: 18, weight: .bold)).foregroundColor(CL.title)
            Text(hint).font(.system(size: 14)).foregroundColor(CL.muted)
                .multilineTextAlignment(.center).padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Screen header used inside scrolls

struct ScreenTitle: View {
    let title: String
    var subtitle: String? = nil
    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.system(size: 26, weight: .heavy)).foregroundColor(CL.title)
            if let s = subtitle {
                Text(s).font(.system(size: 14)).foregroundColor(CL.muted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Save confirmation toast

struct SaveToast: View {
    let text: String
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
            Text(text).fontWeight(.semibold)
        }
        .foregroundColor(.white)
        .padding(.horizontal, 18).padding(.vertical, 12)
        .background(Capsule().fill(CL.ok))
        .shadow(color: CL.shadow, radius: 8, y: 4)
    }
}

// Convenience modifier to present a transient toast
struct ToastModifier: ViewModifier {
    @Binding var show: Bool
    let text: String
    func body(content: Content) -> some View {
        ZStack {
            content
            if show {
                VStack {
                    Spacer()
                    SaveToast(text: text).padding(.bottom, 90)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                        withAnimation { show = false }
                    }
                }
            }
        }
    }
}

extension View {
    func toast(_ show: Binding<Bool>, text: String) -> some View {
        modifier(ToastModifier(show: show, text: text))
    }
}
