#!/usr/bin/env bash
# Require two nonempty fictional employee fields before printing a report.

if [[ "$#" -ne 2 ]]; then
    printf 'ERROR: expected exactly two arguments; received %s.\n' "$#" >&2 || exit $?
    printf 'Usage: %s USERNAME DEPARTMENT\n' "$0" >&2 || exit $?
    exit 2
fi

validation_status=0
if [[ -z "$1" ]]; then
    printf '%s\n' 'ERROR: username must not be empty.' >&2 || exit $?
    validation_status=1
fi
if [[ -z "$2" ]]; then
    printf '%s\n' 'ERROR: department must not be empty.' >&2 || exit $?
    validation_status=1
fi
if [[ "$validation_status" -ne 0 ]]; then
    exit "$validation_status"
fi

printf 'Fictional employee: %s\n' "$1" || exit $?
printf 'Fictional department: %s\n' "$2" || exit $?
exit 0
