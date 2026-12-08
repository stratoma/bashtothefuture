#!/usr/bin/env bash
# Purpose: Reject repeated value options but permit repeated verbose flags.
employee=''
action=''
employee_seen=off
action_seen=off
verbose=off
while getopts ':u:a:v' option; do
    case "$option" in
        u)
            if [[ "$employee_seen" == on ]]; then
                printf '%s\n' 'ERROR: -u must not be repeated.' >&2 || exit 1
                exit 2
            fi
            employee_seen=on
            employee=$OPTARG
            ;;
        a)
            if [[ "$action_seen" == on ]]; then
                printf '%s\n' 'ERROR: -a must not be repeated.' >&2 || exit 1
                exit 2
            fi
            action_seen=on
            action=$OPTARG
            ;;
        v) verbose=on ;;
        :) printf 'ERROR: option -%s requires an argument.\n' "$OPTARG" >&2 || exit 1; exit 2 ;;
        \?) printf 'ERROR: unsupported option: -%s\n' "$OPTARG" >&2 || exit 1; exit 2 ;;
    esac
done
printf 'Employee: %s\nAction: %s\nVerbose: %s\n' "$employee" "$action" "$verbose" || exit 1
