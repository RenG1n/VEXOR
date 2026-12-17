import XCTest
@testable import VEXOR

final class DiagnosticsServiceTests: XCTestCase {
    private struct PendingExploitProvider: ExploitProvider {
        let identifier = "test.pending"
        let displayName = "Test provider"

        func assessment(for target: ExploitTarget) -> ExploitAssessment {
            .requiresValidation(reason: "Evidence needs independent review.")
        }
    }

    func testPendingExploitIsShownAsInformational() {
        let snapshot = DeviceSnapshot(
            deviceName: "Test device",
            machineIdentifier: "iPhone14,7",
            systemVersion: "27.2.1",
            systemName: "iOS",
            osBuildVersion: "TEST-BUILD",
            isSimulator: false
        )
        let service = DiagnosticsService(exploitProvider: PendingExploitProvider())

        let item = service.runChecks(snapshot: snapshot).first { $0.id == "exploit" }
        guard let item else {
            XCTFail("Expected an exploit diagnostic item.")
            return
        }

        if case .informational = item.state {
            XCTAssertTrue(item.detail.contains("independent review"))
        } else {
            XCTFail("A pending assessment must not be presented as failed or verified.")
        }
    }

    func testDiagnosticsIncludeExactTargetProfileAssessment() {
        let snapshot = DeviceSnapshot(
            deviceName: "Test device",
            machineIdentifier: VEXORTargetProfile.machineIdentifier,
            systemVersion: VEXORTargetProfile.operatingSystemVersion,
            systemName: "iOS",
            osBuildVersion: "TEST-BUILD",
            isSimulator: false
        )

        let item = DiagnosticsService().runChecks(snapshot: snapshot)
            .first { $0.id == "target-profile" }

        XCTAssertEqual(item?.title, "Exact target profile")
        if case .some(.passed) = item?.state {
            XCTAssertTrue(item?.detail.contains("TEST-BUILD") ?? false)
        } else {
            XCTFail("An exact physical target with a build string should match the target profile.")
        }
    }

    func testDiagnosticsDoNotMarkSimulatorAsExactTarget() {
        let snapshot = DeviceSnapshot(
            deviceName: "Simulator",
            machineIdentifier: VEXORTargetProfile.machineIdentifier,
            systemVersion: VEXORTargetProfile.operatingSystemVersion,
            systemName: "iOS",
            osBuildVersion: "SIMULATOR-BUILD",
            isSimulator: true
        )

        let item = DiagnosticsService().runChecks(snapshot: snapshot)
            .first { $0.id == "target-profile" }

        if case .some(.informational) = item?.state {
            XCTAssertTrue(item?.detail.localizedCaseInsensitiveContains("simulator") ?? false)
        } else {
            XCTFail("A simulator must not pass the physical target profile gate.")
        }
    }
}
