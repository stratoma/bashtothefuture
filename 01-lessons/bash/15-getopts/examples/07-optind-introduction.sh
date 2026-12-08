#!/usr/bin/env bash
# Purpose: Display where getopts stopped without shifting arguments.
verbose=off
while getopts ':v' option; do
    case "$option" in
        v) verbose=on ;;
        \?) printf 'ERROR: unsupported option: -%s\n' "$OPTARG" >&2 || exit 1; exit 2 ;;
    esac
done
processed=$((OPTIND - 1))
printf 'Verbose: %s\nOPTIND: %s\nArguments processed: %s\n' \
    "$verbose" "$OPTIND" "$processed" || exit 1
if [[ "$OPTIND" -le "$#" ]]; then
    printf 'Next positional value: %s\n' "${!OPTIND}" || exit 1
fi
