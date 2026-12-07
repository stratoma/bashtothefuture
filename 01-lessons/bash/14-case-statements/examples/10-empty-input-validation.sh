#!/usr/bin/env bash
# Purpose: Distinguish an empty fictional action from an unsupported action.
shopt -u nocasematch || { printf '%s\n' 'ERROR: could not disable nocasematch.' >&2; exit 1; }
action=${1-}
case "$action" in
    '') printf '%s\n' 'ERROR: action is empty.' >&2 || exit 1; exit 1 ;;
    report) printf '%s\n' 'Report selected.' || exit 1 ;;
    *) printf '%s\n' 'ERROR: unsupported action.' >&2 || exit 1; exit 1 ;;
esac
