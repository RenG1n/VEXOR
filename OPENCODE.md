# OpenCode instructions for VEXOR

You are working in the VEXOR repository, a native iOS research project.

## Rules

- Preserve the target context: iPhone 14 (iPhone14,7 / A15), iOS 27.2.1, intended rootless and semi-untethered design.
- Do not claim compatibility or exploit availability without reproducible evidence for the exact device and build.
- Never add fake success states, simulated kernel access, pretend root access, or UI that implies jailbreak activation works when it does not.
- Keep the project modular, use Swift best practices, and explain any new entitlement or private API requirement.
- Do not add destructive device operations.
- Do not copy code with incompatible licensing. Record provenance and license for external code.
- Prefer small, reviewable commits and run the available build/tests after changes.

## Workflow

1. Inspect the existing project and current CI status.
2. Make a short plan before significant changes.
3. Implement one coherent stage at a time.
4. Run XcodeGen and xcodebuild on macOS CI.
5. Fix compile errors before adding features.
6. Update README and CHANGELOG for user-visible changes.
7. Report verified facts separately from assumptions and open research questions.
