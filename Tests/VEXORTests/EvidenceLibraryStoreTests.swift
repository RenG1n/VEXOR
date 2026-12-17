import XCTest
@testable import VEXOR

@MainActor
final class EvidenceLibraryStoreTests: XCTestCase {
    func testCandidatePersistsAcrossStoreInstances() throws {
        let suiteName = "VEXOR-EvidenceTests-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let firstStore = EvidenceLibraryStore(defaults: defaults, storageKey: "test.records")
        try firstStore.addCandidate(
            machineIdentifier: "iPhone14,7",
            operatingSystemVersion: "27.2.1",
            osBuildVersion: "22D_TEST",
            source: "https://research.example.org/report",
            notes: "Initial research lead"
        )

        let reloadedStore = EvidenceLibraryStore(defaults: defaults, storageKey: "test.records")
        XCTAssertEqual(reloadedStore.candidates.count, 1)
        XCTAssertEqual(reloadedStore.candidates.first?.machineIdentifier, "iPhone14,7")
        XCTAssertEqual(reloadedStore.candidates.first?.validationLabel, "Requires independent validation")
    }

    func testNonHTTPSSourceIsRejected() {
        let suiteName = "VEXOR-EvidenceTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let store = EvidenceLibraryStore(defaults: defaults, storageKey: "test.records")

        XCTAssertThrowsError(try store.addCandidate(
            machineIdentifier: "iPhone14,7",
            operatingSystemVersion: "27.2.1",
            osBuildVersion: "22D_TEST",
            source: "http://research.example.org/report",
            notes: ""
        ))
        XCTAssertTrue(store.candidates.isEmpty)
    }

    func testLegacyStoredCandidateDecodesWithDefaultCategory() throws {
        let json = """
        {
          "id": "00000000-0000-0000-0000-000000000001",
          "machineIdentifier": "iPhone14,7",
          "operatingSystemVersion": "27.2.1",
          "osBuildVersion": "22D_TEST",
          "sourceURL": "https://research.example.org/legacy",
          "notes": "",
          "addedAt": 820454400
        }
        """.data(using: .utf8)!

        let candidate = try JSONDecoder().decode(EvidenceCandidate.self, from: json)
        XCTAssertEqual(candidate.category, "General")
        XCTAssertEqual(candidate.updatedAt, candidate.addedAt)
    }


    func testCandidateCanBeEditedAndPersistsUpdatedValues() throws {
        let suiteName = "VEXOR-EvidenceTests-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let store = EvidenceLibraryStore(defaults: defaults, storageKey: "test.records")
        try store.addCandidate(
            machineIdentifier: "iPhone14,7",
            operatingSystemVersion: "27.2.1",
            osBuildVersion: "22D_TEST",
            source: "https://research.example.org/original",
            notes: "Before",
            category: "General"
        )
        let original = try XCTUnwrap(store.candidates.first)
        try store.updateCandidate(
            id: original.id,
            machineIdentifier: "iPhone14,7",
            operatingSystemVersion: "27.2.2",
            osBuildVersion: "22E_TEST",
            source: "https://research.example.org/updated",
            notes: "After",
            category: "Kernel"
        )
        let updated = try XCTUnwrap(store.candidate(id: original.id))
        XCTAssertEqual(updated.id, original.id)
        XCTAssertEqual(updated.addedAt, original.addedAt)
        XCTAssertGreaterThanOrEqual(updated.updatedAt, original.updatedAt)
        XCTAssertEqual(updated.operatingSystemVersion, "27.2.2")
        XCTAssertEqual(updated.category, "Kernel")
        XCTAssertEqual(updated.notes, "After")

        let reloaded = EvidenceLibraryStore(defaults: defaults, storageKey: "test.records")
        XCTAssertEqual(reloaded.candidate(id: original.id)?.sourceURL.absoluteString, "https://research.example.org/updated")
    }

    func testEditRejectsInvalidSourceWithoutChangingRecord() throws {
        let suiteName = "VEXOR-EvidenceTests-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let store = EvidenceLibraryStore(defaults: defaults, storageKey: "test.records")
        try store.addCandidate(
            machineIdentifier: "iPhone14,7",
            operatingSystemVersion: "27.2.1",
            osBuildVersion: "22D_TEST",
            source: "https://research.example.org/original",
            notes: "Keep"
        )
        let original = try XCTUnwrap(store.candidates.first)
        XCTAssertThrowsError(try store.updateCandidate(
            id: original.id,
            machineIdentifier: "iPhone14,7",
            operatingSystemVersion: "27.2.1",
            osBuildVersion: "22D_TEST",
            source: "file:///private/data",
            notes: "Changed",
            category: "General"
        ))
        XCTAssertEqual(store.candidate(id: original.id), original)
    }

    func testCandidateCanBeRemoved() throws {
        let suiteName = "VEXOR-EvidenceTests-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let store = EvidenceLibraryStore(defaults: defaults, storageKey: "test.records")

        try store.addCandidate(
            machineIdentifier: "iPhone14,7",
            operatingSystemVersion: "27.2.1",
            osBuildVersion: "22D_TEST",
            source: "https://research.example.org/report",
            notes: ""
        )
        let id = try XCTUnwrap(store.candidates.first?.id)
        store.removeCandidate(id: id)

        XCTAssertTrue(store.candidates.isEmpty)
    }
}
