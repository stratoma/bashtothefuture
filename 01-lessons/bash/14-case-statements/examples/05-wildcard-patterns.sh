#!/usr/bin/env bash
# Purpose: Match a fictional ticket prefix with the star pattern.
shopt -u nocasematch || { printf '%s\n' 'ERROR: could not disable nocasematch.' >&2; exit 1; }
ticket=${1-OPS-104}
case "$ticket" in
    OPS-*) printf 'Operations ticket: %s\n' "$ticket" || exit 1 ;;
    *) printf '%s\n' 'ERROR: expected an OPS- ticket.' >&2 || exit 1; exit 1 ;;
esac
