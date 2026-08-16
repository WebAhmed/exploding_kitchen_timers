# Testing

## Test environment

Load `@ExplodingKitchenTimers` as a client mod and server mod on a local DayZ
server. Administrative tools may be loaded separately to spawn KitchenTimer
items, but they are not dependencies of this mod.

## Acceptance tests

Run each test with a newly spawned KitchenTimer:

| Test | Expected result |
| --- | --- |
| Short duration | One explosion occurs when ringing begins |
| 30-second duration | One explosion occurs after approximately 30 seconds |
| 60-second duration | One explosion occurs after approximately 60 seconds |
| Timer remains in inventory | Explosion occurs at the timer's current position |
| Timer placed or thrown | Explosion occurs at the timer's world position |

## Log verification

The server log should contain:

```text
[ExplodingKitchenTimers] KitchenTimer expired; detonating.
```

The server log must not contain script compilation errors, missing module
errors, or failures to create `M67Grenade`.

## Release criteria

A build is eligible for release only when:

1. `tools/validate-source.sh` passes.
2. Addon Builder reports `Build Successful` with binarization enabled.
3. `tools/validate-pbo.sh` passes.
4. All acceptance tests produce exactly one explosion.
5. No new script errors appear in the client or server logs.
