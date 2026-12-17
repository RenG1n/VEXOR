import Foundation

/// A locally saved research lead. Candidates are never treated as verified evidence.
struct EvidenceCandidate: Codable, Equatable, Identifiable {
    let id: UUID
    let machineIdentifier: String
    let operatingSystemVersion: String
    let osBuildVersion: String
    let sourceURL: URL
    let notes: String
    let addedAt: Date

    init(
        id: UUID = UUID(),
        machineIdentifier: String,
        operatingSystemVersion: String,
        osBuildVersion: String,
        sourceURL: URL,
        notes: String,
        addedAt: Date = Date()
    ) {
        self.id = id
        self.machineIdentifier = machineIdentifier
        self.operatingSystemVersion = operatingSystemVersion
        self.osBuildVersion = osBuildVersion
        self.sourceURL = sourceURL
        self.notes = notes
        self.addedAt = addedAt
    }

    var targetDescription: String {
        "\(machineIdentifier) · iOS \(operatingSystemVersion) · \(osBuildVersion)"
    }

    var validationLabel: String {
        "Requires independent validation"
    }
}

enum EvidenceCandidateError: LocalizedError {
    case missingField(String)
    case invalidSource

    var errorDescription: String? {
        switch self {
        case let .missingField(field):
            return "\(field) is required."
        case .invalidSource:
            return "Source must be a valid HTTPS URL with a host."
        }
    }
}
