#!/usr/bin/env bash
# Purpose: Process independent employee, action, and verbose options.
employee=''
action=''
verbose=off
while getopts ':u:a:v' option; do
    case "$option" in
        u) employee=$OPTARG ;;
        a) action=$OPTARG ;;
        v) verbose=on ;;
        \?) printf 'ERROR: unsupported option: -%s\n' "$OPTARG" >&2 || exit 1; exit 2 ;;
        :) printf 'ERROR: option -%s requires an argument.\n' "$OPTARG" >&2 || exit 1; exit 2 ;;
    esac
done
printf 'Employee: %s\nAction: %s\nVerbose: %s\n' "$employee" "$action" "$verbose" || exit 1
