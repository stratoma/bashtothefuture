#!/usr/bin/env bash
# Compare unset-only and unset-or-empty defaults for an optional third parameter.

printf 'Argument count: %s\n' "$#" || exit $?
printf 'Unset-only default (%s): <%s>\n' "\${3-onboarding}" "${3-onboarding}" || exit $?
printf 'Unset-or-empty default (%s): <%s>\n' "\${3:-onboarding}" "${3:-onboarding}" || exit $?
printf 'Set marker (%s): <%s>\n' "\${3+supplied}" "${3+supplied}" || exit $?
printf 'Nonempty marker (%s): <%s>\n' "\${3:+nonempty}" "${3:+nonempty}" || exit $?

exit 0
