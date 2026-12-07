#!/usr/bin/env bash
# Purpose: Select a fictional request using exact case patterns.
shopt -u nocasematch || { printf '%s\n' 'ERROR: could not disable nocasematch.' >&2; exit 1; }
request=${1-report}
case "$request" in
    report) printf '%s\n' 'Report requested (simulation).' || exit 1 ;;
    lock) printf '%s\n' 'Lock requested (simulation).' || exit 1 ;;
    *) printf 'ERROR: unsupported request: %s\n' "$request" >&2 || exit 1; exit 1 ;;
esac
