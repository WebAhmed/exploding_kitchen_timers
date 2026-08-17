#!/usr/bin/env bash

set -euo pipefail

ekt_repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ekt_source_root="$ekt_repo_root/source/ExplodingKitchenTimers"
ekt_script="$ekt_source_root/Scripts/4_World/KitchenTimerExplosive.c"
ekt_config="$ekt_source_root/config.cpp"
ekt_prefix_file="$ekt_source_root/\$PBOPREFIX\$"

ekt_require_file()
{
    if [[ ! -f "$1" ]]; then
        printf 'Missing required file: %s\n' "$1" >&2
        exit 1
    fi
}

ekt_require_text()
{
    if ! grep -Fq "$2" "$1"; then
        printf 'Missing required marker in %s: %s\n' "$1" "$2" >&2
        exit 1
    fi
}

ekt_require_file "$ekt_repo_root/mod.cpp"
ekt_require_file "$ekt_config"
ekt_require_file "$ekt_prefix_file"
ekt_require_file "$ekt_script"

ekt_prefix="$(tr -d '\r\n' < "$ekt_prefix_file")"
if [[ "$ekt_prefix" != 'ExplodingKitchenTimers' ]]; then
    printf 'Unexpected PBO prefix: %s\n' "$ekt_prefix" >&2
    exit 1
fi

ekt_require_text "$ekt_config" 'ExplodingKitchenTimers/Scripts/4_World'
ekt_require_text "$ekt_config" 'author = "Tut";'
ekt_require_text "$ekt_script" 'override protected void OnRingingStartServer()'
ekt_require_text "$ekt_script" 'GetGame().CreateObject("M67Grenade"'
ekt_require_text "$ekt_script" 'grenade.ActivateImmediate();'
ekt_require_text "$ekt_script" 'Delete();'
ekt_require_text "$ekt_script" 'EXPLODING_KITCHEN_TIMERS_TIMER_PERMISSIONS_V1'
ekt_require_text "$ekt_script" 'EXPLODING_KITCHEN_TIMERS_TIMER_PERMISSIONS_FIVE_SECOND_FUSE_V2'
ekt_require_text "$ekt_script" 'allowed_steam_ids'
ekt_require_text "$ekt_script" '$profile:ExplodingKitchenTimers/permissions.json'
ekt_require_text "$ekt_script" 'identity.GetPlainId()'
ekt_require_text "$ekt_script" 'modded class ActionSetKitchenTimer'
ekt_require_text "$ekt_script" 'timer.ExplodingKitchenTimers_ApplyPermission(action_data.m_Player);'
ekt_require_text "$ekt_script" 'if (!m_ExplodingKitchenTimersArmed)'
ekt_require_text "$ekt_script" 'm_ExplodingKitchenTimersArmed = false;'
ekt_require_text "$ekt_script" 'void ExplodingKitchenTimers_DetonateIfArmed()'
ekt_require_text "$ekt_script" 'CallLater(ExplodingKitchenTimers_DetonateIfArmed, EXPLODING_KITCHEN_TIMERS_AUTHORIZED_FUSE_MILLISECONDS, false);'
ekt_require_text "$ekt_script" 'Remove(ExplodingKitchenTimers_DetonateIfArmed);'
ekt_require_text "$ekt_script" 'EXPLODING_KITCHEN_TIMERS_AUTHORIZED_FUSE_MILLISECONDS = 5000;'
ekt_require_text "$ekt_script" 'Authorized five-second fuse expired; detonating.'

if grep -RniE 'SecondsTo01\(5\)|SetAlarmTimeServer|m_ExplodingKitchenTimersFuseGeneration|FIVE_SECOND_FUSE_V1' \
    "$ekt_repo_root/README.md" \
    "$ekt_repo_root/mod.cpp" \
    "$ekt_repo_root/source"; then
    printf 'Obsolete timer override detected.\n' >&2
    exit 1
fi

printf 'Source validation passed: authorized five-second fuse v2.\n'
