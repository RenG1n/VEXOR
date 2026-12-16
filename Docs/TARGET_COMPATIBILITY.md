# Target compatibility research

Last reviewed: 2026-12-16

## Primary development target

| Field | Target |
|---|---|
| Device | iPhone 14 |
| Machine identifier | `iPhone14,7` |
| SoC | Apple A15 |
| iOS version | 27.2.1 |
| Expected build | Verify on-device; do not hardcode as authoritative |
| Desired jailbreak layout | Rootless |
| Desired activation model | Semi-untethered |

## Public status assessment

As of this review, the available community compatibility matrix does not list a
public jailbreak tool for iOS 27.2.1. The iPhone 14 is an A15 device, so older
checkm8-based workflows for A8–A11 hardware are not applicable.

There are social-media claims about a forthcoming kernel read/write research
release for iOS 27.1–27.2.1. A claim or teaser is not a usable release and does
not establish a complete jailbreak chain. In particular, kernel read/write
alone does not prove that the required platform-security bypasses, trust-cache
handling, code-signing strategy, bootstrap, and reliable restart behavior are
available for this target.

**VEXOR status: research-only; no compatible exploit provider is verified.**
Do not change the capability registry to `available` based on rumors,
marketing pages, demos on different devices, or a kernel primitive alone.

## Evidence required before changing status

1. Public source release with a clear license and provenance.
2. Reproducible evidence on `iPhone14,7` and the exact installed OS build.
3. Independent review of the complete chain and its security assumptions.
4. Demonstrated recovery path and documented failure behavior.
5. Separate validation for rootless bootstrap, package management, tweak
   injection, and semi-untethered restart behavior.

## References

- [The Apple Wiki — iOS 27.x jailbreak status](https://theapplewiki.com/wiki/Jailbreak/27.x)
- [The Revealer Project — public announcement thread](https://www.nitter.cf/MasterMike88/status/2132528495485935716)
- [iPhone 14 device research profile](https://www.getyahrootback.com/ios/devices/apple-iphone-14/)

These references are leads for ongoing research, not a compatibility guarantee.
