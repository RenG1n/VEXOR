import Foundation

/// A locally saved research lead. Candidates are never treated as verified evidence.
struct EvidenceCandidate: Codable, Equatable, Identifiable {
    let id: UUID
    let machineIdentifier: String
    let operatingSystemVersion: String
    let osBuildVersion: String
    let sourceURL: URL
    let notes: String
    let category: String
    let reviewChecklist: EvidenceReviewChecklist
    let addedAt: Date
    let updatedAt: Date

    init(
        id: UUID = UUID(),
        machineIdentifier: String,
        operatingSystemVersion: String,
        osBuildVersion: String,
        sourceURL: URL,
        notes: String,
        category: String = "General",
        reviewChecklist: EvidenceReviewChecklist = .empty,
        addedAt: Date = Date(),
        updatedAt: Date? = nil
    ) {
        self.id = id
        self.machineIdentifier = machineIdentifier
        self.operatingSystemVersion = operatingSystemVersion
        self.osBuildVersion = osBuildVersion
        self.sourceURL = sourceURL
        self.notes = notes
        self.category = category
        self.reviewChecklist = reviewChecklist
        self.addedAt = addedAt
        self.updatedAt = updatedAt ?? addedAt
    }

    var targetDescription: String {
        "\(machineIdentifier) · iOS \(operatingSystemVersion) · \(osBuildVersion)"
    }

    var validationLabel: String {
        "Requires independent validation"
    }

    private enum CodingKeys: String, CodingKey {
        case id, machineIdentifier, operatingSystemVersion, osBuildVersion
        case sourceURL, notes, category, reviewChecklist, addedAt, updatedAt
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        machineIdentifier = try container.decode(String.self, forKey: .machineIdentifier)
        operatingSystemVersion = try container.decode(String.self, forKey: .operatingSystemVersion)
        osBuildVersion = try container.decode(String.self, forKey: .osBuildVersion)
        sourceURL = try container.decode(URL.self, forKey: .sourceURL)
        notes = try container.decodeIfPresent(String.self, forKey: .notes) ?? ""
        category = try container.decodeIfPresent(String.self, forKey: .category) ?? "General"
        reviewChecklist = try container.decodeIfPresent(EvidenceReviewChecklist.self, forKey: .reviewChecklist) ?? .empty
        addedAt = try container.decode(Date.self, forKey: .addedAt)
        updatedAt = try container.decodeIfPresent(Date.self, forKey: .updatedAt) ?? addedAt
    }
}

enum EvidenceCandidateError: LocalizedError {
    case missingField(String)
    case invalidSource
    case storageUnavailable

    var errorDescription: String? {
        switch self {
        case let .missingField(field):
            return "\(field) is required."
        case .invalidSource:
            return "Source must be a valid HTTPS URL with a host."
        case .storageUnavailable:
            return "The saved library is damaged. Import a valid backup before editing it."
        }
    }
}
