import SwiftUI

struct SplashView: View {
    var onComplete: () -> Void

    // Animation flags (all reset in onDisappear)
    @State private var isVisible = true
    @State private var bgIn = false
    @State private var gradientShift = false
    @State private var boardProgress: CGFloat = 0
    @State private var logoIn = false
    @State private var exiting = false

    @State private var timer: Timer? = nil
    @State private var elapsed: Double = 0

    var body: some View {
        ZStack {
            // Layer 1 — shifting background gradient
            LinearGradient(
                colors: [Color(hex: "F3F8FD"), Color(hex: "DAE8F6"), Color(hex: "E7F0FB")],
                startPoint: gradientShift ? .topLeading : .bottomLeading,
                endPoint: gradientShift ? .bottomTrailing : .topTrailing
            )
            .ignoresSafeArea()
            .opacity(bgIn ? 1 : 0)

            // soft blue glow
            Circle()
                .fill(CL.blueGlow)
                .frame(width: 320, height: 320)
                .blur(radius: 60)
                .offset(y: -120)
                .opacity(bgIn ? 1 : 0)

            VStack(spacing: 26) {
                // Layer 2 — rising board stack (midground theme loop)
                BoardStackView(progress: boardProgress, profile: .lap, showAir: true)
                    .frame(width: 190, height: 230)
                    .opacity(bgIn ? 1 : 0)

                // Layer 3 — logo + title entrance
                VStack(spacing: 8) {
                    HStack(spacing: 10) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(CL.primary)
                                .frame(width: 44, height: 44)
                            Image(systemName: "square.stack.3d.up.fill")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(.white)
                        }
                        Text("Clad Line")
                            .font(.system(size: 34, weight: .heavy))
                            .foregroundColor(CL.title)
                    }
                    Text("Clad it clean, vent it right.")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(CL.muted)
                }
                .scaleEffect(logoIn ? 1 : 0.7)
                .opacity(logoIn ? 1 : 0)
            }
            .scaleEffect(exiting ? 1.18 : 1)
            .opacity(exiting ? 0 : 1)
        }
        .onAppear(perform: start)
        .onDisappear {
            isVisible = false
            timer?.invalidate(); timer = nil
            bgIn = false; gradientShift = false; boardProgress = 0; logoIn = false; exiting = false
        }
    }

    private func start() {
        isVisible = true
        // continuous gradient drift
        withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) { gradientShift = true }
        // single coordinator timer advances staged sequence
        timer?.invalidate()
        elapsed = 0
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { t in
            guard isVisible else { t.invalidate(); return }
            elapsed += 0.1
            if elapsed >= 0.1 && !bgIn {
                withAnimation(.easeOut(duration: 0.5)) { bgIn = true }
            }
            if elapsed >= 0.6 && boardProgress == 0 {
                withAnimation(.easeOut(duration: 0.9)) { boardProgress = 1 }
            }
            if elapsed >= 1.4 && !logoIn {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.62)) { logoIn = true }
            }
            if elapsed >= 2.3 && !exiting {
                withAnimation(.easeIn(duration: 0.4)) { exiting = true }
            }
            if elapsed >= 2.75 {
                t.invalidate()
                onComplete()
            }
        }
    }
}
