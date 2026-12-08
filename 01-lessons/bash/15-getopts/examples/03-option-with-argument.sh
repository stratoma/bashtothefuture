#!/usr/bin/env bash
# Purpose: Accept an employee label as an option argument.
employee=''
while getopts ':u:' option; do
    case "$option" in
        u) employee=$OPTARG ;;
        :) printf 'ERROR: option -%s requires an argument.\n' "$OPTARG" >&2 || exit 1; exit 2 ;;
        \?) printf 'ERROR: unsupported option: -%s\n' "$OPTARG" >&2 || exit 1; exit 2 ;;
    esac
done
if [[ -z "$employee" ]]; then
    printf '%s\n' 'ERROR: use -u USERNAME with a nonempty value.' >&2 || exit 1
    exit 1
fi
printf 'Employee label: %s\n' "$employee" || exit 1
