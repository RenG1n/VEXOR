import XCTest
@testable import VEXOR

final class DiagnosticReportTests: XCTestCase {
    func testReportContainsExactTargetAndDiagnosticState() {
        let snapshot = DeviceSnapshot(
            deviceName: "Private device name",
            machineIdentifier: "iPhone14,7",
            systemVersion: "27.2.1",
            systemName: "iOS",
            osBuildVersion: "TEST-BUILD",
            isSimulator: false
        )
        let item = DiagnosticItem(
            id: "exploit",
            title: "Exploit compatibility",
            detail: "No verified provider is configured.",
            state: .unavailable
        )

        let report = DiagnosticReport(
            snapshot: snapshot,
            items: [item],
            generatedAt: Date(timeIntervalSince1970: 0)
        )
        let text = report.plainText

        XCTAssertTrue(text.contains("iPhone14,7"))
        XCTAssertTrue(text.contains("27.2.1"))
        XCTAssertTrue(text.contains("TEST-BUILD"))
        XCTAssertTrue(text.contains("[UNAVAILABLE] Exploit compatibility"))
        XCTAssertTrue(text.contains("No verified provider is configured."))
    }

    func testReportOmitsDeviceNameAndStatesPrivacyBoundary() {
        let snapshot = DeviceSnapshot(
            deviceName: "Private device name",
            machineIdentifier: "iPhone14,7",
            systemVersion: "27.2.1",
            systemName: "iOS",
            osBuildVersion: nil,
            isSimulator: false
        )
        let text = DiagnosticReport(snapshot: snapshot, items: []).plainText.lowercased()

        XCTAssertFalse(text.contains("private device name"))
        XCTAssertTrue(text.contains("os build: unavailable"))
        XCTAssertTrue(text.contains("no serial number, udid, or device name is included"))
    }
}
