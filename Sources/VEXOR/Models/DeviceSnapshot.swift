import Foundation
import UIKit
import Darwin

struct DeviceSnapshot {
    let deviceName: String
    let machineIdentifier: String
    let systemVersion: String
    let systemName: String
    let osBuildVersion: String?
    let isSimulator: Bool

    static func capture() -> DeviceSnapshot {
        let device = UIDevice.current
        var system = utsname()
        uname(&system)
        let machine = withUnsafePointer(to: &system.machine) {
            $0.withMemoryRebound(to: CChar.self, capacity: MemoryLayout.size(ofValue: system.machine)) {
                String(cString: $0)
            }
        }
        #if targetEnvironment(simulator)
        let simulator = true
        #else
        let simulator = false
        #endif
        return DeviceSnapshot(
            deviceName: device.name,
            machineIdentifier: machine,
            systemVersion: device.systemVersion,
            systemName: device.systemName,
            osBuildVersion: readOSBuildVersion(),
            isSimulator: simulator
        )
    }

    /// Reads the Darwin OS build string without collecting persistent device identifiers.
    private static func readOSBuildVersion() -> String? {
        var requiredSize = 0
        guard sysctlbyname("kern.osversion", nil, &requiredSize, nil, 0) == 0,
              requiredSize > 1 else { return nil }

        var buffer = [CChar](repeating: 0, count: requiredSize)
        let result = buffer.withUnsafeMutableBufferPointer { pointer in
            sysctlbyname("kern.osversion", pointer.baseAddress, &requiredSize, nil, 0)
        }
        guard result == 0 else { return nil }
        let value = String(cString: buffer)
        return value.isEmpty ? nil : value
    }
}
