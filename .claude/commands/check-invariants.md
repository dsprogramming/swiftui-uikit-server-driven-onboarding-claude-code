---
description: Audit RouteReady against the engineering constitution and product-flow contracts
---

Audit the current repository against `docs/ARCHITECTURE.md`.

Start with the deterministic guard:

```bash
Scripts/check-invariants.sh
```

Then gather evidence for each constitution item:

1. Compare every `Package.swift` dependency with the graph in `CLAUDE.md`.
2. Confirm `CourierDomain` imports no platform UI, Observation, networking implementation, or project target.
3. Confirm `CourierUI` does not import `CourierData` or `AppComposition`.
4. Confirm the app target imports only UIKit and `AppComposition`.
5. Confirm view models do not reference navigation, coordinator, flow, session, or repository ownership.
6. Confirm `OnboardingFlow` is synchronous and platform-independent.
7. Confirm wire IDs and DTO keys remain in `CourierData` and its resources.
8. Confirm fractional domain values use `Decimal` and maps cover all selectable cases.
9. Confirm public domain values explicitly conform to `Sendable` where possible.
10. Confirm equipment requires transport, summary requires all session values, and transport changes clear stale readiness.
11. Confirm package manifests contain no URL dependency.

Report `invariant | HOLDS/VIOLATED | evidence`. Propose the smallest fix for each violation; apply fixes only when authorized.
