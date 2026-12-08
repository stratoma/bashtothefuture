#!/usr/bin/env bash
# Purpose: Require both a fictional employee and action option.
employee=''
action=''
username_supplied=off
action_supplied=off
while getopts ':u:a:' option; do
    case "$option" in
        u) employee=$OPTARG; username_supplied=on ;;
        a) action=$OPTARG; action_supplied=on ;;
        :) printf 'ERROR: option -%s requires an argument.\n' "$OPTARG" >&2 || exit 1; exit 2 ;;
        \?) printf 'ERROR: unsupported option: -%s\n' "$OPTARG" >&2 || exit 1; exit 2 ;;
    esac
done
missing=off
if [[ "$username_supplied" != on ]]; then
    printf '%s\n' 'ERROR: option -u is required.' >&2 || exit 1
    missing=on
fi
if [[ "$action_supplied" != on ]]; then
    printf '%s\n' 'ERROR: option -a is required.' >&2 || exit 1
    missing=on
fi
if [[ "$missing" == on ]]; then
    exit 2
fi
invalid=off
if [[ -z "$employee" ]]; then
    printf '%s\n' 'ERROR: username must not be empty.' >&2 || exit 1
    invalid=on
fi
if [[ -z "$action" ]]; then
    printf '%s\n' 'ERROR: action must not be empty.' >&2 || exit 1
    invalid=on
fi
if [[ "$invalid" == on ]]; then
    exit 1
fi
printf 'Request: %s %s (simulation)\n' "$action" "$employee" || exit 1
