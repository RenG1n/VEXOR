import XCTest
@testable import VEXOR

final class ResearchRoadmapTests: XCTestCase {
    func testDefaultRoadmapDoesNotClaimJailbreakReadiness() {
        let snapshot = DeviceSnapshot(
            deviceName: "Test device",
            machineIdentifier: VEXORTargetProfile.machineIdentifier,
            systemVersion: VEXORTargetProfile.operatingSystemVersion,
            systemName: "iOS",
            osBuildVersion: "TEST-BUILD",
            isSimulator: false
        )

        let milestones = ResearchRoadmapService().milestones(for: snapshot)

        XCTAssertEqual(milestones.count, 7)
        XCTAssertEqual(milestones.first?.id, "target-profile")
        XCTAssertEqual(milestones.first?.status, .verified)
        XCTAssertEqual(milestones.first(where: { $0.id == "compatible-exploit" })?.status, .blocked)
        XCTAssertTrue(milestones.filter { $0.id != "target-profile" }
            .allSatisfy { $0.status != .verified })
    }

    func testMissingOSBuildRequiresAdditionalEvidence() {
        let snapshot = DeviceSnapshot(
            deviceName: "Test device",
            machineIdentifier: VEXORTargetProfile.machineIdentifier,
            systemVersion: VEXORTargetProfile.operatingSystemVersion,
            systemName: "iOS",
            osBuildVersion: nil,
            isSimulator: false
        )

        let milestone = ResearchRoadmapService()
            .milestones(for: snapshot)
            .first { $0.id == "target-profile" }

        XCTAssertEqual(milestone?.status, .requiresEvidence)
        XCTAssertTrue(milestone?.detail.contains("build string") ?? false)
    }

    func testDifferentDeviceCannotPassTheExactTargetGate() {
        let snapshot = DeviceSnapshot(
            deviceName: "Other iPhone",
            machineIdentifier: "iPhone15,2",
            systemVersion: VEXORTargetProfile.operatingSystemVersion,
            systemName: "iOS",
            osBuildVersion: "OTHER-BUILD",
            isSimulator: false
        )

        let milestone = ResearchRoadmapService()
            .milestones(for: snapshot)
            .first { $0.id == "target-profile" }

        XCTAssertEqual(milestone?.status, .requiresEvidence)
        XCTAssertTrue(milestone?.detail.contains("iPhone14,7") ?? false)
    }

    func testSimulatorCannotPassThePhysicalTargetGate() {
        let snapshot = DeviceSnapshot(
            deviceName: "Simulator",
            machineIdentifier: VEXORTargetProfile.machineIdentifier,
            systemVersion: VEXORTargetProfile.operatingSystemVersion,
            systemName: "iOS",
            osBuildVersion: "SIMULATOR-BUILD",
            isSimulator: true
        )

        let milestone = ResearchRoadmapService()
            .milestones(for: snapshot)
            .first { $0.id == "target-profile" }

        XCTAssertEqual(milestone?.status, .requiresEvidence)
        XCTAssertTrue(milestone?.detail.contains("simulator") ?? false)
    }

    func testVerifiedExploitProviderMarksOnlyExploitMilestoneVerified() {
        let snapshot = DeviceSnapshot(
            deviceName: "Test device",
            machineIdentifier: VEXORTargetProfile.machineIdentifier,
            systemVersion: VEXORTargetProfile.operatingSystemVersion,
            systemName: "iOS",
            osBuildVersion: "TEST-BUILD",
            isSimulator: false
        )
        let service = ResearchRoadmapService(exploitProvider: VerifiedTestExploitProvider())

        let milestones = service.milestones(for: snapshot)

        XCTAssertEqual(milestones.first(where: { $0.id == "compatible-exploit" })?.status, .verified)
        XCTAssertTrue(milestones.filter { $0.id != "target-profile" && $0.id != "compatible-exploit" }
            .allSatisfy { $0.status == .notImplemented })
    }
}

private struct VerifiedTestExploitProvider: ExploitProvider {
    let identifier = "test.verified-provider"
    let displayName = "Verified test provider"

    func assessment(for target: ExploitTarget) -> ExploitAssessment {
        .available(reason: "Test-only verified assessment for \(target.exactTargetDescription).")
    }
}
