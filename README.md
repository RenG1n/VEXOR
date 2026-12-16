# VEXOR

**Experimental iOS research shell — v0.2.0-dev**

VEXOR is a native SwiftUI research and diagnostics app for investigating a
possible rootless, semi-untethered jailbreak experience. The current build is
**not a jailbreak**.

## Current target

- Device: iPhone 14 (iPhone14,7; A15)
- OS target: iOS 27.2.1
- Intended architecture: rootless
- Intended activation model: semi-untethered

Compatibility is not established until a reproducible exploit chain is
independently validated on the exact hardware and OS build.

## Implemented

- Native SwiftUI application shell and diagnostic screens
- Hardware identifier and iOS version detection
- Best-effort Darwin OS build-string detection
- Read-only exploit-provider interface
- Central capability registry for exploit, privileges, bootstrap, package
  manager, tweak injection, and persistence
- Unit tests for provider and capability-state behavior
- GitHub Actions workflow for simulator tests and unsigned device packaging

## Not implemented

- Kernel exploit or kernel read/write
- PAC/PPL bypass
- Code-signing or AMFI bypass
- Bootstrap, package manager installation, or tweak injection
- Jailbreak activation or persistence

The app intentionally reports these capabilities as unavailable rather than
simulating success.

## Build and artifacts

The GitHub Actions workflow tests the app in the iOS Simulator and builds an
**unsigned device IPA**. The unsigned IPA is a packaging artifact, not a
ready-to-install signed app. It must be signed with a valid Apple development
certificate and provisioning profile (or through a supported sideloading
workflow) before installation on a physical iPhone.

See [Docs/BUILDING_ON_WINDOWS.md](Docs/BUILDING_ON_WINDOWS.md) for the Windows
workflow and [Docs/CAPABILITY_MODEL.md](Docs/CAPABILITY_MODEL.md) for the
capability reporting design.

## Research and safety

Read [Docs/RESEARCH_GATES.md](Docs/RESEARCH_GATES.md) before proposing a
compatibility provider. Only test on devices you own or are explicitly
authorized to assess. Keep a recoverable backup; low-level exploit research
can cause boot loops or data loss.

## License

No license has been granted yet. All rights reserved unless a license is
added by the repository owner.
