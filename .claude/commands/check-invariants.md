---
description: Audit RouteReady against the engineering constitution and product-flow contracts
---

Audit the current repository against `docs/ARCHITECTURE.md`.

Start with the deterministic guard:

```bash
Scripts/check-invariants.sh
```

Then gather evidence for each constitution item:

1. Compare every `Package.swift` dependency with the graph in `AGENTS.md`.
2. Confirm `CourierDomain` imports no platform UI, Observation, networking implementation, or project target.
3. Confirm `CourierUI` does not import `CourierData` or `AppComposition`.
4. Confirm the app target imports only UIKit and `AppComposition`.
5. Confirm view models do not reference navigation, a coordinator, a flow, its progress, or a repository.
6. Confirm `FlowProgress` is synchronous and platform-independent.
7. Confirm the format of a flow remains in `CourierData` and its resources.
8. Confirm fractional domain values use `Decimal` and a choice in the estimate has a multiplier for every option.
9. Confirm public domain values explicitly conform to `Sendable` where possible.
10. Confirm no source names a step ID or an option ID of a particular flow.
11. Confirm package manifests contain no URL dependency.

Report `invariant | HOLDS/VIOLATED | evidence`. Propose the smallest fix for each violation; apply fixes only when authorized.
