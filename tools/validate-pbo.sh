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

ekt_require_marker "$ekt_pbo" 'GetGame().GetCallQueue(CALL_CATEGORY_SYSTEM).Call(ExplodingKitchenTimers_DetonateGrenade, grenade);'
ekt_require_marker "$ekt_pbo" 'GetGame().GetCallQueue(CALL_CATEGORY_SYSTEM).Call(ExplodingKitchenTimers_CreateExplosion, explosionPosition);'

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

ekt_require_marker "$ekt_pbo" 'SetAlarmTimeServer'
ekt_require_marker "$ekt_pbo" 'm_AlarmInSecs = 5;'
ekt_require_marker "$ekt_pbo" 'SecondsTo01(m_AlarmInSecs)'
ekt_require_marker "$ekt_pbo" 'Five-second fuse expired; detonating.'

ekt_require_marker "$ekt_pbo" 'OnRingingStartServer'
ekt_require_marker "$ekt_pbo" 'ActivateImmediate'
ekt_require_marker "$ekt_pbo" 'Delete();'

ekt_reject_marker "$ekt_pbo" 'config.cpp'
ekt_reject_marker "$ekt_pbo" 'SecondsTo01(5)'
ekt_reject_marker "$ekt_pbo" 'ExplodingKitchenTimers\Scripts'

printf 'PBO validation passed: fixed five-second fuse: %s\n' "$ekt_pbo"