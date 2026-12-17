import Foundation

/// A compatibility record tied to one exact hardware and OS build.
/// Records are inert metadata; they never execute code or change device state.
struct CompatibilityEvidence: Equatable, Identifiable {
    let id: String
    let machineIdentifier: String
    let operatingSystemVersion: String
    let osBuildVersion: String
    let sourceURL: URL
    let independentlyValidated: Bool
    let validationSummary: String

    init(
        id: String,
        machineIdentifier: String,
        operatingSystemVersion: String,
        osBuildVersion: String,
        sourceURL: URL,
        independentlyValidated: Bool,
        validationSummary: String
    ) {
        self.id = id
        self.machineIdentifier = machineIdentifier
        self.operatingSystemVersion = operatingSystemVersion
        self.osBuildVersion = osBuildVersion
        self.sourceURL = sourceURL
        self.independentlyValidated = independentlyValidated
        self.validationSummary = validationSummary
    }

    func matches(_ target: ExploitTarget) -> Bool {
        guard let targetBuild = target.osBuildVersion else { return false }
        return machineIdentifier == target.machineIdentifier
            && operatingSystemVersion == target.operatingSystemVersion
            && osBuildVersion == targetBuild
    }
}
