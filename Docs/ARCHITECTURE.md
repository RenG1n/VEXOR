# Architecture

## Current release

VEXOR is a SwiftUI research shell. It separates presentation, device metadata,
diagnostic models, and read-only services.

- App/: application lifecycle and root scene
- Views/: screens, navigation, and research roadmap
- Components/: reusable visual components
- Models/: immutable device, capability, milestone, and report data
- Services/: diagnostics, roadmap generation, and compatibility-provider boundary
- Tests/VEXORTests/: unit tests for provider contracts, capability state,
  diagnostic report formatting, privacy guarantees, and roadmap status

## Provider boundary

ExploitProvider accepts a target containing the hardware machine identifier,
iOS marketing version, and best-effort Darwin OS build string. It returns an
explicit assessment. The default NoExploitProvider always reports unavailable.
This is an interface boundary only: it does not contain exploit code or perform
privileged operations.

Future implementations must not report support based on a marketing OS version
alone. Exact build compatibility and reproducible evidence are required. See
RESEARCH_GATES.md.

## Diagnostic reporting

DiagnosticsService accepts a DeviceSnapshot so the dashboard and the Checks
screen can use one consistent capture during refresh. DiagnosticReport formats
that snapshot and the check results as plain text. The export path excludes the
user-assigned device name, serial number, and UDID, and uses the native share
sheet only after an explicit user action.

## Research roadmap

ResearchRoadmapService derives the displayed milestones from the exact device
snapshot and the active read-only exploit provider. It does not run exploits or
alter system state. The default roadmap verifies only that the app captured an
exact target profile; it keeps exploit availability blocked and all subsequent
jailbreak components marked not implemented.

## Build configuration

XcodeGen defines the app and unit-test targets plus an explicit VEXOR scheme.
The CI workflow compiles the app and test bundle for a generic Simulator target.
Where a simulator runtime is installed on the hosted runner, CI can execute the
test suite against an available iPhone simulator. The device build is separate
and is packaged as an unsigned IPA archive.

## Security boundaries

The application requests no special entitlements and performs no privileged
operations. Device identification uses public UIKit/Foundation APIs and a
read-only Darwin sysctl query for the OS build string. The diagnostic service
reports missing capabilities explicitly.

## Future integration gates

Any future low-level component must have a written threat model, supported-build
matrix, reproducible test procedure, failure/recovery plan, code-provenance
record, and independent review before integration. Do not represent an
unverified primitive as a working exploit.
