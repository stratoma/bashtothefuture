#!/usr/bin/env bash
# Distinguish an absent first argument from empty, whitespace-only, and populated values.

first_argument=${1-}

if [[ "$#" -eq 0 ]]; then
    printf '%s\n' 'Argument 1: not supplied (argument count is zero).' || exit $?
else
    printf 'Argument 1 literal value: <%s>\n' "$first_argument" || exit $?
    printf 'Argument 1 character count: %s\n' "${#first_argument}" || exit $?
    if [[ -z "${1-}" ]]; then
        printf '%s\n' 'Argument 1 content: empty.' || exit $?
    else
        printf '%s\n' 'Argument 1 content: nonempty.' || exit $?
    fi
fi

if (( BASH_VERSINFO[0] > 4 ||
    (BASH_VERSINFO[0] == 4 && BASH_VERSINFO[1] >= 2) )); then
    if [[ -v 1 ]]; then
        printf '%s\n' 'Bash [[ -v 1 ]] check: first positional parameter is set.' || exit $?
    else
        printf '%s\n' 'Bash [[ -v 1 ]] check: first positional parameter is unset.' || exit $?
    fi
else
    printf '%s\n' 'Bash [[ -v 1 ]] check skipped: this Bash is older than 4.2.' || exit $?
    printf '%s\n' 'Use $# to determine whether a first argument was supplied.' || exit $?
fi

exit 0
