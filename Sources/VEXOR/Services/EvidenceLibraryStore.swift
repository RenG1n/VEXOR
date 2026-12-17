import Foundation
import Combine

/// Small local-only store for research leads. It never upgrades a candidate
/// into verified compatibility evidence.
@MainActor
final class EvidenceLibraryStore: ObservableObject {
    @Published private(set) var candidates: [EvidenceCandidate] = []
    @Published private(set) var history: [EvidenceChangeEvent] = []
    @Published private(set) var storageWarning: String?
    @Published private(set) var integrityIssues: [EvidenceIntegrityIssue] = []

    private let defaults: UserDefaults
    private let storageKey: String
    private let historyKey: String

    init(
        defaults: UserDefaults = .standard,
        storageKey: String = "vexor.evidence-candidates.v1",
        historyKey: String? = nil
    ) {
        self.defaults = defaults
        self.storageKey = storageKey
        self.historyKey = historyKey ?? storageKey + ".history"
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
        guard storageWarning == nil else { throw EvidenceCandidateError.storageUnavailable }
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
        record(action: .created, candidate: candidate, detail: "Created research lead")
        refreshIntegrity()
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
        guard storageWarning == nil else { throw EvidenceCandidateError.storageUnavailable }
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
            reviewChecklist: old.reviewChecklist,
            addedAt: old.addedAt,
            updatedAt: Date()
        )
        record(action: .updated, candidate: candidates[index], detail: "Updated research lead")
        refreshIntegrity()
        persist()
    }

    /// Saves self-reported review progress without changing compatibility evidence.
    func updateReviewChecklist(id: UUID, checklist: EvidenceReviewChecklist) {
        guard storageWarning == nil else { return }
        guard let index = candidates.firstIndex(where: { $0.id == id }) else { return }
        let old = candidates[index]
        candidates[index] = EvidenceCandidate(
            id: old.id,
            machineIdentifier: old.machineIdentifier,
            operatingSystemVersion: old.operatingSystemVersion,
            osBuildVersion: old.osBuildVersion,
            sourceURL: old.sourceURL,
            notes: old.notes,
            category: old.category,
            reviewChecklist: checklist,
            addedAt: old.addedAt,
            updatedAt: Date()
        )
        record(
            action: .reviewChecklistUpdated,
            candidate: candidates[index],
            detail: "Updated self-reported review checklist (\\(checklist.completedCount)/\\(checklist.totalCount))"
        )
        persist()
    }

    func candidate(id: UUID) -> EvidenceCandidate? {
        candidates.first { $0.id == id }
    }

    func removeCandidate(id: UUID) {
        guard storageWarning == nil else { return }
        guard let removed = candidates.first(where: { $0.id == id }) else { return }
        candidates.removeAll { $0.id == id }
        record(action: .deleted, candidate: removed, detail: "Deleted research lead")
        refreshIntegrity()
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
        let importedCount = merged.count - candidates.count
        candidates = merged.sorted { $0.addedAt > $1.addedAt }
        refreshIntegrity()
        if importedCount > 0 {
            history.insert(EvidenceChangeEvent(action: .imported, target: "\(importedCount) entries", detail: "Imported JSON backup"), at: 0)
            history = Array(history.prefix(200))
            persistHistory()
        }
        persist()
    }

    private func refreshIntegrity() {
        integrityIssues = EvidenceIntegrityAudit.inspect(candidates)
    }

    private func record(action: EvidenceChangeAction, candidate: EvidenceCandidate, detail: String) {
        history.insert(
            EvidenceChangeEvent(action: action, target: candidate.targetDescription, detail: detail),
            at: 0
        )
        history = Array(history.prefix(200))
        persistHistory()
    }

    private func load() {
        if let data = defaults.data(forKey: storageKey) {
            do {
                candidates = try JSONDecoder().decode([EvidenceCandidate].self, from: data)
            } catch {
                candidates = []
                storageWarning = "The saved library could not be decoded. Original data was preserved; inspect or export it before making changes."
            }
        }
        if let data = defaults.data(forKey: historyKey),
           let decoded = try? JSONDecoder().decode([EvidenceChangeEvent].self, from: data) {
            history = decoded
        }
        refreshIntegrity()
    }

    private func persist() {
        do {
            let data = try JSONEncoder().encode(candidates)
            defaults.set(data, forKey: storageKey)
            storageWarning = nil
        } catch {
            storageWarning = "The library could not be saved: \(error.localizedDescription)"
        }
    }

    private func persistHistory() {
        guard let data = try? JSONEncoder().encode(history) else { return }
        defaults.set(data, forKey: historyKey)
    }
}
