#!/usr/bin/env bash
# Purpose: Show that the first matching branch wins.
shopt -u nocasematch || { printf '%s\n' 'ERROR: could not disable nocasematch.' >&2; exit 1; }
ticket=${1-OPS-urgent}
case "$ticket" in
    OPS-urgent) printf '%s\n' 'Specific urgent ticket branch.' || exit 1 ;;
    OPS-*) printf '%s\n' 'General operations ticket branch.' || exit 1 ;;
    *) printf '%s\n' 'ERROR: unsupported ticket.' >&2 || exit 1; exit 1 ;;
esac
