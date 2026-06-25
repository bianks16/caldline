import SwiftUI

struct ApprovalView: View {
    @EnvironmentObject var store: AppStore
    @EnvironmentObject var theme: ThemeManager
    @Binding var wall: Wall

    @State private var reviewer = ""
    @State private var decision = "Approved"
    @State private var signature: Data? = nil
    @State private var reminderType: ReminderType = .acclimatize
    @State private var reminderDate = Date().addingTimeInterval(60*60*24*2)
    @State private var showToast = false
    @State private var toastText = "Approved"

    private let decisions = ["Approved", "Rework", "Hold"]

    var body: some View {
        ZStack {
            CL.bg.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    ScreenTitle(title: "Approval & Reminders", subtitle: "Approve and set upkeep nudges.")

                    CladCard {
                        VStack(alignment: .leading, spacing: 12) {
                            CladField(label: "Reviewer", placeholder: "Name", text: $reviewer)
                            Text("DECISION").font(.system(size: 11, weight: .bold)).foregroundColor(CL.muted)
                            HStack(spacing: 8) {
                                ForEach(decisions, id: \.self) { d in
                                    CladChip(title: d, selected: decision == d,
                                             tint: d == "Approved" ? CL.ok : (d == "Hold" ? CL.warn : CL.defect)) { decision = d }
                                }
                            }
                            Text("SIGNATURE").font(.system(size: 11, weight: .bold)).foregroundColor(CL.muted)
                            SignaturePad(signatureData: $signature)
                        }
                    }

                    ActionButton(title: "Approve Wall", icon: "checkmark.seal.fill") { approve() }

                    reminderCard

                    if !wall.reminders.isEmpty {
                        CladCard {
                            VStack(alignment: .leading, spacing: 8) {
                                SectionHeader(title: "Scheduled Reminders", subtitle: "\(wall.reminders.count)", icon: "bell.badge")
                                ForEach(wall.reminders) { r in
                                    HStack(spacing: 10) {
                                        Image(systemName: r.type.icon).foregroundColor(CL.primary)
                                        VStack(alignment: .leading, spacing: 1) {
                                            Text(r.type.label).font(.system(size: 14, weight: .semibold)).foregroundColor(CL.title)
                                            Text(Fmt.dateTime(r.fireDate)).font(.system(size: 12)).foregroundColor(CL.muted)
                                        }
                                        Spacer()
                                        Button(action: { cancelReminder(r) }) {
                                            Image(systemName: "trash").foregroundColor(CL.defect)
                                        }
                                    }
                                }
                            }
                        }
                    }

                    ActionTriple(
                        keepTitle: "Keep Signoff", keep: { flash("Sign-off kept") },
                        clearTitle: "Clear", clear: { wall.approval = nil; signature = nil; reviewer = "" },
                        openTitle: "Open Reports",
                        destination: { ReportsExportView() })
                }
                .padding(.horizontal, 16).padding(.vertical, 12)
            }
        }
        .navigationBarTitle("Approval", displayMode: .inline)
        .toast($showToast, text: toastText)
        .onAppear {
            if let a = wall.approval {
                reviewer = a.reviewer; decision = a.decision; signature = a.signature
            }
        }
    }

    private var reminderCard: some View {
        CladCard {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(title: "Add Reminder", subtitle: "Real local notification", icon: "bell")
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(ReminderType.allCases) { t in
                            CladChip(title: t.label, icon: t.icon, selected: reminderType == t, tint: CL.action) { reminderType = t }
                        }
                    }
                }
                DatePicker("When", selection: $reminderDate, in: Date()...)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(CL.body)
                    .accentColor(CL.primary)
                PrimaryButton(title: "Add Reminder", icon: "bell.badge") { addReminder() }
            }
        }
    }

    private func approve() {
        wall.approval = Approval(reviewer: reviewer, decision: decision, signature: signature, date: Date())
        if decision == "Approved" { wall.status = .approved }
        else if decision == "Hold" { wall.status = .attention }
        flash(decision)
    }

    private func addReminder() {
        var r = Reminder(type: reminderType, message: reminderType.body, fireDate: reminderDate)
        r.notificationID = UUID().uuidString
        NotificationManager.shared.schedule(id: r.notificationID,
                                             title: "Clad Line · \(wall.title)",
                                             body: r.message, date: r.fireDate)
        wall.reminders.append(r)
        flash("Reminder set")
    }

    private func cancelReminder(_ r: Reminder) {
        NotificationManager.shared.cancel(id: r.notificationID)
        wall.reminders.removeAll { $0.id == r.id }
    }

    private func flash(_ t: String) { toastText = t; withAnimation { showToast = true } }
}
