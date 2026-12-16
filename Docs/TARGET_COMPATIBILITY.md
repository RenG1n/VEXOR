# Target compatibility

## Configured target

- Hardware identifier: iPhone14,7
- Device family: iPhone 14 / A15
- iOS marketing version: 27.2.1
- Darwin OS build: read from the device at runtime; not hard-coded
- Intended jailbreak design: rootless, semi-untethered

## Research snapshot — 2026-12-16

**Status: no publicly released jailbreak is confirmed for iPhone14,7 on iOS 27.2.1.**

The Apple Wiki's iOS 27.x compatibility matrix currently lists "No Tool Available" for iOS 27.2.1, including the iPhone 14 column. Its general jailbreak status table also does not list a public tool for the iPhone 14 family on iOS 27.x.

The Revealer Project announced "Terminus", described as a kernel read/write exploit for iOS 27.1–27.2.1 and tested on a range of devices. This is currently treated as a **research announcement, not a released or independently reproducible exploit package**. A kernel read/write primitive alone does not establish a complete jailbreak.

The iPhone 14 (iPhone14,7) uses A15. Device research references report no public bootrom exploit for this hardware generation. Community research notes that newer devices may require additional platform-mitigation work, including an SPTM bypass, before kernel access can become a usable jailbreak. VEXOR does not assume that Terminus includes those components.

Therefore, the default provider remains unavailable. Do not enable activation, bootstrap installation, package management, tweak injection, or persistence based on the announcement alone.

## Exact-target gate

The Research Roadmap marks target identification as verified only when all of
the following are true:

1. The app is running on a physical device, not a simulator.
2. The hardware identifier equals iPhone14,7.
3. The installed iOS version equals 27.2.1.
4. The Darwin OS build string was successfully read from that device.

Passing this gate confirms only that the device metadata matches the configured
research target. It does **not** prove that an exploit or jailbreak is available.

## Compatibility evidence required

Before an exploit provider can be considered compatible, maintainers must
record a public source, exact device and OS build, reproducible test procedure,
independent review, failure/recovery procedure, and code provenance/license.
A kernel read/write claim alone is not proof of a complete jailbreak.

The default VEXOR provider remains unavailable until those gates are met.

## Sources

- [The Apple Wiki — iOS 27.x jailbreak compatibility matrix](https://theapplewiki.com/wiki/Jailbreak/27.x)
- [The Apple Wiki — current jailbreak tool status](https://theapplewiki.com/wiki/Jailbreaking)
- [The Revealer Project — Terminus announcement](https://x.com/Revealer_us/status/2132528495485935716)
- [iPhone 14 (iPhone14,7) hardware and bootrom research profile](https://www.getyahrootback.com/ios/devices/apple-iphone-14/)
- [iOS 27 jailbreak demonstrations and public-release status](https://www.ithinkdiff.com/ios-27-jailbreak-status/)
