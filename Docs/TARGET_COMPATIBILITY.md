# Target compatibility

## Configured target

- Hardware identifier: iPhone14,7
- Device family: iPhone 14 / A15
- iOS marketing version: 27.2.1
- Published iPhone14,7 build for iOS 27.2.1: 24B156
- Installed Darwin OS build: read from the device at runtime; never assume the published build is installed
- Intended jailbreak design: rootless, semi-untethered

## Research snapshot — 2026-12-17

**Status: Terminus is a relevant kernel read/write research lead, but a complete public jailbreak for iPhone14,7 / A15 on iOS 27.2.1 is not confirmed.**

### Terminus kernel read/write announcement

On December 14, 2026, The Revealer Project announced Terminus as a kernel read/write exploit covering iOS 27.1–27.2.1 and described tests across devices from iPhone 11 through iPhone Duo. On December 15, the project corrected the stated range to iOS 27.0*–27.2.1 and said iOS 26.x might also be affected. Contributor @0xjohnny separately confirmed iOS 27.0.1 and stated that iOS 26.x testing had not yet begun.

This is treated as a **research announcement, not as a released VEXOR-compatible exploit package**. The materials reviewed on December 17 do not provide a public, reproducible package and test procedure that VEXOR can independently validate for this exact device and build.

### The missing SPTM step on A15

On December 16, The Revealer Project showed an internal Slopamine test build combining Terminus with the Momentarius hardware SPTM bypass. The project explicitly limited that demonstration to A12/A13 and described it as internal testing while coordinating with the Dopamine team.

On the same date, Terminus contributor @0xjohnny stated that A14 and newer devices did not yet have an SPTM bypass for a full jailbreak. The target iPhone14,7 uses A15, so a kernel read/write primitive alone would not satisfy VEXOR's full-jailbreak requirements.

A separate report described Slopamine running on iOS 27.2.1, but that does not establish support for this A15 target: the project’s own clarification limits the shown Terminus + Momentarius combination to A12/A13.

### VEXOR decision

- Keep the production compatibility catalogue empty.
- Do not mark the exploit capability as available based on the Terminus announcement.
- Do not integrate a kernel read/write lead as a complete jailbreak provider.
- Reassess only when source or a reproducible release is public, A15-specific SPTM coverage is documented, the exact installed OS build is tested, and the full chain passes independent validation and recovery review.
- Do not recommend updating or downgrading solely on the basis of an exploit teaser.

## Exact-target gate

The Research Roadmap marks target identification as verified only when all of the following are true:

1. The app is running on a physical device, not a simulator.
2. The hardware identifier equals iPhone14,7.
3. The installed iOS version equals 27.2.1.
4. The Darwin OS build string was successfully read from that device.

Passing this gate confirms only that the device metadata matches the configured research target. It does **not** prove that an exploit or jailbreak is available.

## Compatibility evidence required

Before an exploit provider can be considered compatible, maintainers must record a public source, exact device and installed OS build, reproducible test procedure, independent review, failure/recovery procedure, and code provenance/license. For A15, evidence must also establish that the required platform-mitigation bypass is present and validated. A kernel read/write claim alone is not proof of a complete jailbreak.

The default VEXOR provider remains unavailable until those gates are met.

## Sources

- [The Revealer Project — Terminus and Slopamine announcements](https://www.teapaw.org/Revealer_us)
- [Terminus contributor @0xjohnny — target range and A14+ SPTM status](https://www.teapaw.org/0xjohnny)
- [IPSW Downloads — iPhone14,7 iOS 27.2.1 build 24B156](https://ipsw.me/download/iPhone14%2C7/24B156/)
- [The Apple Wiki — iOS 27.x jailbreak compatibility matrix](https://theapplewiki.com/wiki/Jailbreak/27.x)
