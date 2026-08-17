#!/usr/bin/env bash

set -euo pipefail

if [[ $# -ne 1 ]]; then
    printf 'Usage: %s /path/to/ExplodingKitchenTimers.pbo\n' "$0" >&2
    exit 2
fi

ekt_pbo="$1"

if [[ ! -f "$ekt_pbo" ]]; then
    printf 'PBO not found: %s\n' "$ekt_pbo" >&2
    exit 1
fi

ekt_require_marker()
{
    if ! grep -aFqi "$2" "$1"; then
        printf 'Missing required PBO marker: %s\n' "$2" >&2
        exit 1
    fi
}

ekt_reject_marker()
{
    if grep -aFqi "$2" "$1"; then
        printf 'Rejected PBO marker detected: %s\n' "$2" >&2
        exit 1
    fi
}

ekt_require_marker "$ekt_pbo" 'config.bin'
ekt_require_marker "$ekt_pbo" 'Scripts\4_World\KitchenTimerExplosive.c'
ekt_require_marker "$ekt_pbo" 'ExplodingKitchenTimers'
ekt_require_marker "$ekt_pbo" 'EXPLODING_KITCHEN_TIMERS_V1'
ekt_require_marker "$ekt_pbo" 'EXPLODING_KITCHEN_TIMERS_TIMER_PERMISSIONS_V1'
ekt_require_marker "$ekt_pbo" 'EXPLODING_KITCHEN_TIMERS_TIMER_PERMISSIONS_FIVE_SECOND_FUSE_V2'
ekt_require_marker "$ekt_pbo" 'OnRingingStartServer'
ekt_require_marker "$ekt_pbo" 'ActivateImmediate'
ekt_require_marker "$ekt_pbo" 'allowed_steam_ids'
ekt_require_marker "$ekt_pbo" '$profile:ExplodingKitchenTimers/permissions.json'
ekt_require_marker "$ekt_pbo" 'GetPlainId'
ekt_require_marker "$ekt_pbo" 'ActionSetKitchenTimer'
ekt_require_marker "$ekt_pbo" 'ExplodingKitchenTimers_ApplyPermission'
ekt_require_marker "$ekt_pbo" 'ExplodingKitchenTimers_DetonateIfArmed'
ekt_require_marker "$ekt_pbo" 'CallLater'
ekt_require_marker "$ekt_pbo" 'Remove'
ekt_require_marker "$ekt_pbo" 'EXPLODING_KITCHEN_TIMERS_AUTHORIZED_FUSE_MILLISECONDS = 5000;'
ekt_require_marker "$ekt_pbo" 'Authorized five-second fuse expired; detonating.'

ekt_reject_marker "$ekt_pbo" 'config.cpp'
ekt_reject_marker "$ekt_pbo" 'SecondsTo01(5)'
ekt_reject_marker "$ekt_pbo" 'SetAlarmTimeServer'
ekt_reject_marker "$ekt_pbo" 'm_ExplodingKitchenTimersFuseGeneration'
ekt_reject_marker "$ekt_pbo" 'FIVE_SECOND_FUSE_V1'
ekt_reject_marker "$ekt_pbo" 'ExplodingKitchenTimers\Scripts'

printf 'PBO validation passed: authorized five-second fuse v2: %s\n' "$ekt_pbo"
