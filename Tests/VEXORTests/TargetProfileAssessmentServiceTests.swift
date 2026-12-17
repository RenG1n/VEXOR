import XCTest
@testable import VEXOR

final class TargetProfileAssessmentServiceTests: XCTestCase {
    private let service = TargetProfileAssessmentService()

    func testExactPhysicalTargetWithBuildIsMatched() {
        let result = service.assess(snapshot(
            machine: VEXORTargetProfile.machineIdentifier,
            version: VEXORTargetProfile.operatingSystemVersion,
            build: "24B156",
            simulator: false
        ))

        XCTAssertEqual(result.status, .matched)
        XCTAssertTrue(result.detail.contains("24B156"))
    }

    func testSimulatorCannotMatchPhysicalTarget() {
        let result = service.assess(snapshot(
            machine: VEXORTargetProfile.machineIdentifier,
            version: VEXORTargetProfile.operatingSystemVersion,
            build: "SIMULATOR-BUILD",
            simulator: true
        ))

        XCTAssertEqual(result.status, .requiresEvidence)
        XCTAssertTrue(result.detail.localizedCaseInsensitiveContains("simulator"))
    }

    func testDifferentHardwareRequiresEvidence() {
        let result = service.assess(snapshot(
            machine: "iPhone15,2",
            version: VEXORTargetProfile.operatingSystemVersion,
            build: "24B156",
            simulator: false
        ))

        XCTAssertEqual(result.status, .requiresEvidence)
        XCTAssertTrue(result.detail.contains(VEXORTargetProfile.machineIdentifier))
    }

    func testDifferentIOSVersionRequiresEvidence() {
        let result = service.assess(snapshot(
            machine: VEXORTargetProfile.machineIdentifier,
            version: "27.2",
            build: "24B156",
            simulator: false
        ))

        XCTAssertEqual(result.status, .requiresEvidence)
        XCTAssertTrue(result.detail.contains(VEXORTargetProfile.operatingSystemVersion))
    }

    func testMissingOrWhitespaceBuildRequiresEvidence() {
        let builds: [String?] = [nil, "", "   \n"]
        for build in builds {
            let result = service.assess(snapshot(
                machine: VEXORTargetProfile.machineIdentifier,
                version: VEXORTargetProfile.operatingSystemVersion,
                build: build,
                simulator: false
            ))

            XCTAssertEqual(result.status, .requiresEvidence)
            XCTAssertTrue(result.detail.contains("build string"))
        }
    }

    private func snapshot(
        machine: String,
        version: String,
        build: String?,
        simulator: Bool
    ) -> DeviceSnapshot {
        DeviceSnapshot(
            deviceName: "Test device",
            machineIdentifier: machine,
            systemVersion: version,
            systemName: "iOS",
            osBuildVersion: build,
            isSimulator: simulator
        )
    }
}
