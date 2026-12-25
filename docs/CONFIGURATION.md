# Configuration

This page describes version 1, which the app runs on today.
Version 2 is described in the `routeready-spec` repository, and the app can already read it: `FlowReader` is proved by every example of that specification, but the screens do not use it yet (decision [D25](PLAN.md#d25--the-server-describes-the-flow-and-the-answers-go-back-once)).

The app currently loads two bundled JSON resources for local development. A production source should deliver both sections in one revisioned response so flow and configuration are updated atomically.

## Flow resource

`flow.json` declares a contract version and ordered steps:

```json
{
  "version": 1,
  "steps": [
    { "id": "welcome", "type": "welcome" },
    {
      "id": "transport",
      "type": "transport_mode",
      "options": ["bicycle", "scooter", "car"]
    },
    { "id": "equipment", "type": "equipment_readiness" },
    {
      "id": "area",
      "type": "service_area",
      "options": ["city_center", "residential", "mixed"]
    },
    { "id": "availability", "type": "weekly_hours" },
    { "id": "plan", "type": "capacity_summary" }
  ]
}
```

Unknown option identifiers are ignored. A selection step with no recognized options is dropped and reported as a warning. The resulting flow must still contain one of every supported step kind, use unique IDs, start with Welcome, end with the plan, place equipment readiness after transport selection, and satisfy the summary prerequisites.

## Product configuration

`config.json` provides input limits and capacity coefficients:

```json
{
  "version": 1,
  "weeklyHours": { "minimum": 5, "maximum": 60 },
  "equipmentRequirements": {
    "bicycle": ["insulated_delivery_bag", "phone_mount", "protective_helmet", "reflective_gear"],
    "scooter": ["insulated_delivery_bag", "phone_mount", "protective_helmet"],
    "car": ["insulated_delivery_bag", "phone_mount", "vehicle_documents"]
  },
  "capacity": {
    "baseStopsPerHour": 2.4,
    "transportMultipliers": {
      "bicycle": 0.85,
      "scooter": 1.05,
      "car": 1.15
    },
    "areaMultipliers": {
      "city_center": 1.2,
      "residential": 0.9,
      "mixed": 1.0
    }
  }
}
```

All bounds and coefficients must be positive. Equipment requirements and multiplier maps must cover every transport mode. Each transport must have at least one unique equipment item.

Unknown transport and service-area identifiers are ignored, so completeness stays a decision of the domain values that consume the map.
An unknown equipment identifier is instead a mapping failure, because ignoring it would drop a requirement the courier is supposed to confirm.
Two identifiers that translate to the same domain value are a mapping failure and therefore produce the built-in fallback rather than a silently overwritten entry.

## Overrides for automation

A debug build accepts either section from the launch environment, under `ROUTEREADY_RESOURCE_FLOW` and `ROUTEREADY_RESOURCE_CONFIG`.
The text replaces the bundled file's bytes and nothing else: it is decoded, mapped, and validated like the file, and any failure produces the same atomic fallback.
End-to-end tests use this to prove configuration rules on screen; the fixtures live in `RouteReadyUITests/Fixtures` and are listed in [TESTING.md](TESTING.md#configuration-fixtures).
Release builds do not compile the override, so a launch setting can never change what a courier sees.

## Remote source extension

To load live configuration, expose one revisioned server document containing `flow` and `config`, map both sections into one `OnboardingDefinition`, and inject the provider at the composition root. HTTP details, caching, authentication, and retries remain outside the domain and UI targets.
