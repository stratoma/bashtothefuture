#!/usr/bin/env bash
# Purpose: Introduce parsing fictional verbose and force flags.
verbose=off
force=off
while getopts ':vf' option; do
    case "$option" in
        v) verbose=on ;;
        f) force=on ;;
        \?) printf 'ERROR: unsupported option: -%s\n' "$OPTARG" >&2 || exit 1; exit 2 ;;
        :) printf 'ERROR: option -%s requires an argument.\n' "$OPTARG" >&2 || exit 1; exit 2 ;;
    esac
done
printf 'Verbose: %s\nForce: %s\n' "$verbose" "$force" || exit 1
