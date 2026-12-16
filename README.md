# VEXOR

**Experimental iOS research shell — v0.1.0**

VEXOR is a research project for exploring a rootless, semi-untethered jailbreak experience on supported iOS devices. This initial repository release is a native SwiftUI diagnostic shell, not a jailbreak.

## Current target

- Device: iPhone 14 (iPhone14,7; A15)
- OS target: iOS 27.2.1
- Intended architecture: rootless
- Intended activation model: semi-untethered

Compatibility is **not established** until a reproducible exploit chain is independently validated on the exact device and OS build.

## Current implementation

- Native SwiftUI dashboard and diagnostic screens
- Runtime device and OS identification
- Modular, read-only `ExploitProvider` compatibility interface
- Default provider that explicitly reports unavailable
- Unit tests for provider assessment behavior
- GitHub Actions workflow for iOS Simulator tests and build artifact

## Not implemented

- Kernel exploit or kernel read/write
- PAC/PPL bypass
- Code-signing or AMFI bypass
- Bootstrap, package manager installation, tweak injection
- Persistence or jailbreak activation

The UI deliberately does not pretend these capabilities are available.

## Build

The project uses XcodeGen. On macOS with Xcode installed:

```sh
brew install xcodegen
xcodegen generate
xcodebuild -project VEXOR.xcodeproj -scheme VEXOR -destination 'platform=iOS Simulator,name=iPhone 16' CODE_SIGNING_ALLOWED=NO test
```

See [Docs/BUILDING_ON_WINDOWS.md](Docs/BUILDING_ON_WINDOWS.md) for the Windows + GitHub Actions workflow.

## Research and safety

Read [Docs/RESEARCH_GATES.md](Docs/RESEARCH_GATES.md) before proposing a compatibility provider. Only test on devices you own or are explicitly authorized to assess. Keep a recoverable backup and understand that low-level exploit research can cause boot loops or data loss. Never install binaries from untrusted sources.

## License

No license has been granted yet. All rights reserved unless a license is added by the repository owner.
