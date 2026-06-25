import SwiftUI

// MARK: - Build-up cross-section (membrane → battens → counter → cavity → boards)

struct BuildUpDiagramView: View {
    var hasMembrane: Bool = true
    var hasCounterBatten: Bool = true
    var cavityDepth: Double = 25
    var animateAir: Bool = true

    @State private var airPhase: CGFloat = 0
    @State private var isVisible = true

    var body: some View {
        GeometryReader { geo in
            let W = geo.size.width
            let H = geo.size.height
            // layer x-positions (inside → outside)
            let wallW = W * 0.16
            let memW: CGFloat = hasMembrane ? W * 0.03 : 0
            let battenW = W * 0.10
            let counterW: CGFloat = hasCounterBatten ? W * 0.07 : 0
            let cavityW = hasCounterBatten ? max(W * 0.06, CGFloat(cavityDepth) / 60 * W * 0.10) : W * 0.02
            let boardX = wallW + memW + battenW + counterW + cavityW

            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 14).fill(CL.bgAlt)

                // Substrate wall
                Rectangle().fill(CL.inactive.opacity(0.35))
                    .frame(width: wallW, height: H)

                // Breather membrane
                if hasMembrane {
                    Rectangle().fill(CL.primaryHi)
                        .frame(width: memW, height: H)
                        .offset(x: wallW)
                }

                // Batten
                Rectangle().fill(CL.batten)
                    .frame(width: battenW, height: H)
                    .offset(x: wallW + memW)

                // Counter-batten
                if hasCounterBatten {
                    Rectangle().fill(CL.primaryActive)
                        .frame(width: counterW, height: H)
                        .offset(x: wallW + memW + battenW)
                }

                // Vent cavity with rising air arrows
                ZStack {
                    Rectangle().fill(CL.ventGap.opacity(0.18))
                    if animateAir {
                        ForEach(0..<3) { i in
                            Image(systemName: "arrow.up")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(CL.ventGap)
                                .offset(y: airOffset(H: H, i: i))
                                .opacity(airOpacity(i: i))
                        }
                    }
                }
                .frame(width: cavityW, height: H)
                .offset(x: wallW + memW + battenW + counterW)

                // Boards (wood) stacked as horizontal planks
                VStack(spacing: 3) {
                    ForEach(0..<6) { _ in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(CL.wood)
                            .frame(height: (H - 15) / 6)
                            .overlay(
                                RoundedRectangle(cornerRadius: 2).stroke(Color.black.opacity(0.12), lineWidth: 0.5)
                            )
                    }
                }
                .frame(width: W - boardX - 4, height: H)
                .offset(x: boardX)
            }
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .onAppear {
            isVisible = true
            if animateAir {
                withAnimation(.linear(duration: 2.2).repeatForever(autoreverses: false)) {
                    airPhase = 1
                }
            }
        }
        .onDisappear {
            isVisible = false
            airPhase = 0
        }
    }

    private func airOffset(H: CGFloat, i: Int) -> CGFloat {
        let base = H * 0.35
        let p = (airPhase + CGFloat(i) / 3).truncatingRemainder(dividingBy: 1)
        return base - p * H * 0.7
    }
    private func airOpacity(i: Int) -> Double {
        let p = (airPhase + CGFloat(i) / 3).truncatingRemainder(dividingBy: 1)
        return Double(1 - abs(p - 0.5) * 2)
    }
}

// MARK: - Rising board stack (splash + onboarding)

struct BoardStackView: View {
    var progress: CGFloat        // 0..1 how many boards have risen
    var profile: BoardProfile = .lap
    var showAir: Bool = true

    @State private var airPhase: CGFloat = 0

    private let count = 7

