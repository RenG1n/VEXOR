import Foundation

/// Central read-only capability registry. It never changes system state.
struct CapabilityRegistry {
    func reports(for target: ExploitTarget, assessment: ExploitAssessment) -> [CapabilityReport] {
        let exploitReport: CapabilityReport
        switch assessment {
        case let .available(reason):
            exploitReport = CapabilityReport(id: .exploit, status: .available, detail: reason)
        case let .unavailable(reason):
            exploitReport = CapabilityReport(id: .exploit, status: .unavailable, detail: reason)
        case let .requiresValidation(reason):
            exploitReport = CapabilityReport(id: .exploit, status: .requiresValidation, detail: reason)
        case let .unsupported(reason):
            exploitReport = CapabilityReport(id: .exploit, status: .unsupported, detail: reason)
        }

        let targetLabel = target.exactTargetDescription
        return [
            exploitReport,
            CapabilityReport(id: .privilegedAccess, status: .unavailable,
                             detail: "No kernel or root privileges have been obtained for \(targetLabel)."),
            CapabilityReport(id: .bootstrap, status: .unavailable, detail: "Bootstrap installation is not implemented."),
            CapabilityReport(id: .packageManager, status: .unavailable, detail: "No package manager is bundled or installed."),
            CapabilityReport(id: .tweakInjection, status: .unavailable, detail: "Tweak injection is not implemented."),
            CapabilityReport(id: .persistence, status: .unavailable, detail: "No jailbreak persistence mechanism is implemented.")
        ]
    }
}
