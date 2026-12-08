#!/usr/bin/env bash
# Purpose: Display help only when it is the sole option.
shopt -u nocasematch || { printf '%s\n' 'ERROR: could not disable nocasematch.' >&2; exit 1; }
usage() {
    printf '%s\n' 'Usage: 11-help-and-usage.sh -h' \
        '       11-help-and-usage.sh -v' || return 1
}
help_requested=off
verbose=off
while getopts ':hv' option; do
    case "$option" in
        h) help_requested=on ;;
        v) verbose=on ;;
        :) printf 'ERROR: option -%s requires an argument.\n' "$OPTARG" >&2 || exit 1; exit 2 ;;
        \?) printf 'ERROR: unsupported option: -%s\n' "$OPTARG" >&2 || exit 1; exit 2 ;;
    esac
done
if [[ "$help_requested" == on ]]; then
    if [[ "$#" -ne 1 || "$1" != -h ]]; then
        printf '%s\n' 'ERROR: use -h alone.' >&2 || exit 1
        exit 2
    fi
    usage || exit 1
    exit 0
fi
printf 'Help: off\nVerbose: %s\n' "$verbose" || exit 1
