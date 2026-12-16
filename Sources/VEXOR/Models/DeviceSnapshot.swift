import Foundation
import UIKit
import Darwin

struct DeviceSnapshot {
    let deviceName: String
    let machineIdentifier: String
    let systemVersion: String
    let systemName: String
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
            isSimulator: simulator
        )
    }
}
