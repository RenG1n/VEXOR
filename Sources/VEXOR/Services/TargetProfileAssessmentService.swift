import Foundation

enum TargetProfileStatus: Equatable {
    case matched
    case requiresEvidence
}

struct TargetProfileAssessment: Equatable {
    let status: TargetProfileStatus
    let detail: String

    var isMatched: Bool { status == .matched }
}

/// One source of truth for identifying the exact physical device profile.
/// A match confirms metadata only; it does not establish exploit compatibility.
struct TargetProfileAssessmentService {
    func assess(_ snapshot: DeviceSnapshot) -> TargetProfileAssessment {
        if snapshot.isSimulator {
            return TargetProfileAssessment(
                status: .requiresEvidence,
                detail: "A simulator cannot verify the physical target. Connect the target iPhone to capture its hardware and OS build."
            )
        }

        guard snapshot.machineIdentifier == VEXORTargetProfile.machineIdentifier else {
            return TargetProfileAssessment(
                status: .requiresEvidence,
                detail: "VEXOR targets \(VEXORTargetProfile.displayName); detected \(snapshot.machineIdentifier)."
            )
        }

        guard snapshot.systemVersion == VEXORTargetProfile.operatingSystemVersion else {
            return TargetProfileAssessment(
                status: .requiresEvidence,
                detail: "VEXOR targets iOS \(VEXORTargetProfile.operatingSystemVersion); detected iOS \(snapshot.systemVersion)."
            )
        }

        guard let build = snapshot.osBuildVersion?
            .trimmingCharacters(in: .whitespacesAndNewlines),
              !build.isEmpty else {
            return TargetProfileAssessment(
                status: .requiresEvidence,
                detail: "The hardware and iOS version match, but the Darwin OS build string is unavailable."
            )
        }

        return TargetProfileAssessment(
            status: .matched,
            detail: "Physical device matches \(VEXORTargetProfile.displayName); detected OS build \(build)."
        )
    }
}
