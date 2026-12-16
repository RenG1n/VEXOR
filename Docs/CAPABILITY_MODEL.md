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
available) the Darwin OS build string. It does not collect serial numbers or UDIDs.

## Security boundary

The registry only reports status. It does not invoke exploits, change system
state, install packages, inject code, or establish persistence. A capability
must not be marked available until the evidence requirements in
[RESEARCH_GATES.md](RESEARCH_GATES.md) are met.
