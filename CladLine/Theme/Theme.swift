import SwiftUI

// MARK: - Color hex helper

extension Color {
    init(hex: String) {
        let s = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        var rgb: UInt64 = 0
        Scanner(string: s).scanHexInt64(&rgb)
        let r, g, b, a: Double
        if s.count == 8 {
            r = Double((rgb & 0xFF000000) >> 24) / 255
            g = Double((rgb & 0x00FF0000) >> 16) / 255
            b = Double((rgb & 0x0000FF00) >> 8) / 255
            a = Double(rgb & 0x000000FF) / 255
        } else {
            r = Double((rgb & 0xFF0000) >> 16) / 255
            g = Double((rgb & 0x00FF00) >> 8) / 255
            b = Double(rgb & 0x0000FF) / 255
            a = 1
        }
        self.init(.sRGB, red: r, green: g, blue: b, opacity: a)
    }
}

// Dynamic color that flips between a light and dark variant, driven by the
// active trait collection (so forcing preferredColorScheme repaints live).
private func dyn(_ light: String, _ dark: String) -> Color {
    Color(UIColor { trait in
        trait.userInterfaceStyle == .dark ? UIColor(Color(hex: dark)) : UIColor(Color(hex: light))
    })
}

// MARK: - Clad Line design system

enum CL {
    // Backgrounds (light-dominant, dark navy fallback)
    static let bg        = dyn("F3F8FD", "0E1726")
    static let bgAlt     = dyn("E7F0FB", "15213A")
    static let bgDepth   = dyn("DAE8F6", "08101C")

    // Cards
    static let card      = dyn("FFFFFF", "182740")
    static let cardHover = dyn("F4F9FE", "213354")
    static let border    = dyn("C9DCEF", "2C3F66")
    static let divider   = dyn("E2ECF7", "23365A")

    // Primary blue (constant across modes)
    static let primary   = Color(hex: "1F6FE0")
    static let primaryActive = Color(hex: "1557BC")
    static let primaryHi = Color(hex: "5C9BF0")

    // Action orange
    static let action    = Color(hex: "F77A1E")
    static let actionActive = Color(hex: "E0650C")
    static let actionHi  = Color(hex: "FF9A4D")

    // Secondary yellow
    static let secondary = Color(hex: "F6BE24")
    static let secondaryHi = Color(hex: "FFD862")

    // Semantic material colors
    static let wood      = Color(hex: "C8862F")   // cladding board
    static let batten    = Color(hex: "1F6FE0")   // batten / membrane
    static let ventGap   = Color(hex: "5C9BF0")   // vent cavity air
    static let trim      = Color(hex: "F77A1E")   // fixings / trims

    // Status
    static let ok        = Color(hex: "2FA85A")
    static let working   = Color(hex: "1F6FE0")
    static let warn      = Color(hex: "F6BE24")
    static let defect    = Color(hex: "EF4444")

    // Text
    static let title     = dyn("102A4A", "EAF1FF")
    static let body      = dyn("14315C", "DCE7FF")
    static let muted     = dyn("44587A", "A9BCDC")
    static let inactive  = dyn("8AA0BE", "647499")

    // Button label colors
    static let onAction  = Color(hex: "0E2440")
    static let onSecondary = Color(hex: "1A2E12")

    // Effects
    static let shadow    = Color(hex: "14315C").opacity(0.10)
    static let blueGlow  = Color(hex: "1F6FE0").opacity(0.18)
    static let orangeGlow = Color(hex: "F77A1E").opacity(0.26)
}
