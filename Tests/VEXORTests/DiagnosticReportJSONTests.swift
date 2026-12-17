import XCTest
@testable import VEXOR

final class DiagnosticReportJSONTests: XCTestCase {
    func testJSONReportContainsVersionedExactTargetAndCheckStates() throws {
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

        let data = try report.jsonData()
        let root = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        let target = try XCTUnwrap(root["target"] as? [String: Any])
        let checks = try XCTUnwrap(root["checks"] as? [[String: Any]])
        let check = try XCTUnwrap(checks.first)

        XCTAssertEqual(root["schemaVersion"] as? Int, 1)
        XCTAssertEqual(root["reportType"] as? String, "vexor-diagnostic-report")
        XCTAssertEqual(target["hardwareIdentifier"] as? String, "iPhone14,7")
        XCTAssertEqual(target["systemName"] as? String, "iOS")
        XCTAssertEqual(target["systemVersion"] as? String, "27.2.1")
        XCTAssertEqual(target["osBuildVersion"] as? String, "TEST-BUILD")
        XCTAssertEqual(target["environment"] as? String, "physical-device")
        XCTAssertEqual(check["id"] as? String, "exploit")
        XCTAssertEqual(check["state"] as? String, "unavailable")
    }

    func testJSONReportExcludesPrivateDeviceIdentifiers() throws {
        let snapshot = DeviceSnapshot(
            deviceName: "Private device name",
            machineIdentifier: "iPhone14,7",
            systemVersion: "27.2.1",
            systemName: "iOS",
            osBuildVersion: nil,
            isSimulator: false
        )
        let data = try DiagnosticReport(snapshot: snapshot, items: []).jsonData()
        let root = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        let target = try XCTUnwrap(root["target"] as? [String: Any])

        XCTAssertNil(target["deviceName"])
        XCTAssertNil(target["serialNumber"])
        XCTAssertNil(target["udid"])
        XCTAssertNil(target["osBuildVersion"])
        XCTAssertFalse(String(data: data, encoding: .utf8)!.contains("Private device name"))
    }

    func testJSONReportDocumentsItsReadOnlyAndPrivacyBoundaries() throws {
        let snapshot = DeviceSnapshot(
            deviceName: "Private device name",
            machineIdentifier: "iPhone14,7",
            systemVersion: "27.2.1",
            systemName: "iOS",
            osBuildVersion: "TEST-BUILD",
            isSimulator: true
        )
        let data = try DiagnosticReport(snapshot: snapshot, items: []).jsonData()
        let root = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        let limitations = try XCTUnwrap(root["limitations"] as? [String])
        let privacy = try XCTUnwrap(root["privacy"] as? [String])

        XCTAssertTrue(limitations.contains { $0.contains("Read-only") })
        XCTAssertTrue(limitations.contains { $0.contains("does not prove jailbreak compatibility") })
        XCTAssertTrue(privacy.contains("Device name is excluded."))
        XCTAssertTrue(privacy.contains("Serial number is excluded."))
        XCTAssertTrue(privacy.contains("UDID is excluded."))
    }
}
