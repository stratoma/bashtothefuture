#!/usr/bin/env bash
# Purpose: Observe Bash's default diagnostic for an unsupported option.
shopt -u nocasematch || { printf '%s\n' 'ERROR: could not disable nocasematch.' >&2; exit 1; }
OPTERR=1
while getopts 'v' option; do
    case "$option" in
        v) printf '%s\n' 'Verbose flag selected.' || exit 1 ;;
        \?) printf 'getopts returned %s for an unsupported option.\n' "$option" || exit 1; exit 2 ;;
    esac
done
