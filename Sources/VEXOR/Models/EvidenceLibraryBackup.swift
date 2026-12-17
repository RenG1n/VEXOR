import Foundation

struct EvidenceLibraryBackup: Codable {
    static let currentSchemaVersion = 1

    let schemaVersion: Int
    let exportedAt: Date
    let candidates: [EvidenceCandidate]

    init(candidates: [EvidenceCandidate], exportedAt: Date = Date()) {
        self.schemaVersion = Self.currentSchemaVersion
        self.exportedAt = exportedAt
        self.candidates = candidates
    }
}

enum EvidenceBackupError: LocalizedError {
    case fileTooLarge
    case unsupportedVersion
    case tooManyEntries
    case invalidEntry

    var errorDescription: String? {
        switch self {
        case .fileTooLarge:
            return "The backup exceeds the 2 MB safety limit."
        case .unsupportedVersion:
            return "This backup uses an unsupported schema version."
        case .tooManyEntries:
            return "The backup contains more than 1,000 entries."
        case .invalidEntry:
            return "The backup contains an invalid entry or a non-HTTPS source."
        }
    }
}
