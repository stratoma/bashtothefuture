#!/usr/bin/env bash
# Report whether this invocation received zero, one, or multiple arguments.

if [[ "$#" -eq 0 ]]; then
    printf '%s\n' 'Argument count ($#): 0' || exit $?
    printf '%s\n' 'No arguments were supplied.' || exit $?
elif [[ "$#" -eq 1 ]]; then
    printf '%s\n' 'Argument count ($#): 1' || exit $?
    printf '%s\n' 'One argument was supplied.' || exit $?
else
    printf 'Argument count ($#): %s\n' "$#" || exit $?
    printf '%s\n' 'Multiple arguments were supplied.' || exit $?
fi

exit 0
