#!/usr/bin/env bash

set -euo pipefail

ekt_repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ekt_source_root="$ekt_repo_root/source/ExplodingKitchenTimers_Scripts"
ekt_script="$ekt_source_root/4_World/KitchenTimerExplosive.c"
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
if [[ "$ekt_prefix" != 'ExplodingKitchenTimers\Scripts' ]]; then
    printf 'Unexpected PBO prefix: %s\n' "$ekt_prefix" >&2
    exit 1
fi

ekt_require_text "$ekt_config" 'ExplodingKitchenTimers/Scripts/4_World'
ekt_require_text "$ekt_config" 'author = "Tut";'
ekt_require_text "$ekt_script" 'override protected void OnRingingStartServer()'
ekt_require_text "$ekt_script" 'GetGame().CreateObject("M67Grenade"'
ekt_require_text "$ekt_script" 'grenade.ActivateImmediate();'
ekt_require_text "$ekt_script" 'Delete();'

if grep -RniE 'SecondsTo01\(5\)|SetAlarmTimeServer' \
    "$ekt_repo_root/README.md" \
    "$ekt_repo_root/mod.cpp" \
    "$ekt_repo_root/source"; then
    printf 'Obsolete timer override detected.\n' >&2
    exit 1
fi

printf 'Source validation passed.\n'
