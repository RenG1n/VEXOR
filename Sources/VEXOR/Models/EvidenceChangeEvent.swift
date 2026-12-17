import Foundation

enum EvidenceChangeAction: String, Codable, Equatable {
    case created
    case updated
    case deleted
    case imported
    case reviewChecklistUpdated

    var title: String {
        switch self {
        case .created: return "Created"
        case .updated: return "Updated"
        case .deleted: return "Deleted"
        case .imported: return "Imported"
        case .reviewChecklistUpdated: return "Review checklist updated"
        }
    }
}

/// A local audit entry. It stores a short target label, not source contents or secrets.
struct EvidenceChangeEvent: Codable, Equatable, Identifiable {
    let id: UUID
    let action: EvidenceChangeAction
    let target: String
    let detail: String
    let timestamp: Date

    init(
        id: UUID = UUID(),
        action: EvidenceChangeAction,
        target: String,
        detail: String,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.action = action
        self.target = target
        self.detail = detail
        self.timestamp = timestamp
    }
}
