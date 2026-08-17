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
## Branch variants

### `fixed_five_second_fuse`

This branch applies a fixed five-second fuse whenever the player selects any
positive timer duration.

- Any positive duration selection becomes five seconds.
- Turning the timer off still cancels the countdown.
- The timer explodes when the five-second countdown expires.
- Held, stored, placed, and thrown timers are supported.
- The explosion occurs at the timer's current position.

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
