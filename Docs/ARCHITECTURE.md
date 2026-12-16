# Architecture

## Current release

VEXOR is a SwiftUI research shell. It separates presentation, device metadata, diagnostic models, and read-only services.

- `App/`: application lifecycle and root scene
- `Views/`: screens and navigation
- `Components/`: reusable visual components
- `Models/`: immutable data models
- `Services/`: diagnostics and compatibility-provider boundary
- `Tests/VEXORTests/`: unit tests for provider contracts

## Provider boundary

`ExploitProvider` accepts a device identifier and OS version and returns an explicit assessment. The default `NoExploitProvider` always reports unavailable. This is an interface boundary only: it does not contain exploit code or perform privileged operations.

Future implementations must not report support based on a marketing OS version alone. Exact build compatibility and reproducible evidence are required. See [RESEARCH_GATES.md](RESEARCH_GATES.md).

## Security boundaries

The application currently requests no special entitlements and performs no privileged operations. Device identification uses public UIKit/Foundation APIs. The diagnostic service reports missing capabilities explicitly.

## Future integration gates

Any future low-level component must have a written threat model, supported-build matrix, reproducible test procedure, failure/recovery plan, code-provenance record, and independent review before integration. Do not represent an unverified primitive as a working exploit.
