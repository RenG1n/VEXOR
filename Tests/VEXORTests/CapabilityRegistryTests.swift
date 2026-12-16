import XCTest
@testable import VEXOR

final class CapabilityRegistryTests: XCTestCase {
    func testDefaultRegistryReportsAllJailbreakComponentsUnavailable() {
        let target = ExploitTarget(machineIdentifier: "iPhone14,7", operatingSystemVersion: "27.2.1")
        let reports = CapabilityRegistry().reports(
            for: target,
            assessment: NoExploitProvider().assessment(for: target)
        )

        XCTAssertEqual(Set(reports.map(\.id)), Set(CapabilityID.allCases))
        XCTAssertEqual(reports.count, CapabilityID.allCases.count)
        XCTAssertTrue(reports.allSatisfy { $0.status == .unavailable })
        XCTAssertTrue(reports.allSatisfy { !$0.detail.isEmpty })
    }

    func testRegistryPreservesValidationState() {
        let target = ExploitTarget(machineIdentifier: "iPhone14,7", operatingSystemVersion: "27.2.1")
        let reports = CapabilityRegistry().reports(
            for: target,
            assessment: .requiresValidation(reason: "Independent validation is pending.")
        )
        XCTAssertEqual(reports.first(where: { $0.id == .exploit })?.status, .requiresValidation)
    }

    func testRegistryCanRepresentVerifiedExploitAssessment() {
        let target = ExploitTarget(
            machineIdentifier: "iPhone14,7",
            operatingSystemVersion: "27.2.1",
            osBuildVersion: "TEST-BUILD"
        )
        let reports = CapabilityRegistry().reports(
            for: target,
            assessment: .available(reason: "Exact-target evidence was independently validated.")
        )

        XCTAssertEqual(
            reports.first(where: { $0.id == .exploit })?.status,
            .available
        )
    }
}
