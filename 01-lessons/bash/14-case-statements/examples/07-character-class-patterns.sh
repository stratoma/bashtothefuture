#!/usr/bin/env bash
# Purpose: Match a single digit in a fictional priority label.
shopt -u nocasematch || { printf '%s\n' 'ERROR: could not disable nocasematch.' >&2; exit 1; }
priority=${1-P2}
case "$priority" in
    P[0123]) printf 'Supported priority: %s\n' "$priority" || exit 1 ;;
    *) printf '%s\n' 'ERROR: expected P0, P1, P2, or P3.' >&2 || exit 1; exit 1 ;;
esac
