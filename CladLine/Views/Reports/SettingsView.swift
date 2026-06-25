import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: AppStore
    @EnvironmentObject var theme: ThemeManager
    @State private var showClearAlert = false
    @State private var notifGranted = false
    @State private var shareURL: URL? = nil
    @State private var showShare = false
    @State private var showToast = false
    @State private var toastText = "Saved"

    private let currencies = ["$", "€", "£", "₽", "zł", "₴", "kr"]

    var body: some View {
        ZStack {
            CL.bg.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    ScreenTitle(title: "Settings", subtitle: "Theme, units, currency & data")

                    // Theme
                    CladCard {
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(title: "Appearance", icon: "paintbrush")
                            HStack(spacing: 8) {
                                ForEach(AppThemeMode.allCases) { m in
                                    CladChip(title: m.label,
                                             icon: m == .system ? "iphone" : (m == .light ? "sun.max" : "moon"),
                                             selected: theme.mode == m) { theme.mode = m }
                                }
                            }
                            Text("Switches the whole app immediately and is remembered next launch.")
                                .font(.system(size: 12)).foregroundColor(CL.muted)
                        }
                    }

                    // Units & currency
                    CladCard {
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(title: "Units & Currency", icon: "ruler")
                            HStack(spacing: 8) {
                                ForEach(UnitSystem.allCases) { u in
                                    CladChip(title: u.label, selected: theme.units == u) { theme.units = u }
                                }
                            }
                            Text("CURRENCY").font(.system(size: 11, weight: .bold)).foregroundColor(CL.muted)
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(currencies, id: \.self) { c in
                                        CladChip(title: c, selected: theme.currency == c, tint: CL.ok) { theme.currency = c }
                                    }
                                }
                            }
                        }
                    }

                    // Default cladding
                    CladCard {
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(title: "Default Cladding", subtitle: "Used for new walls", icon: "rectangle.split.3x1")
                            HStack(spacing: 8) {
                                ForEach(CladdingType.allCases) { t in
                                    CladChip(title: t.label, icon: t.icon, selected: theme.defaultCladding == t, tint: CL.wood) {
                                        theme.defaultCladding = t
                                    }
                                }
                            }
                        }
                    }

                    // Notifications
                    CladCard {
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(title: "Reminders", subtitle: "Acclimatization · vent gaps · ends", icon: "bell")
                            Toggle("Enable reminders", isOn: Binding(
                                get: { theme.notificationsEnabled },
                                set: { on in
                                    theme.notificationsEnabled = on
                                    if on {
                                        NotificationManager.shared.requestAuthorization { granted in notifGranted = granted }
                                    } else {
                                        NotificationManager.shared.cancelAll()
                                        flash("Reminders cancelled")
                                    }
                                }))
                                .toggleStyle(SwitchToggleStyle(tint: CL.primary))
                                .font(.system(size: 14, weight: .medium)).foregroundColor(CL.body)
                            Text(theme.notificationsEnabled
                                 ? "Per-wall reminders can be scheduled in Approval & Reminders."
                                 : "Turning this off cancels all pending reminders.")
                                .font(.system(size: 12)).foregroundColor(CL.muted)
                        }
                    }

                    // Data
                    CladCard {
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(title: "Data", subtitle: "\(store.walls.count) wall(s) stored locally", icon: "externaldrive")
                            GhostButton(title: "Export Data (JSON)", icon: "square.and.arrow.up") { exportData() }
                            GhostButton(title: "Clear All Data", icon: "trash", tint: CL.defect) { showClearAlert = true }
                        }
                    }

                    // About / disclaimer
                    CladCard {
                        VStack(alignment: .leading, spacing: 6) {
                            SectionHeader(title: "About", icon: "info.circle")
                            Text("Clad Line — ventilated facade cladding planner.")
                                .font(.system(size: 13, weight: .semibold)).foregroundColor(CL.body)
                            Text("All walls, photos, build-ups and PDFs are stored locally on this device. No account, no sign-in. Estimates are planning aids — confirm against your cladding manufacturer's details.")
                                .font(.system(size: 12)).foregroundColor(CL.muted)
                            Text("Version 1.0").font(.system(size: 11)).foregroundColor(CL.inactive)
                        }
                    }
                }
                .padding(.horizontal, 16).padding(.vertical, 12)
            }
        }
        .navigationBarTitle("Settings", displayMode: .inline)
        .alert(isPresented: $showClearAlert) {
            Alert(title: Text("Clear all data?"),
                  message: Text("This permanently deletes every wall and cancels all reminders."),
                  primaryButton: .destructive(Text("Delete")) {
                    store.clearAll(); flash("All data cleared")
                  },
                  secondaryButton: .cancel())
        }
        .sheet(isPresented: $showShare) {
            if let url = shareURL { ShareSheet(items: [url]) }
        }
        .toast($showToast, text: toastText)
        .onAppear { NotificationManager.shared.isAuthorized { notifGranted = $0 } }
    }

    private func exportData() {
        struct Export: Codable { var walls: [Wall] }
        let data = (try? JSONEncoder().encode(Export(walls: store.walls))) ?? Data()
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("CladLine-backup.json")
        try? data.write(to: url)
        shareURL = url
        showShare = true
    }

    private func flash(_ t: String) { toastText = t; withAnimation { showToast = true } }
}
