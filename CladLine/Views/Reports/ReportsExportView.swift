import SwiftUI

struct ReportsExportView: View {
    @EnvironmentObject var store: AppStore
    @EnvironmentObject var theme: ThemeManager
    @Environment(\.presentationMode) private var presentationMode

    @State private var incBuildUp = true
    @State private var incBoards = true
    @State private var incFixings = true
    @State private var incTrims = true
    @State private var incCost = true
    @State private var incDefects = true
    @State private var notes = ""
    @State private var selectedProject = "All projects"
    @State private var shareURL: URL? = nil
    @State private var showShare = false
    @State private var showPreview = false
    @State private var showToast = false
    @State private var toastText = "Report ready"

    private var projects: [String] {
        ["All projects"] + Array(Set(store.walls.map { $0.projectName })).sorted()
    }
    private var targetWalls: [Wall] {
        selectedProject == "All projects" ? store.walls : store.walls.filter { $0.projectName == selectedProject }
    }
    private var sections: ReportSections {
        var s = ReportSections()
        if incBuildUp { s.insert(.buildUp) }
        if incBoards { s.insert(.boards) }
        if incFixings { s.insert(.fixings) }
        if incTrims { s.insert(.trims) }
        if incCost { s.insert(.cost) }
        if incDefects { s.insert(.defects) }
        return s
    }

    var body: some View {
        ZStack {
            CL.bg.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    ScreenTitle(title: "Reports & Export", subtitle: "Build a clean local report or PDF.")

                    CladCard {
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(title: "Project", icon: "folder")
                            Menu {
                                ForEach(projects, id: \.self) { p in
                                    Button(p) { selectedProject = p }
                                }
                            } label: {
                                HStack {
                                    Text(selectedProject).font(.system(size: 15, weight: .semibold)).foregroundColor(CL.title)
                                    Spacer()
                                    Image(systemName: "chevron.up.chevron.down").foregroundColor(CL.muted)
                                }
                                .padding(12)
                                .background(RoundedRectangle(cornerRadius: 11).fill(CL.bgAlt))
                            }
                            Text("\(targetWalls.count) wall(s) included").font(.system(size: 12)).foregroundColor(CL.muted)
                        }
                    }

                    CladCard {
                        VStack(alignment: .leading, spacing: 10) {
                            SectionHeader(title: "Include Sections", icon: "checklist")
                            sectionToggle("Build-up & cavity", $incBuildUp)
                            sectionToggle("Boards", $incBoards)
                            sectionToggle("Fixings", $incFixings)
                            sectionToggle("Trims", $incTrims)
                            sectionToggle("Cost estimate", $incCost)
                            sectionToggle("Defects", $incDefects)
                        }
                    }

                    CladCard {
                        VStack(alignment: .leading, spacing: 8) {
                            SectionHeader(title: "Notes", icon: "note.text")
                            CladField(label: "Report notes", placeholder: "Optional notes for the report", text: $notes)
                        }
                    }

                    if showPreview {
                        previewCard
                    }

                    ActionButton(title: "Generate Report", icon: "doc.text.magnifyingglass") {
                        withAnimation { showPreview = true }
                        flash("Report generated")
                    }
                    HStack(spacing: 10) {
                        GhostButton(title: "Export PDF", icon: "arrow.down.doc") { exportPDF() }
                        GhostButton(title: "Share Locally", icon: "square.and.arrow.up") { exportPDF() }
                    }
                    GhostButton(title: "Back to Walls", icon: "chevron.left", tint: CL.muted) {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                .padding(.horizontal, 16).padding(.vertical, 12)
            }
        }
        .navigationBarTitle("Reports & Export", displayMode: .inline)
        .sheet(isPresented: $showShare) {
            if let url = shareURL { ShareSheet(items: [url]) }
        }
        .toast($showToast, text: toastText)
    }

    private var previewCard: some View {
        CladCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("PREVIEW").font(.system(size: 11, weight: .bold)).foregroundColor(CL.primary)
                ForEach(targetWalls) { w in
                    let cov = BoardCoverageEngine.compute(w)
                    let cost = CostEngine.compute(w)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(w.title).font(.system(size: 15, weight: .bold)).foregroundColor(CL.title)
                        Text("\(cov.boardsToBuy) boards · \(Fmt.area(w.netArea)) m² · \(Fmt.money(cost.total, currency: theme.currency))")
                            .font(.system(size: 12)).foregroundColor(CL.muted)
                    }
                    if w.id != targetWalls.last?.id { Divider().background(CL.divider) }
                }
                if targetWalls.isEmpty {
                    Text("No walls to report — add one first.").font(.system(size: 13)).foregroundColor(CL.muted)
                }
            }
        }
    }

    private func sectionToggle(_ label: String, _ b: Binding<Bool>) -> some View {
        Toggle(label, isOn: b)
            .toggleStyle(SwitchToggleStyle(tint: CL.primary))
            .font(.system(size: 14, weight: .medium)).foregroundColor(CL.body)
    }

    private func exportPDF() {
        guard !targetWalls.isEmpty else { flash("Add a wall first"); return }
        if let url = PDFExporter.makeReport(walls: targetWalls,
                                            project: selectedProject == "All projects" ? "Clad Line" : selectedProject,
                                            sections: sections, notes: notes, currency: theme.currency) {
            shareURL = url
            showShare = true
        } else {
            flash("Export failed")
        }
    }

    private func flash(_ t: String) { toastText = t; withAnimation { showToast = true } }
}
