import Foundation

/// Produces a factual implementation roadmap from the current device snapshot
/// and the configured read-only exploit assessment provider.
struct ResearchRoadmapService {
    private let exploitProvider: ExploitProvider

    init(exploitProvider: ExploitProvider = NoExploitProvider()) {
        self.exploitProvider = exploitProvider
    }

    func milestones(for snapshot: DeviceSnapshot) -> [ResearchMilestone] {
        let target = ExploitTarget(
            machineIdentifier: snapshot.machineIdentifier,
            operatingSystemVersion: snapshot.systemVersion,
            osBuildVersion: snapshot.osBuildVersion
        )
        let assessment = exploitProvider.assessment(for: target)

        let targetProfileIsExact =
            !snapshot.isSimulator &&
            snapshot.machineIdentifier == VEXORTargetProfile.machineIdentifier &&
            snapshot.systemVersion == VEXORTargetProfile.operatingSystemVersion &&
            !(snapshot.osBuildVersion?.isEmpty ?? true)

        let targetProfileDetail: String
        if snapshot.isSimulator {
            targetProfileDetail = "A simulator cannot verify the physical target. Connect the target iPhone to capture its hardware and OS build."
        } else if snapshot.machineIdentifier != VEXORTargetProfile.machineIdentifier {
            targetProfileDetail = "VEXOR targets \(VEXORTargetProfile.displayName); detected \(snapshot.machineIdentifier)."
        } else if snapshot.systemVersion != VEXORTargetProfile.operatingSystemVersion {
            targetProfileDetail = "VEXOR targets iOS \(VEXORTargetProfile.operatingSystemVersion); detected iOS \(snapshot.systemVersion)."
        } else if snapshot.osBuildVersion?.isEmpty ?? true {
            targetProfileDetail = "The hardware and iOS version match, but the Darwin OS build string is unavailable."
        } else {
            targetProfileDetail = "Physical device matches \(VEXORTargetProfile.displayName); detected OS build \(snapshot.osBuildVersion!)."
        }

        let targetMilestone = ResearchMilestone(
            id: "target-profile",
            title: "Exact target profile",
            detail: targetProfileDetail,
            status: targetProfileIsExact ? .verified : .requiresEvidence
        )

        let exploitMilestone: ResearchMilestone
        switch assessment {
        case let .available(reason):
            exploitMilestone = ResearchMilestone(
                id: "compatible-exploit",
                title: "Compatible public exploit",
                detail: reason,
                status: .verified
            )
        case let .unavailable(reason):
            exploitMilestone = ResearchMilestone(
                id: "compatible-exploit",
                title: "Compatible public exploit",
                detail: reason,
                status: .blocked
            )
        case let .requiresValidation(reason):
            exploitMilestone = ResearchMilestone(
                id: "compatible-exploit",
                title: "Compatible public exploit",
                detail: reason,
                status: .requiresEvidence
            )
        case let .unsupported(reason):
            exploitMilestone = ResearchMilestone(
                id: "compatible-exploit",
                title: "Compatible public exploit",
                detail: reason,
                status: .blocked
            )
        }

        return [
            targetMilestone,
            exploitMilestone,
            ResearchMilestone(
                id: "kernel-access",
                title: "Verified privileged primitive",
                detail: "No kernel-level primitive is integrated or verified in VEXOR.",
                status: .notImplemented
            ),
            ResearchMilestone(
                id: "platform-mitigations",
                title: "Platform mitigation compatibility",
                detail: "Required mitigation compatibility has not been demonstrated for this exact device and build.",
                status: .notImplemented
            ),
            ResearchMilestone(
                id: "rootless-bootstrap",
                title: "Rootless bootstrap",
                detail: "No bootstrap files or installation process are included.",
                status: .notImplemented
            ),
            ResearchMilestone(
                id: "package-manager",
                title: "Package manager integration",
                detail: "Sileo and Zebra are not bundled or installed by this diagnostic build.",
                status: .notImplemented
            ),
            ResearchMilestone(
                id: "semi-untethered",
                title: "Semi-untethered activation",
                detail: "Activation and relaunch behavior cannot be implemented before the preceding stages are verified.",
                status: .notImplemented
            )
        ]
    }
}
