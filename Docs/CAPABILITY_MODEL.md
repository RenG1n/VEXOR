# Capability model

VEXOR uses a central, read-only capability registry so the interface cannot
mistake planned components for working jailbreak functionality.

## States

- **Available** — implemented and verified for the exact target.
- **Unavailable** — no implementation is configured or the capability is absent.
- **Requires validation** — evidence exists but has not passed exact-device and exact-build gates.
- **Unsupported** — the provider has explicitly rejected the target.

The default registry reports exploit support, privileged access, bootstrap,
package manager, tweak injection, and persistence as unavailable.

## Device identity

The app records the hardware machine identifier, iOS version, and (when
available) the Darwin OS build string. It does not collect serial numbers,
UDIDs, or the device name in its diagnostic export.

## Diagnostic report

The user can refresh the device snapshot and export a plain-text report from
the Home screen. The report includes the target model, iOS version, OS build,
execution environment, and the current diagnostic findings. It deliberately
omits the device name, serial number, and UDID. Sharing is initiated by the
user through the native iOS share sheet.

## Security boundary

The registry and report only read and present diagnostic state. They do not
invoke exploits, change system state, install packages, inject code, or
establish persistence. A capability must not be marked available until the
evidence requirements in [RESEARCH_GATES.md](RESEARCH_GATES.md) are met.
