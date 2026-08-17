# Exploding Kitchen Timers

Exploding Kitchen Timers is a DayZ gameplay mod that turns the vanilla
KitchenTimer into a timed explosive.

The project preserves the duration selected by the player. When the countdown
expires, the server detonates an M67 grenade at the timer's position.

## Goals

- Preserve the vanilla KitchenTimer interaction and countdown
- Execute explosive behavior authoritatively on the server
- Follow the standard DayZ script-mod structure
- Maintain a reproducible build and validation workflow

## Author

Tut

## Behavior

- The player selects a duration using the vanilla KitchenTimer interaction.
- DayZ manages the countdown without a custom timing implementation.
- The server intercepts the transition into the ringing state.
- The expired timer is removed at its world position.
- An M67 grenade is created and immediately activated at that position.

## Timer permissions branch

The `timer_permissions` branch adds a server-managed SteamID64 allowlist while
preserving the selected countdown and the baseline detonation behavior.

- The server checks the identity of the player who sets the timer.
- A timer set by an allowed player is armed as an explosive.
- A timer set by any other player remains a normal KitchenTimer and only rings.
- Authorization remains attached to the armed timer if it is held, stored,
  placed, thrown, or transferred before expiration.
- Resetting or turning off a timer clears its explosive authorization.
- Re-setting a timer evaluates the current player against the allowlist again.

On first use, the server creates an empty, deny-by-default configuration at:

```text
$profile:ExplodingKitchenTimers/permissions.json
```

Add one or more SteamID64 values, then restart the server:

```json
{
    "allowed_steam_ids": [
        "76561198000000001",
        "76561198000000002"
    ]
}
```

An empty, missing, or invalid allowlist never authorizes an explosive timer.
No CF or Community Online Tools dependency is introduced.

## Implementation

The gameplay code is isolated in the `4_World` script module. Explosive
behavior is wrapped in `#ifdef SERVER` so creation, deletion, and detonation are
server-authoritative.

```text
source/ExplodingKitchenTimers/
├── config.cpp
├── $PBOPREFIX$
└── Scripts/
    └── 4_World/
        └── KitchenTimerExplosive.c
```

The source directory is packed with the PBO prefix:

```text
ExplodingKitchenTimers
```

This resolves the configured module path:

```text
ExplodingKitchenTimers/Scripts/4_World
```

## Development

Validate the repository before building:

```bash
./tools/validate-source.sh
```

Build instructions are available in [`docs/BUILDING.md`](docs/BUILDING.md).
The runtime test plan is available in [`docs/TESTING.md`](docs/TESTING.md).

## License

This project is released under the MIT License.
