import XCTest
@testable import VEXOR

@MainActor
final class EvidenceLibraryBackupTests: XCTestCase {
    func testExportAndImportRoundTrip() throws {
        let suiteName = "VEXOR-BackupTests-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let original = EvidenceLibraryStore(defaults: defaults, storageKey: "original")
        try original.addCandidate(
            machineIdentifier: "iPhone14,7",
            operatingSystemVersion: "27.2.1",
            osBuildVersion: "22D_TEST",
            source: "https://research.example.org/report",
            notes: "Backup round trip"
        )

        let data = try original.exportBackup()
        let restored = EvidenceLibraryStore(defaults: defaults, storageKey: "restored")
        try restored.importBackup(from: data)

        XCTAssertEqual(restored.candidates.count, 1)
        XCTAssertEqual(restored.candidates.first?.targetDescription, original.candidates.first?.targetDescription)
        XCTAssertEqual(restored.candidates.first?.notes, "Backup round trip")
        XCTAssertEqual(restored.candidates.first?.validationLabel, "Requires independent validation")
    }

    func testImportMergesWithoutOverwritingExistingRecords() throws {
        let suiteName = "VEXOR-BackupTests-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let source = EvidenceLibraryStore(defaults: defaults, storageKey: "source")
        try source.addCandidate(
            machineIdentifier: "iPhone14,7",
            operatingSystemVersion: "27.2.1",
            osBuildVersion: "22D_TEST",
            source: "https://research.example.org/one",
            notes: "Original"
        )
        let data = try source.exportBackup()

        let destination = EvidenceLibraryStore(defaults: defaults, storageKey: "destination")
        try destination.importBackup(from: data)
        try destination.importBackup(from: data)

        XCTAssertEqual(destination.candidates.count, 1)
        XCTAssertEqual(destination.candidates.first?.notes, "Original")
    }

    func testOversizedBackupIsRejected() {
        let suiteName = "VEXOR-BackupTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let store = EvidenceLibraryStore(defaults: defaults, storageKey: "records")

        XCTAssertThrowsError(try store.importBackup(from: Data(repeating: 0, count: 2_000_001)))
        XCTAssertTrue(store.candidates.isEmpty)
    }

    func testUnsupportedSchemaVersionIsRejected() throws {
        let suiteName = "VEXOR-BackupTests-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let store = EvidenceLibraryStore(defaults: defaults, storageKey: "records")

        let json = """
        {
          "schemaVersion": 99,
          "exportedAt": "2026-12-17T00:00:00Z",
          "candidates": []
        }
        """.data(using: .utf8)!

        XCTAssertThrowsError(try store.importBackup(from: json))
        XCTAssertTrue(store.candidates.isEmpty)
    }
}
