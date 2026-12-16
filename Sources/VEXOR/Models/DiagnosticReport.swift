import Foundation

/// A privacy-conscious, plain-text snapshot of the app's read-only diagnostics.
/// The export intentionally omits the device name, serial number, and UDID.
struct DiagnosticReport {
    let snapshot: DeviceSnapshot
    let items: [DiagnosticItem]
    let generatedAt: Date

    init(
        snapshot: DeviceSnapshot,
        items: [DiagnosticItem],
        generatedAt: Date = Date()
    ) {
        self.snapshot = snapshot
        self.items = items
        self.generatedAt = generatedAt
    }

    var plainText: String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]

        let build = snapshot.osBuildVersion ?? "Unavailable"
        let environment = snapshot.isSimulator ? "iOS Simulator" : "Physical device"
        var lines = [
            "VEXOR Diagnostic Report",
            "Generated: \(formatter.string(from: generatedAt))",
            "",
            "Target",
            "Hardware: \(snapshot.machineIdentifier)",
            "System: \(snapshot.systemName) \(snapshot.systemVersion)",
            "OS build: \(build)",
            "Environment: \(environment)",
            "",
            "Checks"
        ]

        lines.append(contentsOf: items.map { item in
            "- [\(stateLabel(for: item.state))] \(item.title): \(item.detail)"
        })

        lines.append(contentsOf: [
            "",
            "Limitations",
            "This report contains read-only diagnostics. It does not prove jailbreak compatibility or privileged access.",
            "No serial number, UDID, or device name is included."
        ])

        return lines.joined(separator: "\n")
    }

    private func stateLabel(for state: DiagnosticItem.State) -> String {
        switch state {
        case .passed:
            return "OK"
        case .informational:
            return "REVIEW"
        case .unavailable:
            return "UNAVAILABLE"
        }
    }
}
