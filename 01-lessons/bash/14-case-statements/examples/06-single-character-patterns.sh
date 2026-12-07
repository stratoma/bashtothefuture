#!/usr/bin/env bash
# Purpose: Match exactly one character in a fictional desk label.
shopt -u nocasematch || { printf '%s\n' 'ERROR: could not disable nocasematch.' >&2; exit 1; }
desk=${1-desk-A}
case "$desk" in
    desk-?) printf 'Single-character desk label: %s\n' "$desk" || exit 1 ;;
    *) printf '%s\n' 'ERROR: expected desk- followed by one character.' >&2 || exit 1; exit 1 ;;
esac
