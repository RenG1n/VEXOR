# Architecture

## Initial release

VEXOR v0.1.0 is a SwiftUI research shell. It separates presentation, device metadata, diagnostic models, and diagnostic services.

- `App/`: application lifecycle and root scene
- `Views/`: screens and navigation
- `Components/`: reusable visual components
- `Models/`: immutable data models
- `Services/`: read-only system diagnostics

## Security boundaries

The application currently requests no special entitlements and performs no privileged operations. Device identification uses public UIKit/Foundation APIs. The diagnostic service reports missing capabilities explicitly.

## Future research gates

Any future low-level component must have a written threat model, supported-build matrix, reproducible test procedure, failure/recovery plan, and independent review before integration. Do not represent an unverified primitive as a working exploit.