    var body: some View {
        GeometryReader { geo in
            let W = geo.size.width, H = geo.size.height
            let boardH = (H * 0.92) / CGFloat(count)
            ZStack(alignment: .bottom) {
                // wall behind
                RoundedRectangle(cornerRadius: 16).fill(CL.bgAlt)
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(CL.border, lineWidth: 1))

                // vent air channel
                if showAir {
                    ForEach(0..<3) { i in
                        Image(systemName: "arrow.up")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(CL.ventGap)
                            .position(x: W * 0.12, y: airY(i: i, H: H, boardH: boardH))
                            .opacity(airOpacity(i: i))
                    }
                }

                VStack(spacing: profile == .openGap ? 6 : 2) {
                    ForEach(0..<count, id: \.self) { i in
                        boardRow(index: i, width: W, height: boardH)
                    }
                }
                .padding(.horizontal, W * 0.18)
                .padding(.bottom, H * 0.04)
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 2.0).repeatForever(autoreverses: false)) { airPhase = 1 }
        }
        .onDisappear { airPhase = 0 }
    }

    private func airPhaseFor(_ i: Int) -> CGFloat {
        (airPhase + CGFloat(i) / 3).truncatingRemainder(dividingBy: 1)
    }
    private func airY(i: Int, H: CGFloat, boardH: CGFloat) -> CGFloat {
        let p = airPhaseFor(i)
        return H - p * H * 0.9 - boardH
    }
    private func airOpacity(i: Int) -> Double {
        let p = airPhaseFor(i)
        return Double(1 - abs(p - 0.5) * 1.6)
    }

    private func boardRow(index: Int, width: CGFloat, height: CGFloat) -> some View {
        // boards rise from bottom; lower index = top of wall, appears last
        let threshold = CGFloat(count - index) / CGFloat(count)
        let shown = progress >= threshold * 0.95
        return RoundedRectangle(cornerRadius: 3)
            .fill(LinearGradient(colors: [CL.wood, Color(hex: "B5762A")],
                                 startPoint: .top, endPoint: .bottom))
            .frame(height: height)
            .overlay(
                RoundedRectangle(cornerRadius: 3)
                    .stroke(Color.black.opacity(0.10), lineWidth: 0.5)
            )
            .shadow(color: Color.black.opacity(0.18), radius: 3, x: 0, y: 3)
            .opacity(shown ? 1 : 0)
            .offset(y: shown ? 0 : height * 1.4)
            .animation(.spring(response: 0.5, dampingFraction: 0.75), value: shown)
    }
}

// MARK: - Whole-facade layout (boards, openings cut out, corners)

struct FacadeLayoutView: View {
    let wall: Wall
    var showItems: Bool = false

    var body: some View {
        GeometryReader { geo in
            let W = geo.size.width, H = geo.size.height
            let pad: CGFloat = 10
            let aw = W - pad * 2, ah = H - pad * 2
            let cover = max(0.03, wall.system.coverWidth / 1000)
            let courses = wall.system.orientation == .horizontal
                ? max(1, Int(wall.height / cover))
                : max(1, Int(wall.width / cover))
            let courseCount = min(courses, 40)

            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 12).fill(CL.bgAlt)
                RoundedRectangle(cornerRadius: 12).stroke(CL.border, lineWidth: 1)

                // board courses
                ForEach(0..<courseCount, id: \.self) { i in
                    let t = CGFloat(i) / CGFloat(courseCount)
                    if wall.system.orientation == .horizontal {
                        Rectangle().fill(i % 2 == 0 ? CL.wood : Color(hex: "BB7C2C"))
                            .frame(width: aw, height: ah / CGFloat(courseCount) - 1)
                            .offset(x: pad, y: pad + t * ah)
                    } else {
                        Rectangle().fill(i % 2 == 0 ? CL.wood : Color(hex: "BB7C2C"))
                            .frame(width: aw / CGFloat(courseCount) - 1, height: ah)
                            .offset(x: pad + t * aw, y: pad)
                    }
                }

                // openings cut out
                ForEach(Array(wall.openings.enumerated()), id: \.element.id) { idx, op in
                    let ow = wall.width > 0 ? CGFloat(op.width / wall.width) * aw : 0
                    let oh = wall.height > 0 ? CGFloat(op.height / wall.height) * ah : 0
                    let ox = pad + aw * (0.12 + CGFloat(idx) * 0.26)
                    let oy = pad + ah * 0.30
                    RoundedRectangle(cornerRadius: 3)
                        .fill(CL.bg)
                        .frame(width: min(ow, aw * 0.22), height: min(oh, ah * 0.5))
                        .overlay(RoundedRectangle(cornerRadius: 3).stroke(CL.primary, lineWidth: 1.5))
                        .offset(x: ox, y: oy)
                }

                // corner trims (orange edges)
                Rectangle().fill(CL.trim).frame(width: 5, height: ah).offset(x: pad, y: pad)
                Rectangle().fill(CL.trim).frame(width: 5, height: ah).offset(x: W - pad - 5, y: pad)

                // placed layout items
                if showItems {
                    ForEach(wall.layoutItems) { item in
                        Image(systemName: item.kind.icon)
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.white)
                            .padding(6)
                            .background(Circle().fill(CL.primary))
                            .position(x: pad + CGFloat(item.x) * aw, y: pad + CGFloat(item.y) * ah)
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
}
