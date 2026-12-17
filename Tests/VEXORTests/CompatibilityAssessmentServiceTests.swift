import XCTest
@testable import VEXOR

final class CompatibilityAssessmentServiceTests: XCTestCase {
    private let target = ExploitTarget(
        machineIdentifier: "iPhone14,7",
        operatingSystemVersion: "27.2.1",
        osBuildVersion: "22D_TEST"
    )

    func testEmptyCatalogueNeverClaimsCompatibility() {
        let result = CompatibilityAssessmentService().assessment(for: target)

        guard case .unavailable = result else {
            XCTFail("An empty evidence catalogue must never report compatibility.")
            return
        }
    }

    func testMissingBuildRequiresValidation() {
        let targetWithoutBuild = ExploitTarget(
            machineIdentifier: "iPhone14,7",
            operatingSystemVersion: "27.2.1"
        )

        let result = CompatibilityAssessmentService().assessment(for: targetWithoutBuild)

        guard case .requiresValidation = result else {
            XCTFail("A missing OS build must require validation.")
            return
        }
    }

    func testDifferentHardwareDoesNotMatch() {
        let evidence = makeEvidence(machine: "iPhone15,2")
        let result = CompatibilityAssessmentService(evidenceCatalogue: [evidence])
            .assessment(for: target)

        guard case .unavailable = result else {
            XCTFail("Evidence for different hardware must not match.")
            return
        }
    }

    func testDifferentOSBuildIsRejected() {
        let evidence = makeEvidence(build: "22D_OTHER")
        let result = CompatibilityAssessmentService(evidenceCatalogue: [evidence])
            .assessment(for: target)

        guard case .unsupported = result else {
            XCTFail("A different OS build must be rejected.")
            return
        }
    }

    func testMatchingButUnreviewedEvidenceRequiresValidation() {
        let evidence = makeEvidence(validated: false)
        let result = CompatibilityAssessmentService(evidenceCatalogue: [evidence])
            .assessment(for: target)

        guard case .requiresValidation = result else {
            XCTFail("Unreviewed evidence must never report compatibility.")
            return
        }
    }

    func testExactIndependentlyValidatedEvidenceCanBeRepresented() {
        let evidence = makeEvidence(validated: true)
        let result = CompatibilityAssessmentService(evidenceCatalogue: [evidence])
            .assessment(for: target)

        guard case .available = result else {
            XCTFail("An exact independently validated record should be representable.")
            return
        }
    }

    func testValidatedRecordWinsOverPendingDuplicate() {
        let pending = makeEvidence(validated: false)
        let validated = CompatibilityEvidence(
            id: "reviewed-record",
            machineIdentifier: "iPhone14,7",
            operatingSystemVersion: "27.2.1",
            osBuildVersion: "22D_TEST",
            sourceURL: URL(string: "https://example.invalid/reviewed")!,
            independentlyValidated: true,
            validationSummary: "Reviewed exact-target evidence."
        )

        let result = CompatibilityAssessmentService(
            evidenceCatalogue: [pending, validated]
        ).assessment(for: target)

        guard case let .available(reason) = result else {
            XCTFail("A validated exact match must take precedence over a pending duplicate.")
            return
        }
        XCTAssertEqual(reason, "Reviewed exact-target evidence.")
    }

    private func makeEvidence(
        machine: String = "iPhone14,7",
        version: String = "27.2.1",
        build: String = "22D_TEST",
        validated: Bool = false
    ) -> CompatibilityEvidence {
        CompatibilityEvidence(
            id: "test-record",
            machineIdentifier: machine,
            operatingSystemVersion: version,
            osBuildVersion: build,
            sourceURL: URL(string: "https://example.invalid/evidence")!,
            independentlyValidated: validated,
            validationSummary: validated
                ? "Exact target was independently validated in this test fixture."
                : "Independent validation is pending."
        )
    }
}
