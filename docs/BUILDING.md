# Building

## Requirements

- DayZ
- DayZ Server
- DayZ Tools
- A mounted DayZ project drive at `P:`
- Git Bash for repository validation

The expected Windows paths for the development environment are:

```text
DayZ:        G:\SteamLibrary\steamapps\common\DayZ
DayZ Server: G:\SteamLibrary\steamapps\common\DayZServer
DayZ Tools:  G:\SteamLibrary\steamapps\common\DayZ Tools
Project:     G:\DayZModding\exploding_kitchen_timers
Work drive:  P:\exploding_kitchen_timers
```

## Pre-build validation

Run from the repository root in Git Bash:

```bash
./tools/validate-source.sh
```

Do not build unless validation passes.

## Addon Builder settings

Open **Addon Builder** from DayZ Tools and use the following values:

| Setting | Value |
| --- | --- |
| Addon source directory | `P:\exploding_kitchen_timers\source\ExplodingKitchenTimers` |
| Destination directory or filename | `G:\SteamLibrary\steamapps\common\DayZServer\@ExplodingKitchenTimers\addons` |
| Addon prefix | `ExplodingKitchenTimers` |
| Addon version | `1` |
| Clear temp folder | Enabled |
| Sign output PBO file | Disabled for local development |
| Binarize | Enabled |
| Binarize all textures | Disabled |
| Enable extended logging | Enabled |

Under **Options**, ensure the direct-copy list includes `*.c` and does not
include `*.cpp`:

```text
*.c;*.emat;*.edds;*.ptc;*.imageset;*.layout;*.ogg;*.paa;*.fnt;*.tga;*.xml;*.csv;*.rvmat;*.map;*.html;*.json;*.txt
```

Select **Pack** and require Addon Builder to finish with `Build Successful`.
The destination must be the `addons` directory, not a path ending in
`ExplodingKitchenTimers.pbo`; Addon Builder derives the PBO filename from the
source directory name.

## Package metadata

Copy `mod.cpp` into the packaged mod directory:

```bash
cp mod.cpp '/g/SteamLibrary/steamapps/common/DayZServer/@ExplodingKitchenTimers/mod.cpp'
```

The resulting package should contain:

```text
@ExplodingKitchenTimers/
├── mod.cpp
└── addons/
    └── ExplodingKitchenTimers.pbo
```

## Post-build validation

Run:

```bash
./tools/validate-pbo.sh \
  '/g/SteamLibrary/steamapps/common/DayZServer/@ExplodingKitchenTimers/addons/ExplodingKitchenTimers.pbo'
```

Do not launch the server unless PBO validation passes.

## Permissions configuration

Start the server with the validated PBO and set a KitchenTimer once. The mod
creates this file beneath the directory selected by the server's `-profiles`
launch argument:

```text
ExplodingKitchenTimers\permissions.json
```

For a server launched with `-profiles=profiles` from the DayZ Server directory,
the complete path is:

```text
G:\SteamLibrary\steamapps\common\DayZServer\profiles\ExplodingKitchenTimers\permissions.json
```

Stop the server, replace the empty array with one or more permitted SteamID64
values, save the file, and restart the server:

```json
{
    "allowed_steam_ids": [
        "76561198000000001"
    ]
}
```

Use quoted 17-digit SteamID64 strings. One entry permits one account; additional
entries permit additional accounts. The configuration is loaded once per
server process, so configuration changes require a restart.
