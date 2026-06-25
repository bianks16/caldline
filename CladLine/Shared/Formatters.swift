import Foundation

enum Fmt {
    /// One/zero decimal length in meters, with unit suffix from settings handled at call site.
    static func len(_ meters: Double) -> String {
        String(format: meters < 10 ? "%.2f" : "%.1f", meters)
    }
    static func len1(_ meters: Double) -> String {
        String(format: "%.1f", meters)
    }
    static func area(_ m2: Double) -> String {
        String(format: m2 < 10 ? "%.2f" : "%.1f", m2)
    }
    static func mm(_ v: Double) -> String { "\(Int(v.rounded()))" }
    static func int(_ v: Double) -> String { "\(Int(v.rounded()))" }

    static func money(_ v: Double, currency: String) -> String {
        let n = NumberFormatter()
        n.numberStyle = .decimal
        n.maximumFractionDigits = 0
        n.groupingSeparator = ","
        let s = n.string(from: NSNumber(value: v.rounded())) ?? "\(Int(v))"
        return "\(currency)\(s)"
    }

    static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .none
        return f
    }()

    static func date(_ d: Date) -> String { dateFormatter.string(from: d) }

    static let dateTimeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f
    }()
    static func dateTime(_ d: Date) -> String { dateTimeFormatter.string(from: d) }
}

extension String {
    /// Parse a user-entered number tolerantly (commas, spaces).
    var asDouble: Double {
        Double(replacingOccurrences(of: ",", with: ".")
            .trimmingCharacters(in: .whitespaces)) ?? 0
    }
}
