#!/usr/bin/env bash
# Purpose: Show OPTARG preserving an employee label as one value.
employee=''
while getopts ':u:' option; do
    case "$option" in
        u) employee=$OPTARG ;;
        :) printf 'ERROR: -%s requires a value.\n' "$OPTARG" >&2 || exit 1; exit 2 ;;
        \?) printf 'ERROR: unsupported option: -%s\n' "$OPTARG" >&2 || exit 1; exit 2 ;;
    esac
done
printf 'OPTARG value: <%s>\n' "$employee" || exit 1
