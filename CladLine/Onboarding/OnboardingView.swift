import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var store: AppStore
    @EnvironmentObject var theme: ThemeManager
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    @State private var page = 0

    // O1 — cladding type
    @State private var cladType: CladdingType = .timberPlanken
    @State private var useFrequency = "Every facade"
    @State private var startMode = "Guided"
    @State private var tapPop = false

    // O2 — wall setup
    @State private var wallScope = "One Wall"
    @State private var dragStretch: CGFloat = 0

    // O3 — build-up
    @State private var hasMembrane = true
    @State private var counterBatten = true
    @State private var cavityDepth: Double = 25
    @StateObject private var motion = MotionManager()

    // O4 — first record
    @State private var wallTitle = "South Wall"
    @State private var priority: Priority = .normal
    @State private var holdProgress: CGFloat = 0
    @State private var holdTimer: Timer? = nil

    private let totalPages = 4

    var body: some View {
        ZStack {
            CL.bg.ignoresSafeArea()

            TabView(selection: $page) {
                screenO1.tag(0)
                screenO2.tag(1)
                screenO3.tag(2)
                screenO4.tag(3)
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
            .animation(.easeInOut, value: page)

            VStack {
                // top bar — Skip always visible
                HStack {
                    Spacer()
                    Button(action: finishEmptySkip) {
                        Text("Skip").font(.system(size: 15, weight: .semibold)).foregroundColor(CL.muted)
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 8)

                Spacer()

                // bottom bar — dots + Next
                VStack(spacing: 16) {
                    HStack(spacing: 8) {
                        ForEach(0..<totalPages, id: \.self) { i in
                            Capsule()
                                .fill(i == page ? CL.primary : CL.border)
                                .frame(width: i == page ? 22 : 8, height: 8)
                                .animation(.spring(response: 0.4, dampingFraction: 0.7), value: page)
                        }
                    }
                    if page < 3 {
                        ActionButton(title: nextLabel, icon: "arrow.right") {
                            withAnimation { page += 1 }
                        }
                        .padding(.horizontal, 22)
                    }
                }
                .padding(.bottom, 26)
            }
        }
        .onDisappear {
            motion.stop()
            holdTimer?.invalidate(); holdTimer = nil
            tapPop = false; dragStretch = 0; holdProgress = 0
        }
    }

    private var nextLabel: String {
        switch page {
        case 0: return "Enter \(cladType.label)"
        case 1: return "Set Wall"
        case 2: return "Set Build-up"
        default: return "Next"
        }
    }

    // MARK: O1 — Cladding Type (tap-to-trigger)

    private var screenO1: some View {
        VStack(spacing: 22) {
            Spacer().frame(height: 30)
            OnboardHeader(badge: "Clad Line Entry",
                          title: "Turn a facade into a clear cladding plan.",
                          subtitle: "No sign-up. Pick the cladding you'll fix.")

            BoardStackView(progress: 1, profile: profile(for: cladType), showAir: true)
                .frame(width: 150, height: 180)
                .scaleEffect(tapPop ? 1.06 : 1.0)

            VStack(spacing: 10) {
                Text("CLADDING TYPE").font(.system(size: 11, weight: .bold)).foregroundColor(CL.muted)
                HStack(spacing: 8) {
                    ForEach(CladdingType.allCases) { t in
                        CladChip(title: t.label, icon: t.icon, selected: cladType == t, tint: CL.action) {
                            cladType = t
                            tapPop = true
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.5)) { tapPop = true }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) { tapPop = false }
                            }
                        }
                    }
                }

                pickerRow(title: "USE FREQUENCY",
                          options: ["Every facade", "Occasional", "One project"],
                          selection: $useFrequency)
                pickerRow(title: "START MODE",
                          options: ["Guided", "Quick", "Expert"],
                          selection: $startMode)
            }
            .padding(.horizontal, 22)
            Spacer()
        }
    }

    // MARK: O2 — Wall Setup (drag to stretch)

    private var screenO2: some View {
        VStack(spacing: 22) {
            Spacer().frame(height: 30)
            OnboardHeader(badge: "Wall Setup",
                          title: "Set the wall area and openings.",
                          subtitle: "Drag the handle — openings cut out of the clad area.")

            GeometryReader { geo in
                let base = min(geo.size.width - 80, 220)
                let w = base + dragStretch
                ZStack {
                    RoundedRectangle(cornerRadius: 12).fill(CL.bgAlt)
                        .frame(width: w, height: base * 0.8)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(CL.primary, lineWidth: 2))
                    // openings cut
                    HStack(spacing: 14) {
                        ForEach(0..<(wallScope == "Whole House" ? 3 : (wallScope == "Gable" ? 1 : 2)), id: \.self) { _ in
                            RoundedRectangle(cornerRadius: 4).fill(CL.bg)
                                .frame(width: 34, height: 44)
                                .overlay(RoundedRectangle(cornerRadius: 4).stroke(CL.primaryHi, lineWidth: 1.5))
                        }
                    }
                    // drag handle
                    Circle().fill(CL.action)
                        .frame(width: 30, height: 30)
                        .overlay(Image(systemName: "arrow.left.and.right").font(.system(size: 13, weight: .bold)).foregroundColor(.white))
                        .position(x: geo.size.width/2 + w/2, y: geo.size.height/2)
                        .gesture(
                            DragGesture()
                                .onChanged { v in dragStretch = max(-40, min(120, v.translation.width)) }
                        )
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(height: 180)

            VStack(spacing: 10) {
                pickerRow(title: "SCOPE", options: ["One Wall", "Whole House", "Gable"], selection: $wallScope)
                pickerRow(title: "UNITS",
                          options: ["Metric", "Imperial"],
                          selection: Binding(
                            get: { theme.units == .metric ? "Metric" : "Imperial" },
                            set: { theme.units = $0 == "Metric" ? .metric : .imperial }))
            }
            .padding(.horizontal, 22)
            Spacer()
        }
    }

    // MARK: O3 — Build-up & Cavity (gyro parallax)

    private var screenO3: some View {
        VStack(spacing: 22) {
            Spacer().frame(height: 30)
            OnboardHeader(badge: "Build-up & Cavity",
                          title: "Set the membrane, battens and vent gap.",
                          subtitle: "Tilt your phone — the layers shift in parallax.")

            BuildUpDiagramView(hasMembrane: hasMembrane,
                               hasCounterBatten: counterBatten,
                               cavityDepth: cavityDepth,
                               animateAir: true)
                .frame(height: 170)
                .padding(.horizontal, 30)
                .offset(x: CGFloat(motion.roll) * 22, y: CGFloat(motion.pitch) * 10)
                .onAppear { motion.start() }

            VStack(spacing: 10) {
                HStack {
                    Toggle("Breather Membrane", isOn: $hasMembrane)
                        .toggleStyle(SwitchToggleStyle(tint: CL.primary))
                }
                HStack {
                    Toggle("Counter-batten (vent cavity)", isOn: $counterBatten)
                        .toggleStyle(SwitchToggleStyle(tint: CL.primary))
                }
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("CAVITY DEPTH").font(.system(size: 11, weight: .bold)).foregroundColor(CL.muted)
                        Spacer()
                        Text("\(Int(cavityDepth)) mm").font(.system(size: 13, weight: .bold)).foregroundColor(CL.primary)
                    }
                    Slider(value: $cavityDepth, in: 10...50, step: 1).accentColor(CL.action)
                }
                .foregroundColor(CL.body)
            }
            .padding(.horizontal, 22)
            .foregroundColor(CL.body)
            Spacer()
        }
    }

    // MARK: O4 — First Wall Record (long-press hold-to-create)

    private var screenO4: some View {
        VStack(spacing: 20) {
            Spacer().frame(height: 30)
            OnboardHeader(badge: "First Wall Record",
                          title: "Create one wall now or start empty.",
                          subtitle: "Hold the button to create your first wall.")

            CladField(label: "Wall Title", placeholder: "South Wall", text: $wallTitle)
                .padding(.horizontal, 22)

            HStack(spacing: 10) {
                Text("PRIORITY").font(.system(size: 11, weight: .bold)).foregroundColor(CL.muted)
                ForEach(Priority.allCases) { p in
                    CladChip(title: p.label, selected: priority == p, tint: p.color) { priority = p }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 22)

            // Hold-to-create primary (unique long-press gesture)
            ZStack {
                RoundedRectangle(cornerRadius: 16).fill(CL.action.opacity(0.25))
                GeometryReader { geo in
                    RoundedRectangle(cornerRadius: 16).fill(CL.action)
                        .frame(width: geo.size.width * holdProgress)
                }
                .clipShape(RoundedRectangle(cornerRadius: 16))
                HStack(spacing: 8) {
                    Image(systemName: "hand.tap.fill")
                    Text(holdProgress >= 1 ? "Creating…" : "Hold to Create Wall Record").fontWeight(.bold)
                }
                .foregroundColor(CL.onAction)
            }
            .frame(height: 56)
            .padding(.horizontal, 22)
            .gesture(
                LongPressGesture(minimumDuration: 0.9)
                    .onChanged { _ in startHold() }
                    .onEnded { _ in finishHold() }
            )
            .simultaneousGesture(
                DragGesture(minimumDistance: 0).onEnded { _ in cancelHold() }
            )

            HStack(spacing: 10) {
                GhostButton(title: "Use Sample", icon: "sparkles") { create(mode: .sample) }
                GhostButton(title: "Start Empty", icon: "tray") { create(mode: .empty) }
            }
            .padding(.horizontal, 22)
            Spacer()
        }
    }

    // MARK: Helpers

    private func profile(for t: CladdingType) -> BoardProfile {
        switch t {
        case .timberPlanken: return .lap
        case .composite:     return .tongueGroove
        case .metalSiding:   return .openGap
        }
    }

    private func pickerRow(title: String, options: [String], selection: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.system(size: 11, weight: .bold)).foregroundColor(CL.muted)
            HStack(spacing: 8) {
                ForEach(options, id: \.self) { o in
                    CladChip(title: o, selected: selection.wrappedValue == o) { selection.wrappedValue = o }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func startHold() {
        guard holdTimer == nil else { return }
        holdTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { t in
            holdProgress += 0.05 / 0.9
            if holdProgress >= 1 { t.invalidate(); holdTimer = nil }
        }
    }
    private func finishHold() {
        holdTimer?.invalidate(); holdTimer = nil
        holdProgress = 1
        create(mode: .now)
    }
    private func cancelHold() {
        if holdProgress < 1 {
            holdTimer?.invalidate(); holdTimer = nil
            withAnimation { holdProgress = 0 }
        }
    }

    enum CreateMode { case now, sample, empty }

    private func create(mode: CreateMode) {
        theme.defaultCladding = cladType
        switch mode {
        case .now:
            var w = Wall.new(defaultCladding: cladType)
            w.title = wallTitle.isEmpty ? "South Wall" : wallTitle
            w.priority = priority
            w.system.profile = profile(for: cladType)
            w.buildUp.membrane = hasMembrane ? .breather : .none
            w.buildUp.counterBatten = counterBatten
            w.buildUp.cavityDepth = cavityDepth
            w.ventilation.ventGap = cavityDepth
            store.add(w)
        case .sample:
            store.add(Wall.sample())
        case .empty:
            break
        }
        complete()
    }

    private func finishEmptySkip() { complete() }

    private func complete() {
        motion.stop()
        holdTimer?.invalidate(); holdTimer = nil
        withAnimation { hasCompletedOnboarding = true }
    }
}

// MARK: - Shared onboarding header

private struct OnboardHeader: View {
    let badge: String
    let title: String
    let subtitle: String
    var body: some View {
        VStack(spacing: 8) {
            Text(badge.uppercased())
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(CL.action)
                .padding(.horizontal, 12).padding(.vertical, 5)
                .background(Capsule().fill(CL.action.opacity(0.14)))
            Text(title)
                .font(.system(size: 22, weight: .heavy))
                .foregroundColor(CL.title)
                .multilineTextAlignment(.center)
            Text(subtitle)
                .font(.system(size: 14))
                .foregroundColor(CL.muted)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 24)
    }
}
