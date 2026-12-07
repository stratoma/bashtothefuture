#!/usr/bin/env bash
# Purpose: Demonstrate case-sensitive fictional action selection.
shopt -u nocasematch || { printf '%s\n' 'ERROR: could not disable nocasematch.' >&2; exit 1; }
action=${1-report}
case "$action" in
    report) printf '%s\n' 'Lowercase report accepted.' || exit 1 ;;
    *) printf '%s\n' 'ERROR: action must be lowercase report.' >&2 || exit 1; exit 1 ;;
esac
