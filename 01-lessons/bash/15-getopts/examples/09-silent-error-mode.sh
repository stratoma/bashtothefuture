#!/usr/bin/env bash
# Purpose: Handle an unsupported option with silent getopts mode.
while getopts ':v' option; do
    case "$option" in
        v) printf '%s\n' 'Verbose flag selected.' || exit 1 ;;
        :) printf 'ERROR: option -%s requires an argument.\n' "$OPTARG" >&2 || exit 1; exit 2 ;;
        \?) printf 'ERROR: unsupported option: -%s\n' "$OPTARG" >&2 || exit 1; exit 2 ;;
    esac
done
printf '%s\n' 'Options accepted.' || exit 1
