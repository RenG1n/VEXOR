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
        notes: String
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
            notes: noteText
        )
        candidates.insert(candidate, at: 0)
        persist()
    }

    func removeCandidate(id: UUID) {
        candidates.removeAll { $0.id == id }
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
