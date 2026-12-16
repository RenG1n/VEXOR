import Foundation

struct DiagnosticsService {
    private let exploitProvider: ExploitProvider

    init(exploitProvider: ExploitProvider = NoExploitProvider()) {
        self.exploitProvider = exploitProvider
    }

    func runChecks() -> [DiagnosticItem] {
        let snapshot = DeviceSnapshot.capture()
        let target = ExploitTarget(
            machineIdentifier: snapshot.machineIdentifier,
            operatingSystemVersion: snapshot.systemVersion
        )
        let assessment = exploitProvider.assessment(for: target)

        let exploitState: DiagnosticItem.State
        let exploitDetail: String
        switch assessment {
        case let .unavailable(reason):
            exploitState = .unavailable
            exploitDetail = reason
        case let .requiresValidation(reason):
            exploitState = .informational
            exploitDetail = reason
        case let .unsupported(reason):
            exploitState = .unavailable
            exploitDetail = reason
        }

        return [
            DiagnosticItem(
                id: "runtime",
                title: "Runtime identification",
                detail: "\(snapshot.systemName) \(snapshot.systemVersion) · \(snapshot.machineIdentifier)",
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
                detail: exploitDetail,
                state: exploitState
            ),
            DiagnosticItem(
                id: "privileges",
                title: "Privileged access",
                detail: "Kernel and root privileges have not been obtained.",
                state: .informational
            )
        ]
    }
}
