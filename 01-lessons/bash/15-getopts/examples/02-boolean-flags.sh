#!/usr/bin/env bash
# Purpose: Set optional verbose and simulation boolean flags.
verbose=off
simulation=off
while getopts ':vs' option; do
    case "$option" in
        v) verbose=on ;;
        s) simulation=on ;;
        \?) printf 'ERROR: unsupported option: -%s\n' "$OPTARG" >&2 || exit 1; exit 2 ;;
        :) printf 'ERROR: option -%s requires an argument.\n' "$OPTARG" >&2 || exit 1; exit 2 ;;
    esac
done
printf 'Verbose mode: %s\nSimulation mode: %s\n' "$verbose" "$simulation" || exit 1
