import Foundation

struct DiagnosticsService {
    private let exploitProvider: ExploitProvider
    private let capabilityRegistry: CapabilityRegistry

    init(
        exploitProvider: ExploitProvider = EvidenceBasedExploitProvider(),
        capabilityRegistry: CapabilityRegistry = CapabilityRegistry()
    ) {
        self.exploitProvider = exploitProvider
        self.capabilityRegistry = capabilityRegistry
    }

    func runChecks(snapshot: DeviceSnapshot = DeviceSnapshot.capture()) -> [DiagnosticItem] {
        let target = ExploitTarget(
            machineIdentifier: snapshot.machineIdentifier,
            operatingSystemVersion: snapshot.systemVersion,
            osBuildVersion: snapshot.osBuildVersion
        )
        let assessment = exploitProvider.assessment(for: target)
        let reports = capabilityRegistry.reports(for: target, assessment: assessment)
        let exploitReport = reports.first { $0.id == .exploit }

        let runtimeDetail = [
            "\(snapshot.systemName) \(snapshot.systemVersion)",
            snapshot.osBuildVersion.map { "Build \($0)" },
            snapshot.machineIdentifier
        ].compactMap { $0 }.joined(separator: " · ")

        let exploitState: DiagnosticItem.State
        switch exploitReport?.status {
        case .some(.available):
            exploitState = .passed
        case .some(.requiresValidation):
            exploitState = .informational
        case .some(.unavailable), .some(.unsupported), .none:
            exploitState = .unavailable
        }

        let capabilityItems = reports.filter { $0.id != .exploit }.map { report in
            let state: DiagnosticItem.State
            switch report.status {
            case .available:
                state = .passed
            case .requiresValidation:
                state = .informational
            case .unavailable, .unsupported:
                state = .unavailable
            }

            return DiagnosticItem(
                id: "capability-\(report.id.rawValue)",
                title: report.id.title,
                detail: report.detail,
                state: state
            )
        }

        let targetAssessment = TargetProfileAssessmentService().assess(snapshot)
        let targetProfileItem = DiagnosticItem(
            id: "target-profile",
            title: "Exact target profile",
            detail: targetAssessment.detail,
            state: targetAssessment.isMatched ? .passed : .informational
        )

        return [
            targetProfileItem,
            DiagnosticItem(
                id: "runtime",
                title: "Runtime identification",
                detail: runtimeDetail,
                state: .passed
            ),
            DiagnosticItem(
                id: "environment",
                title: "Execution environment",
                detail: snapshot.isSimulator ? "Running in the iOS Simulator" : "Running on a physical device",
                state: .passed
            ),
            DiagnosticItem(
                id: "exploit",
                title: exploitProvider.displayName,
                detail: exploitReport?.detail ?? "No exploit assessment is available.",
                state: exploitState
            )
        ] + capabilityItems
    }
}
