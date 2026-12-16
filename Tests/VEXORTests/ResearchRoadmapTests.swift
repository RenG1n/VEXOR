import XCTest
@testable import VEXOR

final class ResearchRoadmapTests: XCTestCase {
    func testDefaultRoadmapDoesNotClaimJailbreakReadiness() {
        let snapshot = DeviceSnapshot(
            deviceName: "Test device",
            machineIdentifier: "iPhone14,7",
            systemVersion: "27.2.1",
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
            machineIdentifier: "iPhone14,7",
            systemVersion: "27.2.1",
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
}
