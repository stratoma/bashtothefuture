#!/usr/bin/env bash
# Require exactly one nonempty fictional configuration label.

if [[ "$#" -ne 1 ]]; then
    printf 'ERROR: expected exactly one argument; received %s.\n' "$#" >&2 || exit $?
    printf 'Usage: %s CONFIG_LABEL\n' "$0" >&2 || exit $?
    exit 2
fi

if [[ -z "$1" ]]; then
    printf '%s\n' 'ERROR: configuration label must not be empty.' >&2 || exit $?
    exit 1
fi

printf 'Configuration label accepted for review: <%s>\n' "$1" || exit $?
exit 0
