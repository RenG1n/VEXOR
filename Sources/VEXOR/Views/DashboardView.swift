import SwiftUI
import UniformTypeIdentifiers

struct DashboardView: View {
    @State private var selectedTab = 0
    @StateObject private var evidenceStore = EvidenceLibraryStore()
    @State private var snapshot = DeviceSnapshot.capture()
    @State private var diagnosticItems: [DiagnosticItem] = []
    @State private var lastCheckedAt: Date?
    @State private var isExportingJSONReport = false
    @State private var reportDocument = DiagnosticReportDocument(data: Data())
    @State private var exportError: String?
    private let diagnostics = DiagnosticsService()

    private var reportText: String {
        DiagnosticReport(snapshot: snapshot, items: diagnosticItems).plainText
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            home.tag(0).tabItem { Label("Home", systemImage: "square.grid.2x2.fill") }
            checks.tag(1).tabItem { Label("Checks", systemImage: "checkmark.shield") }
            packages.tag(2).tabItem { Label("Packages", systemImage: "shippingbox") }
            roadmap.tag(3).tabItem { Label("Roadmap", systemImage: "list.bullet") }
            EvidenceLibraryView(store: evidenceStore).tag(4).tabItem { Label("Evidence", systemImage: "doc.text.magnifyingglass") }
            settings.tag(5).tabItem { Label("Settings", systemImage: "gearshape") }
        }
        .tint(Color(red: 0.68, green: 0.48, blue: 1.0))
        .onAppear(perform: refreshDiagnostics)
        .fileExporter(
            isPresented: $isExportingJSONReport,
            document: reportDocument,
            contentType: .json,
            defaultFilename: "VEXOR-Diagnostic-Report"
        ) { result in
            if case .failure(let error) = result {
                exportError = error.localizedDescription
            }
        }
        .alert("Export failed", isPresented: Binding(
            get: { exportError != nil },
            set: { if !$0 { exportError = nil } }
        )) {
            Button("OK", role: .cancel) { exportError = nil }
        } message: {
            Text(exportError ?? "The report could not be exported.")
        }
    }

    private var home: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    header
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Jailbreak status").font(.headline)
                            Spacer()
                            StatusPill(title: "Unavailable", tint: .orange)
                        }
                        Text("No verified exploit chain")
                            .font(.system(size: 24, weight: .semibold, design: .rounded))
                        Text("VEXOR is a diagnostic research build. Activation remains disabled until a compatible exploit is independently validated for this exact device and OS build.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Button {} label: {
                            Label("Activation unavailable", systemImage: "lock.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.gray)
                        .disabled(true)
                    }
                    .padding(20)
                    .background(.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 24))
                    deviceCard
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Diagnostics").font(.headline)
                            Spacer()
                            Text(lastCheckedAt.map { $0.formatted(date: .omitted, time: .shortened) } ?? "Not checked")
                                .font(.caption.monospaced())
                                .foregroundStyle(.secondary)
                        }
                        HStack(spacing: 12) {
                            Button(action: refreshDiagnostics) {
                                Label("Refresh", systemImage: "arrow.clockwise")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)

                            ShareLink(item: reportText) {
                                Label("Export report", systemImage: "square.and.arrow.up")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(Color(red: 0.48, green: 0.32, blue: 0.85))
                        }
                        Button(action: prepareJSONReportExport) {
                            Label("Save JSON report", systemImage: "doc.badge.arrow.up")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                    }
                    HStack {
                        Text("Research build")
                        Spacer()
                        Text("v1.4.0-dev").foregroundStyle(.secondary).monospaced()
                    }
                    .font(.footnote)
                }
                .padding(20)
            }
            .background(Color(red: 0.035, green: 0.035, blue: 0.055))
            .navigationBarHidden(true)
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text("VEXOR").font(.system(size: 30, weight: .black, design: .rounded)).tracking(2)
                Text("iOS research environment").font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "bolt.shield.fill")
                .font(.system(size: 25))
                .foregroundStyle(Color.purple)
                .frame(width: 52, height: 52)
                .background(.purple.opacity(0.14), in: RoundedRectangle(cornerRadius: 16))
        }
        .padding(.top, 12)
    }

    private var deviceCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("DEVICE").font(.caption.weight(.bold)).tracking(1.4).foregroundStyle(.secondary)
            infoRow("Model identifier", snapshot.machineIdentifier)
            infoRow("System", "\(snapshot.systemName) \(snapshot.systemVersion)")
            infoRow("OS build", snapshot.osBuildVersion ?? "Unavailable")
            infoRow("Environment", snapshot.isSimulator ? "Simulator" : "Physical device")
        }
        .padding(20)
        .background(.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 24))
    }

    private var checks: some View {
        NavigationView {
            List(diagnosticItems) { item in
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: icon(for: item.state))
                        .foregroundStyle(color(for: item.state))
                        .frame(width: 24)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(item.title).font(.headline)
                        Text(item.detail).font(.subheadline).foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 6)
                .listRowBackground(Color.white.opacity(0.04))
            }
            .overlay {
                if diagnosticItems.isEmpty {
                    ProgressView("Collecting diagnostics…").tint(.purple)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color(red: 0.035, green: 0.035, blue: 0.055))
            .navigationTitle("Diagnostics")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: refreshDiagnostics) {
                        Image(systemName: "arrow.clockwise")
                    }
                    .accessibilityLabel("Refresh diagnostics")
                }
            }
        }
    }

    private var packages: some View {
        NavigationView {
            VStack(spacing: 14) {
                Image(systemName: "shippingbox")
                    .font(.system(size: 42))
                    .foregroundStyle(.secondary)
                Text("No package manager").font(.title3.weight(.semibold))
                Text("Package installation is not implemented. A compatible bootstrap must be researched and validated first.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 28)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(red: 0.035, green: 0.035, blue: 0.055))
            .navigationTitle("Packages")
        }
    }

    private var roadmap: some View {
        ResearchRoadmapView(snapshot: snapshot)
    }

    private var settings: some View {
        NavigationView {
            List {
                Section("Project") {
                    LabeledContent("Version", value: "1.4.0-dev")
                    LabeledContent("Architecture goal", value: "Rootless")
                    LabeledContent("Activation goal", value: "Semi-untethered")
                }
                Section("Transparency") {
                    Text("This build does not contain an exploit, bypass, bootstrap, tweak injection, or persistence mechanism.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Section("Diagnostic export") {
                    Text("The report includes the hardware model, iOS version, OS build, environment, and check results. It excludes the device name, serial number, and UDID.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color(red: 0.035, green: 0.035, blue: 0.055))
            .navigationTitle("Settings")
        }
    }

    private func prepareJSONReportExport() {
        do {
            reportDocument = DiagnosticReportDocument(
                data: try DiagnosticReport(snapshot: snapshot, items: diagnosticItems).jsonData()
            )
            isExportingJSONReport = true
        } catch {
            exportError = error.localizedDescription
        }
    }

    private func refreshDiagnostics() {
        let latestSnapshot = DeviceSnapshot.capture()
        snapshot = latestSnapshot
        diagnosticItems = diagnostics.runChecks(snapshot: latestSnapshot)
        lastCheckedAt = Date()
    }

    private func infoRow(_ title: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title).foregroundStyle(.secondary)
            Spacer(minLength: 12)
            Text(value).font(.system(.footnote, design: .monospaced)).multilineTextAlignment(.trailing)
        }
    }

    private func icon(for state: DiagnosticItem.State) -> String {
        switch state {
        case .passed: return "checkmark.circle.fill"
        case .informational: return "info.circle.fill"
        case .unavailable: return "xmark.circle.fill"
        }
    }

    private func color(for state: DiagnosticItem.State) -> Color {
        switch state {
        case .passed: return .green
        case .informational: return .blue
        case .unavailable: return .orange
        }
    }
}
