# Testing

## Test environment

Load `@ExplodingKitchenTimers` as a server mod on a local DayZ server. Clients
do not need the mod. Administrative tools may be loaded separately to spawn
KitchenTimer items, but they are not dependencies of this mod.

## Acceptance tests

Run each test with a newly spawned KitchenTimer:

| Test | Expected result |
| --- | --- |
| Short duration | One explosion occurs when ringing begins |
| 30-second duration | One explosion occurs after approximately 30 seconds |
| 60-second duration | One explosion occurs after approximately 60 seconds |
| Timer remains in inventory | Explosion occurs at the timer's current position |
| Timer placed or thrown | Explosion occurs at the timer's world position |
| Allowed SteamID64 sets timer | One explosion occurs at the selected expiration |
| Unlisted SteamID64 sets timer | Timer rings normally and does not explode |
| Empty allowlist | Every timer rings normally and does not explode |
| Allowed player sets, then transfers timer | Explosion still occurs at the timer's current position |
| Unlisted player sets, then transfers timer to allowed player | Timer remains non-explosive |
| Armed timer is reset, then expires after being set by an unlisted player | Timer rings normally and does not explode |

## Log verification

The server log should contain:

```text
[ExplodingKitchenTimers] Authorized KitchenTimer expired; detonating.
```

For an allowed player, the log must first contain an authorization message for
that SteamID64. For an unlisted player, it must contain a denial message and:

```text
[ExplodingKitchenTimers] KitchenTimer expired without explosive authorization; ringing normally.
```

The server log must not contain script compilation errors, missing module
errors, or failures to create `M67Grenade`.

## Release criteria

A build is eligible for release only when:

1. `tools/validate-source.sh` passes.
2. Addon Builder reports `Build Successful` with binarization enabled.
3. `tools/validate-pbo.sh` passes.
4. Authorized acceptance tests produce exactly one explosion and unauthorized
   acceptance tests produce none.
5. No new script errors appear in the client or server logs.
