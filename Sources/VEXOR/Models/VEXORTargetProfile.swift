import Foundation

/// The concrete device and OS version this VEXOR research branch evaluates.
/// The OS build remains runtime data and must never be guessed or hard-coded.
enum VEXORTargetProfile {
    static let machineIdentifier = "iPhone14,7"
    static let operatingSystemVersion = "27.2.1"

    static var displayName: String {
        "\(machineIdentifier) / iOS \(operatingSystemVersion)"
    }
}
