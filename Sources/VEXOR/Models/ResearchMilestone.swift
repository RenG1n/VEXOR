import Foundation

enum ResearchMilestoneStatus: Equatable {
    case verified
    case requiresEvidence
    case blocked
    case notImplemented

    var title: String {
        switch self {
        case .verified: return "Verified"
        case .requiresEvidence: return "Needs evidence"
        case .blocked: return "Blocked"
        case .notImplemented: return "Not implemented"
        }
    }
}

struct ResearchMilestone: Identifiable {
    let id: String
    let title: String
    let detail: String
    let status: ResearchMilestoneStatus
}
