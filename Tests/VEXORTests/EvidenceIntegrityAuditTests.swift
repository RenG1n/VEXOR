import XCTest
@testable import VEXOR

final class EvidenceIntegrityAuditTests: XCTestCase {
    func testCleanHTTPSResearchLeadHasNoIssues() {
        let candidate = EvidenceCandidate(
            machineIdentifier: "iPhone14,7",
            operatingSystemVersion: "27.2.1",
            osBuildVersion: "22D_TEST",
            sourceURL: URL(string: "https://research.example.org/report")!,
            notes: "Research source"
        )

        XCTAssertTrue(EvidenceIntegrityAudit.inspect([candidate]).isEmpty)
    }

    func testDuplicateIdentifiersAreReportedAsErrors() {
        let id = UUID()
        let first = EvidenceCandidate(
            id: id,
            machineIdentifier: "iPhone14,7",
            operatingSystemVersion: "27.2.1",
            osBuildVersion: "22D_TEST",
            sourceURL: URL(string: "https://research.example.org/one")!,
            notes: ""
        )
        let second = EvidenceCandidate(
            id: id,
            machineIdentifier: "iPhone14,7",
            operatingSystemVersion: "27.2.1",
            osBuildVersion: "22D_TEST",
            sourceURL: URL(string: "https://research.example.org/two")!,
            notes: ""
        )

        let issues = EvidenceIntegrityAudit.inspect([first, second])
        XCTAssertTrue(issues.contains { $0.id == "duplicate-id-\(id.uuidString)" && $0.severity == .error })
    }

    func testNonHTTPSSourceIsReported() {
        let candidate = EvidenceCandidate(
            machineIdentifier: "iPhone14,7",
            operatingSystemVersion: "27.2.1",
            osBuildVersion: "22D_TEST",
            sourceURL: URL(string: "http://research.example.org/report")!,
            notes: ""
        )

        XCTAssertTrue(EvidenceIntegrityAudit.inspect([candidate]).contains { $0.id == "source-\(candidate.id.uuidString)" })
    }

    func testDuplicateExactTargetsAreWarnings() {
        let first = EvidenceCandidate(
            machineIdentifier: "iPhone14,7",
            operatingSystemVersion: "27.2.1",
            osBuildVersion: "22D_TEST",
            sourceURL: URL(string: "https://research.example.org/one")!,
            notes: ""
        )
        let second = EvidenceCandidate(
            machineIdentifier: "iPhone14,7",
            operatingSystemVersion: "27.2.1",
            osBuildVersion: "22D_TEST",
            sourceURL: URL(string: "https://research.example.org/two")!,
            notes: ""
        )

        let issues = EvidenceIntegrityAudit.inspect([first, second])
        XCTAssertTrue(issues.contains { $0.id.hasPrefix("duplicate-target-") && $0.severity == .warning })
    }
    func testMissingTargetFieldsAndEmptyCategoryAreReported() {
        let candidate = EvidenceCandidate(
            machineIdentifier: " ",
            operatingSystemVersion: "27.2.1",
            osBuildVersion: "",
            sourceURL: URL(string: "https://research.example.org/report")!,
            notes: "",
            category: " "
        )

        let issues = EvidenceIntegrityAudit.inspect([candidate])
        XCTAssertTrue(issues.contains { $0.id == "missing-\(candidate.id.uuidString)" && $0.severity == .error })
        XCTAssertTrue(issues.contains { $0.id == "category-\(candidate.id.uuidString)" && $0.severity == .warning })
    }

}
