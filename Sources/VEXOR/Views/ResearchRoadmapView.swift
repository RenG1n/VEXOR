import SwiftUI

struct ResearchRoadmapView: View {
    let snapshot: DeviceSnapshot
    private let roadmap = ResearchRoadmapService()

    var body: some View {
        NavigationView {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Activation readiness")
                            .font(.headline)
                        Text("VEXOR is still in the research and diagnostics phase. Each prerequisite must be supported by reproducible evidence for the exact device and OS build.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 6)
                    .listRowBackground(Color.white.opacity(0.04))
                }

                Section("Required milestones") {
                    ForEach(roadmap.milestones(for: snapshot)) { milestone in
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: icon(for: milestone.status))
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(color(for: milestone.status))
                                .frame(width: 26, height: 26)
                            VStack(alignment: .leading, spacing: 5) {
                                HStack(alignment: .firstTextBaseline, spacing: 8) {
                                    Text(milestone.title)
                                        .font(.subheadline.weight(.semibold))
                                    Spacer(minLength: 4)
                                    Text(milestone.status.title.uppercased())
                                        .font(.system(size: 9, weight: .bold, design: .rounded))
                                        .tracking(0.7)
                                        .foregroundStyle(color(for: milestone.status))
                                }
                                Text(milestone.detail)
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .padding(.vertical, 7)
                        .listRowBackground(Color.white.opacity(0.04))
                    }
                }

                Section {
                    Text("The roadmap is a project status report, not a jailbreak compatibility guarantee. A kernel primitive, bootstrap, package manager, or persistence feature must never be marked ready based only on an announcement or an unverified demonstration.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .listRowBackground(Color.white.opacity(0.04))
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color(red: 0.035, green: 0.035, blue: 0.055))
            .navigationTitle("Roadmap")
        }
    }

    private func icon(for status: ResearchMilestoneStatus) -> String {
        switch status {
        case .verified: return "checkmark.circle.fill"
        case .requiresEvidence: return "questionmark.circle.fill"
        case .blocked: return "lock.circle.fill"
        case .notImplemented: return "circle.dashed"
        }
    }

    private func color(for status: ResearchMilestoneStatus) -> Color {
        switch status {
        case .verified: return .green
        case .requiresEvidence: return .yellow
        case .blocked: return .orange
        case .notImplemented: return .secondary
        }
    }
}
