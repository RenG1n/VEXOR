# VEXOR

**Experimental iOS research shell — v1.5.0-dev**

VEXOR is a native SwiftUI research and diagnostics app for investigating a
possible rootless, semi-untethered jailbreak experience. The current build is
**not a jailbreak**.

## Current target

- Device: iPhone 14 (iPhone14,7; A15)
- OS target: iOS 27.2.1
- Intended architecture: rootless
- Intended activation model: semi-untethered

Compatibility is not established until a reproducible exploit chain is
independently validated on the exact hardware and OS build. A December 2026
Terminus announcement describes kernel read/write research for this iOS range,
but the demonstrated SPTM-bypass combination is limited to A12/A13; the A15
target still has no confirmed full-jailbreak chain. See the target compatibility
research for evidence and source links.

## Implemented

- Native SwiftUI application shell and diagnostic screens
- Hardware identifier and iOS version detection
- A single exact-target assessment shared by diagnostics and roadmap, requiring a physical device, the configured hardware identifier and iOS version, and a non-empty runtime OS build
- Best-effort Darwin OS build-string detection
- Read-only exploit-provider interface backed by strict exact-build evidence matching
- Compatibility assessment tests for hardware, iOS version, OS build, and independent validation
- Local research-lead library with HTTPS source validation, exact-target metadata, and persistent storage
- Research leads remain unverified and are kept separate from the production compatibility catalogue
- Versioned JSON backup export and import with schema checks, size limits, and merge-without-overwrite behavior
- Categorized research leads with detail sheets and backward-compatible local data decoding
- Search across device targets, notes, and source URLs; filter by research category
- Edit saved research leads while preserving their UUID and creation timestamp; refresh the update timestamp on save
- Persistent local change history for create, edit, delete, backup import, and review-checklist updates (latest 200 events)
- Per-lead six-point review checklist covering exact target, reproducibility, independent review, recovery, platform mitigations, and code provenance/license
- Review checklist progress is explicitly self-reported metadata and never marks a lead verified or enables jailbreak capability
- Detect damaged local data, preserve the original bytes, and pause destructive edits until backup recovery
- Audit saved records for duplicate identifiers, incomplete target metadata, invalid source URLs, empty categories, and duplicate exact targets
- Central capability registry for exploit, privileges, bootstrap, package
  manager, tweak injection, and persistence
- Refreshable device diagnostics with last-checked timestamp and loading state
- Privacy-conscious plain-text diagnostic report sharing
- Versioned JSON diagnostic report export with schema version, exact target metadata, check states, explicit limitations, and privacy declarations
- JSON export is assembled from an explicit field allowlist and excludes device name, serial number, and UDID; schema and privacy behavior are covered by unit tests
- Research roadmap showing implementation and evidence gates, using the same target-profile assessment as diagnostics
- Unit tests for provider, capability-state, report, and roadmap behavior
- CI compilation of the app and unit-test bundle for iOS Simulator
- Unsigned device-app packaging and IPA archive validation

## Not implemented

- Kernel exploit or kernel read/write
- PAC/PPL bypass
- Code-signing or AMFI bypass
- Bootstrap, package manager installation, or tweak injection
- Jailbreak activation or persistence

The app intentionally reports these capabilities as unavailable rather than
simulating success.

## Build and artifacts

GitHub Actions compiles the app and unit-test bundle for the generic iOS
Simulator destination, then builds the app for generic iOS device and packages
an **unsigned device IPA**. The Home screen can share a plain-text diagnostic report or save a versioned JSON report. The workflow requires an available iPhone
Simulator runtime and executes the XCTest suite. If no runtime is available,
CI fails rather than treating an unexecuted test bundle as a passing test run.

The unsigned IPA is a packaging artifact, not a ready-to-install signed app.
It must be signed with a valid Apple development certificate and provisioning
profile (or through a supported sideloading workflow) before installation on a
physical iPhone.

See [Docs/BUILDING_ON_WINDOWS.md](Docs/BUILDING_ON_WINDOWS.md) for the Windows
workflow, [Docs/CAPABILITY_MODEL.md](Docs/CAPABILITY_MODEL.md) for capability
reporting, and [Docs/TARGET_COMPATIBILITY.md](Docs/TARGET_COMPATIBILITY.md) for
the current iPhone 14 / iOS 27.2.1 research assessment.

## Research and safety

Read [Docs/RESEARCH_GATES.md](Docs/RESEARCH_GATES.md) before proposing a
compatibility provider. Only test on devices you own or are explicitly
authorized to assess. Keep a recoverable backup; low-level exploit research
can cause boot loops or data loss.

## License

No license has been granted yet. All rights reserved unless a license is
added by the repository owner.
