import Foundation

enum EvidenceIntegritySeverity: String, Codable, Equatable {
    case warning
    case error

    var title: String {
        switch self {
        case .warning: return "Warning"
        case .error: return "Error"
        }
    }
}

struct EvidenceIntegrityIssue: Equatable, Identifiable {
    let id: String
    let severity: EvidenceIntegritySeverity
    let message: String
    let affectedCount: Int
}

enum EvidenceIntegrityAudit {
    static func inspect(_ candidates: [EvidenceCandidate]) -> [EvidenceIntegrityIssue] {
        var issues: [EvidenceIntegrityIssue] = []

        let duplicateIDs = Dictionary(grouping: candidates, by: \.id)
            .filter { $0.value.count > 1 }
        for (id, entries) in duplicateIDs {
            issues.append(EvidenceIntegrityIssue(
                id: "duplicate-id-\(id.uuidString)",
                severity: .error,
                message: "Duplicate record identifier detected.",
                affectedCount: entries.count
            ))
        }

        for candidate in candidates {
            let missingFields = [
                candidate.machineIdentifier.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "hardware" : nil,
                candidate.operatingSystemVersion.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "iOS version" : nil,
                candidate.osBuildVersion.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "OS build" : nil
            ].compactMap { $0 }

            if !missingFields.isEmpty {
                issues.append(EvidenceIntegrityIssue(
                    id: "missing-\(candidate.id.uuidString)",
                    severity: .error,
                    message: "Record is missing: \(missingFields.joined(separator: ", ")).",
                    affectedCount: 1
                ))
            }

            if candidate.sourceURL.scheme?.lowercased() != "https"
                || candidate.sourceURL.host?.isEmpty != false {
                issues.append(EvidenceIntegrityIssue(
                    id: "source-\(candidate.id.uuidString)",
                    severity: .error,
                    message: "Record source is not a valid HTTPS URL.",
                    affectedCount: 1
                ))
            }

            if candidate.category.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                issues.append(EvidenceIntegrityIssue(
                    id: "category-\(candidate.id.uuidString)",
                    severity: .warning,
                    message: "Record has an empty category; it should be classified as General.",
                    affectedCount: 1
                ))
            }
        }

        let targetGroups = Dictionary(grouping: candidates, by: \.targetDescription)
            .filter { $0.value.count > 1 }
        for (target, entries) in targetGroups {
            issues.append(EvidenceIntegrityIssue(
                id: "duplicate-target-\(target)",
                severity: .warning,
                message: "Multiple research leads reference the same exact target.",
                affectedCount: entries.count
            ))
        }

        return issues.sorted {
            if $0.severity != $1.severity { return $0.severity == .error }
            return $0.id < $1.id
        }
    }
}
