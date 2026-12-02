#!/usr/bin/env bash
# Compare braced multi-digit parameters with the ambiguous expansion $10.

if [[ "$#" -lt 11 ]]; then
    printf 'ERROR: provide at least 11 arguments; received %s.\n' "$#" >&2 || exit $?
    printf 'Usage: %s ARG1 ARG2 ARG3 ARG4 ARG5 ARG6 ARG7 ARG8 ARG9 ARG10 ARG11\n' \
        "$0" >&2 || exit $?
    exit 2
fi

printf 'Argument %s: <%s>\n' "\${1}" "${1}" || exit $?
printf 'Argument %s: <%s>\n' "\${10}" "${10}" || exit $?
printf 'Argument %s: <%s>\n' "\${11}" "${11}" || exit $?

# This intentionally demonstrates that unbraced $10 means $1 followed by 0.
# shellcheck disable=SC1037
printf 'Unbraced %s (argument 1 followed by literal 0): <%s>\n' "\$10" "$10" || exit $?

exit 0
