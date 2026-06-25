import SwiftUI

/// Finger-drawn signature pad (Path + DragGesture). Exports a PNG.
struct SignaturePad: View {
    @Binding var signatureData: Data?
    @State private var lines: [[CGPoint]] = []
    @State private var current: [CGPoint] = []

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 14).fill(Color.white)
                RoundedRectangle(cornerRadius: 14).stroke(CL.border, lineWidth: 1)

                // baseline
                GeometryReader { geo in
                    Path { p in
                        let y = geo.size.height * 0.72
                        p.move(to: CGPoint(x: 16, y: y))
                        p.addLine(to: CGPoint(x: geo.size.width - 16, y: y))
                    }
                    .stroke(CL.inactive.opacity(0.4), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                }

                SignatureShape(lines: lines, current: current)
                    .stroke(Color(hex: "102A4A"),
                            style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))

                if lines.isEmpty && current.isEmpty {
                    Text("Sign here")
                        .foregroundColor(CL.inactive)
                        .font(.system(size: 15))
                }
            }
            .frame(height: 180)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in current.append(value.location) }
                    .onEnded { _ in
                        if !current.isEmpty { lines.append(current); current = [] }
                        export()
                    }
            )

            HStack {
                GhostButton(title: "Clear", icon: "trash") {
                    lines = []; current = []; signatureData = nil
                }
                if signatureData != nil {
                    StatusPill(text: "Captured", color: CL.ok)
                        .frame(maxWidth: .infinity)
                }
            }
        }
    }

    private func export() {
        let allLines = lines
        guard !allLines.isEmpty else { return }
        let size = CGSize(width: 600, height: 220)
        let renderer = UIGraphicsImageRenderer(size: size)
        let img = renderer.image { ctx in
            UIColor.white.setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
            UIColor(Color(hex: "102A4A")).setStroke()
            let path = UIBezierPath()
            path.lineWidth = 2.5
            path.lineCapStyle = .round
            path.lineJoinStyle = .round
            // scale points from the 180-pt pad onto the 220-pt export
            for line in allLines {
                guard let first = line.first else { continue }
                path.move(to: first)
                for pt in line.dropFirst() { path.addLine(to: pt) }
            }
            path.stroke()
        }
        signatureData = img.pngData()
    }
}

private struct SignatureShape: Shape {
    var lines: [[CGPoint]]
    var current: [CGPoint]
    func path(in rect: CGRect) -> Path {
        var path = Path()
        for line in lines + [current] {
            guard let first = line.first else { continue }
            path.move(to: first)
            for pt in line.dropFirst() { path.addLine(to: pt) }
        }
        return path
    }
}
