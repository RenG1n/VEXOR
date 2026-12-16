import Foundation

struct DiagnosticsService {
    func runChecks() -> [DiagnosticItem] {
        let snapshot = DeviceSnapshot.capture()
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
                title: "Exploit provider",
                detail: "No verified compatible exploit provider is configured.",
                state: .unavailable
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
