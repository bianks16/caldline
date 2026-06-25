import SwiftUI

// MARK: - Press feedback button style (spring scale on tap)

struct PressableStyle: ButtonStyle {
    var scale: CGFloat = 0.96
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1)
            .animation(.spring(response: 0.35, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

// MARK: - Buttons

struct PrimaryButton: View {
    let title: String
    var icon: String? = nil
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon = icon { Image(systemName: icon) }
                Text(title).fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .foregroundColor(.white)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(CL.primary)
                    .shadow(color: CL.blueGlow, radius: 10, x: 0, y: 5)
            )
        }
        .buttonStyle(PressableStyle())
    }
}

struct ActionButton: View {
    let title: String
    var icon: String? = nil
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon = icon { Image(systemName: icon) }
                Text(title).fontWeight(.bold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .foregroundColor(CL.onAction)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(CL.action)
                    .shadow(color: CL.orangeGlow, radius: 12, x: 0, y: 6)
            )
        }
        .buttonStyle(PressableStyle())
    }
}

struct SecondaryButton: View {
    let title: String
    var icon: String? = nil
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 7) {
                if let icon = icon { Image(systemName: icon) }
                Text(title).fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .foregroundColor(CL.onSecondary)
            .background(RoundedRectangle(cornerRadius: 12).fill(CL.secondary))
        }
        .buttonStyle(PressableStyle())
    }
}

/// Outlined neutral button used for "Keep / Clear / Open …" secondary rows.
struct GhostButton: View {
    let title: String
    var icon: String? = nil
    var tint: Color = CL.primary
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let icon = icon { Image(systemName: icon) }
                Text(title).fontWeight(.medium)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .foregroundColor(tint)
            .background(RoundedRectangle(cornerRadius: 12).fill(CL.card))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(CL.border, lineWidth: 1))
        }
        .buttonStyle(PressableStyle())
    }
}

// MARK: - Card container

struct CladCard<Content: View>: View {
    var padding: CGFloat = 16
    let content: Content
    init(padding: CGFloat = 16, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }
    var body: some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(CL.card)
                    .shadow(color: CL.shadow, radius: 14, x: 0, y: 8)
            )
            .overlay(RoundedRectangle(cornerRadius: 18).stroke(CL.border, lineWidth: 1))
    }
}

// MARK: - Section header

struct SectionHeader: View {
    let title: String
    var subtitle: String? = nil
    var icon: String? = nil
    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 8) {
                if let icon = icon {
                    Image(systemName: icon).foregroundColor(CL.primary)
                }
                Text(title)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(CL.title)
            }
            if let subtitle = subtitle {
                Text(subtitle)
                    .font(.system(size: 13))
                    .foregroundColor(CL.muted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Labeled text field

struct CladField: View {
    let label: String
    var placeholder: String = ""
    @Binding var text: String
    var keyboard: UIKeyboardType = .default
    var suffix: String? = nil
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label.uppercased())
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(CL.muted)
            HStack {
                TextField(placeholder, text: $text)
                    .keyboardType(keyboard)
                    .foregroundColor(CL.title)
                if let suffix = suffix {
                    Text(suffix).font(.system(size: 13, weight: .medium)).foregroundColor(CL.inactive)
                }
            }
            .padding(.horizontal, 13)
            .padding(.vertical, 12)
            .background(RoundedRectangle(cornerRadius: 11).fill(CL.bgAlt))
            .overlay(RoundedRectangle(cornerRadius: 11).stroke(CL.border, lineWidth: 1))
        }
    }
}

// MARK: - Selectable chip

struct CladChip: View {
    let title: String
    var icon: String? = nil
    let selected: Bool
    var tint: Color = CL.primary
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let icon = icon { Image(systemName: icon).font(.system(size: 12, weight: .semibold)) }
                Text(title).font(.system(size: 14, weight: .semibold))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .foregroundColor(selected ? .white : CL.body)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(selected ? tint : CL.bgAlt)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(selected ? tint : CL.border, lineWidth: 1)
            )
        }
        .buttonStyle(PressableStyle(scale: 0.94))
    }
}

// MARK: - Status pill

struct StatusPill: View {
    let text: String
    let color: Color
    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 10, weight: .bold))
            .foregroundColor(color)
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .background(Capsule().fill(color.opacity(0.16)))
    }
}

// MARK: - Result stat tile

struct ResultStat: View {
    let value: String
    let label: String
    var color: Color = CL.primary
    var icon: String? = nil
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let icon = icon {
                Image(systemName: icon).font(.system(size: 14, weight: .bold)).foregroundColor(color)
            }
            Text(value)
                .font(.system(size: 22, weight: .heavy))
                .foregroundColor(CL.title)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            Text(label.uppercased())
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(CL.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(13)
        .background(RoundedRectangle(cornerRadius: 14).fill(CL.bgAlt))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(color.opacity(0.25), lineWidth: 1)
        )
    }
}

// MARK: - Toolbar of secondary actions (Keep / Clear / Open …)

struct InfoRow: View {
    let label: String
    let value: String
    var color: Color = CL.body
    var body: some View {
        HStack {
            Text(label).font(.system(size: 14)).foregroundColor(CL.muted)
            Spacer()
            Text(value).font(.system(size: 14, weight: .semibold)).foregroundColor(color)
        }
    }
}

// Dismiss keyboard helper
extension View {
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
