import Foundation

/// A maintainer-facing checklist for documenting review work on a research lead.
/// Completion is self-reported metadata and never verifies an exploit or enables a capability.
enum EvidenceReviewCriterion: String, CaseIterable, Codable, Identifiable {
    case exactTargetConfirmed
    case reproducibleProcedure
    case independentReview
    case recoveryProcedure
    case platformMitigations
    case provenanceAndLicense

    var id: String { rawValue }

    var title: String {
        switch self {
        case .exactTargetConfirmed: return "Exact device and OS build confirmed"
        case .reproducibleProcedure: return "Reproduction procedure documented"
        case .independentReview: return "Independent review completed"
        case .recoveryProcedure: return "Recovery and failure procedure documented"
        case .platformMitigations: return "Required platform mitigations reviewed"
        case .provenanceAndLicense: return "Code provenance and license reviewed"
        }
    }
}

struct EvidenceReviewChecklist: Codable, Equatable {
    var exactTargetConfirmed: Bool
    var reproducibleProcedure: Bool
    var independentReview: Bool
    var recoveryProcedure: Bool
    var platformMitigations: Bool
    var provenanceAndLicense: Bool

    static let empty = EvidenceReviewChecklist()

    init(
        exactTargetConfirmed: Bool = false,
        reproducibleProcedure: Bool = false,
        independentReview: Bool = false,
        recoveryProcedure: Bool = false,
        platformMitigations: Bool = false,
        provenanceAndLicense: Bool = false
    ) {
        self.exactTargetConfirmed = exactTargetConfirmed
        self.reproducibleProcedure = reproducibleProcedure
        self.independentReview = independentReview
        self.recoveryProcedure = recoveryProcedure
        self.platformMitigations = platformMitigations
        self.provenanceAndLicense = provenanceAndLicense
    }

    var completedCount: Int {
        EvidenceReviewCriterion.allCases.filter { isComplete($0) }.count
    }

    var totalCount: Int {
        EvidenceReviewCriterion.allCases.count
    }

    var isComplete: Bool {
        completedCount == totalCount
    }

    func isComplete(_ criterion: EvidenceReviewCriterion) -> Bool {
        switch criterion {
        case .exactTargetConfirmed: return exactTargetConfirmed
        case .reproducibleProcedure: return reproducibleProcedure
        case .independentReview: return independentReview
        case .recoveryProcedure: return recoveryProcedure
        case .platformMitigations: return platformMitigations
        case .provenanceAndLicense: return provenanceAndLicense
        }
    }

    func toggling(_ criterion: EvidenceReviewCriterion) -> EvidenceReviewChecklist {
        var copy = self
        switch criterion {
        case .exactTargetConfirmed: copy.exactTargetConfirmed.toggle()
        case .reproducibleProcedure: copy.reproducibleProcedure.toggle()
        case .independentReview: copy.independentReview.toggle()
        case .recoveryProcedure: copy.recoveryProcedure.toggle()
        case .platformMitigations: copy.platformMitigations.toggle()
        case .provenanceAndLicense: copy.provenanceAndLicense.toggle()
        }
        return copy
    }

    private enum CodingKeys: String, CodingKey {
        case exactTargetConfirmed
        case reproducibleProcedure
        case independentReview
        case recoveryProcedure
        case platformMitigations
        case provenanceAndLicense
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        exactTargetConfirmed = try container.decodeIfPresent(Bool.self, forKey: .exactTargetConfirmed) ?? false
        reproducibleProcedure = try container.decodeIfPresent(Bool.self, forKey: .reproducibleProcedure) ?? false
        independentReview = try container.decodeIfPresent(Bool.self, forKey: .independentReview) ?? false
        recoveryProcedure = try container.decodeIfPresent(Bool.self, forKey: .recoveryProcedure) ?? false
        platformMitigations = try container.decodeIfPresent(Bool.self, forKey: .platformMitigations) ?? false
        provenanceAndLicense = try container.decodeIfPresent(Bool.self, forKey: .provenanceAndLicense) ?? false
    }
}
