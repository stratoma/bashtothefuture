#!/usr/bin/env bash
# Purpose: Validate and simulate a fictional employee action from short options.
shopt -u nocasematch || { printf '%s\n' 'ERROR: could not disable nocasematch.' >&2 || :; exit 1; }
employee=''
action=''
verbose=off
while getopts ':u:a:v' option; do
    case "$option" in
        u) employee=$OPTARG ;;
        a) action=$OPTARG ;;
        v) verbose=on ;;
        :) printf 'ERROR: option -%s requires an argument.\n' "$OPTARG" >&2 || exit 1; exit 2 ;;
        \?) printf 'ERROR: unsupported option: -%s\n' "$OPTARG" >&2 || exit 1; exit 2 ;;
    esac
done
if (( OPTIND <= $# )); then
    printf '%s\n' 'ERROR: unexpected positional arguments.' >&2 || exit 1
    exit 2
fi
if [[ -z "$employee" || -z "$action" ]]; then
    printf '%s\n' 'ERROR: provide -u USERNAME and -a ACTION.' >&2 || exit 1
    exit 2
fi
case "$action" in
    lock|unlock|expire|archive|report) ;;
    *) printf '%s\n' 'ERROR: unsupported fictional action.' >&2 || exit 1; exit 1 ;;
esac
printf 'Request: %s\nEmployee: %s\nVerbose: %s\nExecution mode: SIMULATION\n' \
    "$action" "$employee" "$verbose" || exit 1
