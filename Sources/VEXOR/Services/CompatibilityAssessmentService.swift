import Foundation

/// Performs strict, read-only matching against an explicit evidence catalogue.
struct CompatibilityAssessmentService {
    private let evidenceCatalogue: [CompatibilityEvidence]

    /// The production catalogue is intentionally empty until exact-target
    /// evidence has been independently reviewed and added.
    init(evidenceCatalogue: [CompatibilityEvidence] = []) {
        self.evidenceCatalogue = evidenceCatalogue
    }

    func assessment(for target: ExploitTarget) -> ExploitAssessment {
        guard !target.machineIdentifier.isEmpty,
              !target.operatingSystemVersion.isEmpty else {
            return .requiresValidation(
                reason: "Hardware identifier or iOS version is missing."
            )
        }

        guard let build = target.osBuildVersion, !build.isEmpty else {
            return .requiresValidation(
                reason: "The Darwin OS build could not be read; exact-build matching is not possible."
            )
        }

        let exactMatches = evidenceCatalogue.filter { $0.matches(target) }

        if let validatedEvidence = exactMatches.first(where: \.independentlyValidated) {
            return .available(reason: validatedEvidence.validationSummary)
        }

        if let pendingEvidence = exactMatches.first {
            return .requiresValidation(
                reason: pendingEvidence.validationSummary.isEmpty
                    ? "A matching record exists but has not passed independent validation."
                    : pendingEvidence.validationSummary
            )
        }

        let hasSameHardwareAndVersion = evidenceCatalogue.contains {
            $0.machineIdentifier == target.machineIdentifier
                && $0.operatingSystemVersion == target.operatingSystemVersion
        }

        if hasSameHardwareAndVersion {
            return .unsupported(
                reason: "Evidence exists for this model and iOS version, but not for build \(build)."
            )
        }

        return .unavailable(
            reason: "No exact-target evidence is registered for \(target.exactTargetDescription)."
        )
    }
}

/// Default provider backed by the strict evidence matcher.
/// It reports unavailable until maintainers add reviewed exact-build evidence.
struct EvidenceBasedExploitProvider: ExploitProvider {
    let identifier = "vexor.provider.evidence"
    let displayName = "Evidence-based compatibility"

    private let service: CompatibilityAssessmentService

    init(evidenceCatalogue: [CompatibilityEvidence] = []) {
        service = CompatibilityAssessmentService(evidenceCatalogue: evidenceCatalogue)
    }

    func assessment(for target: ExploitTarget) -> ExploitAssessment {
        service.assessment(for: target)
    }
}
