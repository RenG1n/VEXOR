# VEXOR research gates

This document defines the evidence required before a future compatibility module can be treated as usable.

## Compatibility evidence

A provider must identify the exact hardware identifier and exact OS build it was tested against. A marketing version alone is insufficient. Evidence must include a reproducible test record and independent review.

## Required review record

- Device identifier and OS build number
- Test environment and device ownership/authorization
- Reproduction steps and expected result
- Observed result, logs, and failure cases
- Recovery procedure and data-loss assessment
- Code provenance and license review
- Reviewer and review date

## Capability states

- **Unavailable** — no provider is configured or a required capability is absent.
- **Requires validation** — a research candidate exists but has not passed the evidence gate.
- **Unsupported** — the provider has evidence that the exact target is not supported.

No state should be inferred from a device model or OS version alone. The app must not report jailbreak activation, privileged access, or package installation unless those capabilities are independently demonstrated on the device.
