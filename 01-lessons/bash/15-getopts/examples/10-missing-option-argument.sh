#!/usr/bin/env bash
# Purpose: Report a missing username for a required-value option.
while getopts ':u:' option; do
    case "$option" in
        u) printf 'Username value: %s\n' "$OPTARG" || exit 1 ;;
        :) printf 'ERROR: option -%s requires an argument.\n' "$OPTARG" >&2 || exit 1; exit 2 ;;
        \?) printf 'ERROR: unsupported option: -%s\n' "$OPTARG" >&2 || exit 1; exit 2 ;;
    esac
done
