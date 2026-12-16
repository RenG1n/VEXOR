# Target compatibility

## Configured target

- Hardware identifier: iPhone14,7
- Device family: iPhone 14 / A15
- iOS marketing version: 27.2.1
- Darwin OS build: read from the device at runtime; not hard-coded
- Intended jailbreak design: rootless, semi-untethered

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
