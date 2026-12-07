#!/usr/bin/env bash
# Purpose: Select a fictional administrative workflow without making changes.
shopt -u nocasematch || { printf '%s\n' 'ERROR: could not disable nocasematch.' >&2; exit 1; }
if [[ $# -ne 2 ]]; then
    printf '%s\n' 'ERROR: expected ACTION and LABEL.' >&2 || exit 1
    exit 2
fi
action=$1
label=$2
if [[ -z "$label" ]]; then
    printf '%s\n' 'ERROR: label must not be empty.' >&2 || exit 1
    exit 1
fi
case "$action" in
    inspect) description='Inspect request' ;;
    review) description='Review request' ;;
    *) printf '%s\n' 'ERROR: unsupported action.' >&2 || exit 1; exit 1 ;;
esac
printf '%s: %s\n%s\n' "$description" "$label" 'Mode: SIMULATION' || exit 1
