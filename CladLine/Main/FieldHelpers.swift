import SwiftUI

func numString(_ v: Double) -> String {
    if v == 0 { return "" }
    if v == v.rounded() { return String(Int(v)) }
    return String(format: "%.2f", v).replacingOccurrences(of: ".00", with: "")
}

/// A labeled numeric field bound straight to a Double in the model.
struct DecimalField: View {
    let label: String
    @Binding var value: Double
    var suffix: String? = nil
    var placeholder: String = "0"

    var body: some View {
        let proxy = Binding<String>(
            get: { numString(value) },
            set: { value = max(0, $0.asDouble) }
        )
        return CladField(label: label, placeholder: placeholder, text: proxy,
                         keyboard: .decimalPad, suffix: suffix)
    }
}

/// A labeled integer field bound to an Int in the model.
struct IntField: View {
    let label: String
    @Binding var value: Int
    var suffix: String? = nil

    var body: some View {
        let proxy = Binding<String>(
            get: { value == 0 ? "" : String(value) },
            set: { value = max(0, Int($0.filter { $0.isNumber }) ?? 0) }
        )
        return CladField(label: label, placeholder: "0", text: proxy,
                         keyboard: .numberPad, suffix: suffix)
    }
}

/// A stepper-style numeric control with - / + buttons.
struct StepRow: View {
    let label: String
    @Binding var value: Double
    var step: Double = 1
    var range: ClosedRange<Double> = 0...10000
    var suffix: String = ""

    var body: some View {
        HStack {
            Text(label).font(.system(size: 14, weight: .medium)).foregroundColor(CL.body)
            Spacer()
            Button(action: { value = max(range.lowerBound, value - step) }) {
                Image(systemName: "minus.circle.fill").font(.system(size: 24)).foregroundColor(CL.primary)
            }.buttonStyle(PressableStyle())
            Text("\(numString(value))\(suffix)")
                .font(.system(size: 15, weight: .bold)).foregroundColor(CL.title)
                .frame(minWidth: 64)
            Button(action: { value = min(range.upperBound, value + step) }) {
                Image(systemName: "plus.circle.fill").font(.system(size: 24)).foregroundColor(CL.action)
            }.buttonStyle(PressableStyle())
        }
    }
}

/// Row of three Keep / Clear / Open style secondary actions used on every screen.
struct ActionTriple<Dest: View>: View {
    let keepTitle: String
    let keep: () -> Void
    let clearTitle: String
    let clear: () -> Void
    let openTitle: String
    let destination: Dest

    init(keepTitle: String, keep: @escaping () -> Void,
         clearTitle: String, clear: @escaping () -> Void,
         openTitle: String, @ViewBuilder destination: () -> Dest) {
        self.keepTitle = keepTitle; self.keep = keep
        self.clearTitle = clearTitle; self.clear = clear
        self.openTitle = openTitle; self.destination = destination()
    }

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                GhostButton(title: keepTitle, icon: "tray.and.arrow.down") { keep() }
                GhostButton(title: clearTitle, icon: "xmark.circle", tint: CL.muted) { clear() }
            }
            NavigationLink(destination: destination) {
                HStack {
                    Text(openTitle).fontWeight(.semibold)
                    Image(systemName: "arrow.right")
                }
                .frame(maxWidth: .infinity).padding(.vertical, 13)
                .foregroundColor(CL.primary)
                .background(RoundedRectangle(cornerRadius: 12).fill(CL.primary.opacity(0.10)))
            }
            .buttonStyle(PressableStyle(scale: 0.98))
        }
    }
}
