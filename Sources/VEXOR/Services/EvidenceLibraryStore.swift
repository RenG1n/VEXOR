import Foundation
import Combine

/// Small local-only store for research leads. It never upgrades a candidate
/// into verified compatibility evidence.
@MainActor
final class EvidenceLibraryStore: ObservableObject {
    @Published private(set) var candidates: [EvidenceCandidate] = []

    private let defaults: UserDefaults
    private let storageKey: String

    init(
        defaults: UserDefaults = .standard,
        storageKey: String = "vexor.evidence-candidates.v1"
    ) {
        self.defaults = defaults
        self.storageKey = storageKey
        load()
    }

    func addCandidate(
        machineIdentifier: String,
        operatingSystemVersion: String,
        osBuildVersion: String,
        source: String,
        notes: String,
        category: String = "General"
    ) throws {
        let machine = machineIdentifier.trimmingCharacters(in: .whitespacesAndNewlines)
        let version = operatingSystemVersion.trimmingCharacters(in: .whitespacesAndNewlines)
        let build = osBuildVersion.trimmingCharacters(in: .whitespacesAndNewlines)
        let sourceText = source.trimmingCharacters(in: .whitespacesAndNewlines)
        let noteText = notes.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !machine.isEmpty else { throw EvidenceCandidateError.missingField("Hardware identifier") }
        guard !version.isEmpty else { throw EvidenceCandidateError.missingField("iOS version") }
        guard !build.isEmpty else { throw EvidenceCandidateError.missingField("OS build") }
        guard let url = URL(string: sourceText),
              url.scheme?.lowercased() == "https",
              let host = url.host,
              !host.isEmpty else {
            throw EvidenceCandidateError.invalidSource
        }

        let candidate = EvidenceCandidate(
            machineIdentifier: machine,
            operatingSystemVersion: version,
            osBuildVersion: build,
            sourceURL: url,
            notes: noteText,
            category: category
        )
        candidates.insert(candidate, at: 0)
        persist()
    }


    /// Updates a saved lead without changing its identity or creation date.
    func updateCandidate(
        id: UUID,
        machineIdentifier: String,
        operatingSystemVersion: String,
        osBuildVersion: String,
        source: String,
        notes: String,
        category: String
    ) throws {
        guard let index = candidates.firstIndex(where: { $0.id == id }) else { return }
        let machine = machineIdentifier.trimmingCharacters(in: .whitespacesAndNewlines)
        let version = operatingSystemVersion.trimmingCharacters(in: .whitespacesAndNewlines)
        let build = osBuildVersion.trimmingCharacters(in: .whitespacesAndNewlines)
        let sourceText = source.trimmingCharacters(in: .whitespacesAndNewlines)
        let noteText = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        let categoryText = category.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !machine.isEmpty else { throw EvidenceCandidateError.missingField("Hardware identifier") }
        guard !version.isEmpty else { throw EvidenceCandidateError.missingField("iOS version") }
        guard !build.isEmpty else { throw EvidenceCandidateError.missingField("OS build") }
        guard let url = URL(string: sourceText),
              url.scheme?.lowercased() == "https",
              let host = url.host, !host.isEmpty else {
            throw EvidenceCandidateError.invalidSource
        }

        let old = candidates[index]
        candidates[index] = EvidenceCandidate(
            id: old.id,
            machineIdentifier: machine,
            operatingSystemVersion: version,
            osBuildVersion: build,
            sourceURL: url,
            notes: noteText,
            category: categoryText.isEmpty ? "General" : categoryText,
            addedAt: old.addedAt,
            updatedAt: Date()
        )
        persist()
    }

    func candidate(id: UUID) -> EvidenceCandidate? {
        candidates.first { $0.id == id }
    }

    func removeCandidate(id: UUID) {
        candidates.removeAll { $0.id == id }
        persist()
    }

    func exportBackup() throws -> Data {
        let backup = EvidenceLibraryBackup(candidates: candidates)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(backup)
    }

    /// Imports a backup by merging unique IDs. Existing records are never
    /// overwritten, and imported records remain unverified research leads.
    func importBackup(from data: Data) throws {
        guard data.count <= 2_000_000 else {
            throw EvidenceBackupError.fileTooLarge
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let backup = try decoder.decode(EvidenceLibraryBackup.self, from: data)

        guard backup.schemaVersion == EvidenceLibraryBackup.currentSchemaVersion else {
            throw EvidenceBackupError.unsupportedVersion
        }
        guard backup.candidates.count <= 1_000 else {
            throw EvidenceBackupError.tooManyEntries
        }

        for candidate in backup.candidates {
            let machine = candidate.machineIdentifier.trimmingCharacters(in: .whitespacesAndNewlines)
            let version = candidate.operatingSystemVersion.trimmingCharacters(in: .whitespacesAndNewlines)
            let build = candidate.osBuildVersion.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !machine.isEmpty, !version.isEmpty, !build.isEmpty,
                  candidate.sourceURL.scheme?.lowercased() == "https",
                  let host = candidate.sourceURL.host, !host.isEmpty else {
                throw EvidenceBackupError.invalidEntry
            }
        }

        var merged = candidates
        var seenIDs = Set(merged.map(\.id))
        for candidate in backup.candidates where seenIDs.insert(candidate.id).inserted {
            merged.append(candidate)
        }
        candidates = merged.sorted { $0.addedAt > $1.addedAt }
        persist()
    }

    private func load() {
        guard let data = defaults.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([EvidenceCandidate].self, from: data) else {
            candidates = []
            return
        }
        candidates = decoded
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(candidates) else { return }
        defaults.set(data, forKey: storageKey)
    }
}
