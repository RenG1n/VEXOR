import Foundation

/// A privacy-conscious, read-only snapshot of VEXOR diagnostics.
/// Device name, serial number, and UDID are intentionally excluded from every export format.
struct DiagnosticReport {
    static let currentSchemaVersion = 1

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
            "- [\(textStateLabel(for: item.state))] \(item.title): \(item.detail)"
        })

        lines.append(contentsOf: [
            "",
            "Limitations",
            "This report contains read-only diagnostics. It does not prove jailbreak compatibility or privileged access.",
            "No serial number, UDID, or device name is included."
        ])

        return lines.joined(separator: "\n")
    }

    /// Encodes a versioned JSON report suitable for archiving or external review.
    /// The payload is deliberately assembled field-by-field instead of encoding
    /// DeviceSnapshot, which contains the private device name.
    func jsonData() throws -> Data {
        let payload = JSONPayload(
            schemaVersion: Self.currentSchemaVersion,
            reportType: "vexor-diagnostic-report",
            generatedAt: generatedAt,
            target: JSONTarget(
                hardwareIdentifier: snapshot.machineIdentifier,
                systemName: snapshot.systemName,
                systemVersion: snapshot.systemVersion,
                osBuildVersion: snapshot.osBuildVersion,
                environment: snapshot.isSimulator ? "simulator" : "physical-device"
            ),
            checks: items.map { item in
                JSONCheck(
                    id: item.id,
                    title: item.title,
                    detail: item.detail,
                    state: jsonStateLabel(for: item.state)
                )
            },
            limitations: [
                "Read-only diagnostic observations only.",
                "This report does not prove jailbreak compatibility or privileged access.",
                "No exploit, bypass, bootstrap, package installation, code injection, or persistence action is performed."
            ],
            privacy: [
                "Device name is excluded.",
                "Serial number is excluded.",
                "UDID is excluded."
            ]
        )

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(payload)
    }

    private func textStateLabel(for state: DiagnosticItem.State) -> String {
        switch state {
        case .passed: return "OK"
        case .informational: return "REVIEW"
        case .unavailable: return "UNAVAILABLE"
        }
    }

    private func jsonStateLabel(for state: DiagnosticItem.State) -> String {
        switch state {
        case .passed: return "passed"
        case .informational: return "requires_review"
        case .unavailable: return "unavailable"
        }
    }
}

private struct JSONPayload: Encodable {
    let schemaVersion: Int
    let reportType: String
    let generatedAt: Date
    let target: JSONTarget
    let checks: [JSONCheck]
    let limitations: [String]
    let privacy: [String]
}

private struct JSONTarget: Encodable {
    let hardwareIdentifier: String
    let systemName: String
    let systemVersion: String
    let osBuildVersion: String?
    let environment: String
}

private struct JSONCheck: Encodable {
    let id: String
    let title: String
    let detail: String
    let state: String
}
