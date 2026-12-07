#!/usr/bin/env bash
# Purpose: Propagate a fictional action classifier's status.
shopt -u nocasematch || { printf '%s\n' 'ERROR: could not disable nocasematch.' >&2; exit 1; }
check_action() {
    case "$1" in
        report) return 0 ;;
        *) return 1 ;;
    esac
}
action=${1-report}
if check_action "$action"; then
    printf '%s\n' 'Action accepted (simulation).' || exit 1
else
    printf '%s\n' 'ERROR: action rejected.' >&2 || exit 1
    exit 1
fi
