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
| Allowed SteamID64 sets timer on `timer_permissions` | One explosion occurs at the selected expiration |
| Unlisted SteamID64 sets timer | Timer rings normally and does not explode |
| Empty allowlist | Every timer rings normally and does not explode |
| Allowed player sets, then transfers timer | Explosion still occurs at the timer's current position |
| Unlisted player sets, then transfers timer to allowed player | Timer remains non-explosive |
| Armed timer is reset, then expires after being set by an unlisted player | Timer rings normally and does not explode |
| Allowed SteamID64 sets timer on `timer_permissions_five_second_fuse_v2` | One explosion occurs approximately five seconds after activation |
| Allowed timer is moved during the five-second fuse | Explosion occurs at the timer's current position |
| Allowed timer is turned off before five seconds | No explosion occurs |
| Allowed timer is reset before five seconds | The earlier callback is canceled and the latest authorized setting starts a fresh five-second fuse |
| Unlisted SteamID64 on `timer_permissions_five_second_fuse_v2` | Vanilla selected countdown is preserved; timer rings normally and never explodes |

## Log verification

The server log should contain:

```text
[ExplodingKitchenTimers] Authorized KitchenTimer expired; detonating.
```

For the `timer_permissions_five_second_fuse_v2` branch, the corresponding
detonation message is:

```text
[ExplodingKitchenTimers] Authorized five-second fuse expired; detonating.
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
