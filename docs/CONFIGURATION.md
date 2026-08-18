# Configuration

The app currently loads two bundled JSON resources through the same asynchronous boundary a remote implementation can adopt later.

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

Unknown option identifiers are ignored. A selection step with no recognized options is dropped and reported as a warning. The resulting flow must still contain one of every supported step kind, use unique IDs, start with Welcome, end with the plan, and satisfy the summary prerequisites.

## Product configuration

`config.json` provides input limits and capacity coefficients:

```json
{
  "version": 1,
  "weeklyHours": { "minimum": 5, "maximum": 60 },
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

All bounds and coefficients must be positive, and multiplier maps must cover every domain option exactly once after unknown identifiers are removed.

## Remote source extension

To load live configuration, implement `OnboardingResourceLoading` in a networking module and inject it into `OnboardingDefinitionRepository`. HTTP details, caching, authentication, and retries remain outside the domain and UI targets.
