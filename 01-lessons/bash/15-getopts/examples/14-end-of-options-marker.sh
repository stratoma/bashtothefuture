#!/usr/bin/env bash
# Purpose: Show that -- ends option parsing and leaves later values positional.
verbose=off
while getopts ':v' option; do
    case "$option" in
        v) verbose=on ;;
        \?) printf 'ERROR: unsupported option: -%s\n' "$OPTARG" >&2 || exit 1; exit 2 ;;
    esac
done
remaining=$(( $# - OPTIND + 1 ))
printf 'Verbose: %s\nOPTIND: %s\nRemaining values: %s\n' \
    "$verbose" "$OPTIND" "$remaining" || exit 1
if [[ "$OPTIND" -le "$#" ]]; then
    printf 'First remaining value: %s\n' "${!OPTIND}" || exit 1
fi
