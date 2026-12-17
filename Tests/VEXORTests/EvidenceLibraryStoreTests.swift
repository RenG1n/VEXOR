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
        XCTAssertEqual(candidate.reviewChecklist, .empty)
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
        let initial = try XCTUnwrap(store.candidates.first)
        let partialChecklist = EvidenceReviewChecklist(
            exactTargetConfirmed: true,
            reproducibleProcedure: true
        )
        store.updateReviewChecklist(id: initial.id, checklist: partialChecklist)
        let original = try XCTUnwrap(store.candidate(id: initial.id))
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
        XCTAssertEqual(updated.reviewChecklist, partialChecklist)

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


    func testChangeHistoryPersistsAndTracksCreateEditDelete() throws {
        let suiteName = "VEXOR-EvidenceTests-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let store = EvidenceLibraryStore(defaults: defaults, storageKey: "test.records")
        try store.addCandidate(
            machineIdentifier: "iPhone14,7",
            operatingSystemVersion: "27.2.1",
            osBuildVersion: "22D_TEST",
            source: "https://research.example.org/one",
            notes: "Initial"
        )
        let item = try XCTUnwrap(store.candidates.first)
        try store.updateCandidate(
            id: item.id,
            machineIdentifier: item.machineIdentifier,
            operatingSystemVersion: item.operatingSystemVersion,
            osBuildVersion: item.osBuildVersion,
            source: "https://research.example.org/two",
            notes: "Edited",
            category: "Kernel"
        )
        store.removeCandidate(id: item.id)

        let reloaded = EvidenceLibraryStore(defaults: defaults, storageKey: "test.records")
        XCTAssertEqual(reloaded.history.map(\.action), [.deleted, .updated, .created])
        XCTAssertEqual(reloaded.history.count, 3)
    }

    func testCorruptLibraryIsPreservedAndMutationsAreBlocked() throws {
        let suiteName = "VEXOR-EvidenceTests-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let corruptData = Data([0x00, 0xFF, 0x13, 0x37])
        defaults.set(corruptData, forKey: "test.records")

        let store = EvidenceLibraryStore(defaults: defaults, storageKey: "test.records")
        XCTAssertNotNil(store.storageWarning)
        XCTAssertEqual(defaults.data(forKey: "test.records"), corruptData)
        XCTAssertThrowsError(try store.addCandidate(
            machineIdentifier: "iPhone14,7",
            operatingSystemVersion: "27.2.1",
            osBuildVersion: "22D_TEST",
            source: "https://research.example.org/one",
            notes: ""
        ))
        XCTAssertEqual(defaults.data(forKey: "test.records"), corruptData)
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
    func testReviewChecklistPersistsAndNeverVerifiesCandidate() throws {
        let suiteName = "VEXOR-EvidenceTests-\\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let store = EvidenceLibraryStore(defaults: defaults, storageKey: "test.records")
        try store.addCandidate(
            machineIdentifier: "iPhone14,7",
            operatingSystemVersion: "27.2.1",
            osBuildVersion: "24B156",
            source: "https://research.example.org/terminus",
            notes: "Kernel read/write research lead"
        )
        let candidate = try XCTUnwrap(store.candidates.first)
        let completeChecklist = EvidenceReviewChecklist(
            exactTargetConfirmed: true,
            reproducibleProcedure: true,
            independentReview: true,
            recoveryProcedure: true,
            platformMitigations: true,
            provenanceAndLicense: true
        )

        store.updateReviewChecklist(id: candidate.id, checklist: completeChecklist)

        let updated = try XCTUnwrap(store.candidate(id: candidate.id))
        XCTAssertEqual(updated.reviewChecklist.completedCount, 6)
        XCTAssertTrue(updated.reviewChecklist.isComplete)
        XCTAssertEqual(updated.validationLabel, "Requires independent validation")
        XCTAssertEqual(store.history.first?.action, .reviewChecklistUpdated)

        let reloaded = EvidenceLibraryStore(defaults: defaults, storageKey: "test.records")
        XCTAssertEqual(reloaded.candidate(id: candidate.id)?.reviewChecklist, completeChecklist)
        XCTAssertEqual(reloaded.candidate(id: candidate.id)?.validationLabel, "Requires independent validation")
    }

    func testChecklistStartsEmptyAndTogglingIsImmutable() {
        let checklist = EvidenceReviewChecklist.empty
        let changed = checklist.toggling(.exactTargetConfirmed)

        XCTAssertEqual(checklist.completedCount, 0)
        XCTAssertEqual(changed.completedCount, 1)
        XCTAssertTrue(changed.isComplete(.exactTargetConfirmed))
        XCTAssertFalse(checklist.isComplete(.exactTargetConfirmed))
        XCTAssertFalse(changed.isComplete)
    }

    func testReviewChecklistRoundTripsThroughJSONBackup() throws {
        let suiteName = "VEXOR-EvidenceTests-\\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let sourceStore = EvidenceLibraryStore(defaults: defaults, storageKey: "source.records")
        try sourceStore.addCandidate(
            machineIdentifier: "iPhone14,7",
            operatingSystemVersion: "27.2.1",
            osBuildVersion: "24B156",
            source: "https://research.example.org/backup",
            notes: "Checklist backup test"
        )
        let candidate = try XCTUnwrap(sourceStore.candidates.first)
        let checklist = EvidenceReviewChecklist(
            exactTargetConfirmed: true,
            reproducibleProcedure: true,
            independentReview: false,
            recoveryProcedure: true,
            platformMitigations: false,
            provenanceAndLicense: true
        )
        sourceStore.updateReviewChecklist(id: candidate.id, checklist: checklist)
        let backup = try sourceStore.exportBackup()

        let restoredStore = EvidenceLibraryStore(defaults: defaults, storageKey: "restored.records")
        try restoredStore.importBackup(from: backup)

        XCTAssertEqual(restoredStore.candidate(id: candidate.id)?.reviewChecklist, checklist)
        XCTAssertEqual(restoredStore.candidate(id: candidate.id)?.validationLabel, "Requires independent validation")
    }

}
