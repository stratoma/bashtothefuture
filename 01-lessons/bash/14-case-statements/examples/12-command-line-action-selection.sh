#!/usr/bin/env bash
# Purpose: Validate one command-line action before simulated selection.
shopt -u nocasematch || { printf '%s\n' 'ERROR: could not disable nocasematch.' >&2; exit 1; }
if [[ $# -ne 1 ]]; then
    printf '%s\n' 'ERROR: expected one action.' >&2 || exit 1
    exit 2
fi
case "$1" in
    report|review) printf 'Selected: %s (simulation)\n' "$1" || exit 1 ;;
    *) printf '%s\n' 'ERROR: unsupported action.' >&2 || exit 1; exit 1 ;;
esac
