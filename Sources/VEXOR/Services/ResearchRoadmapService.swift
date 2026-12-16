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
            !snapshot.machineIdentifier.isEmpty &&
            !snapshot.systemVersion.isEmpty &&
            !(snapshot.osBuildVersion?.isEmpty ?? true)

        let targetMilestone = ResearchMilestone(
            id: "target-profile",
            title: "Exact target profile",
            detail: targetProfileIsExact
                ? "Hardware identifier, iOS version, and Darwin build string were captured."
                : "A complete target fingerprint is required. The OS build string is currently unavailable.",
            status: targetProfileIsExact ? .verified : .requiresEvidence
        )

        let exploitMilestone: ResearchMilestone
        switch assessment {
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
