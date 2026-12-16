import Foundation

enum CapabilityID: String, CaseIterable, Identifiable {
    case exploit
    case privilegedAccess
    case bootstrap
    case packageManager
    case tweakInjection
    case persistence

    var id: String { rawValue }

    var title: String {
        switch self {
        case .exploit: return "Exploit compatibility"
        case .privilegedAccess: return "Privileged access"
        case .bootstrap: return "Bootstrap"
        case .packageManager: return "Package manager"
        case .tweakInjection: return "Tweak injection"
        case .persistence: return "Persistence"
        }
    }
}

enum CapabilityStatus: Equatable {
    case available
    case unavailable
    case requiresValidation
    case unsupported
}

struct CapabilityReport: Identifiable, Equatable {
    let id: CapabilityID
    let status: CapabilityStatus
    let detail: String
}
