#!/usr/bin/env bash
# Show that quoted "$@" forwards every argument as a separate value.

show_arguments() {
    if [[ "$#" -eq 0 ]]; then
        printf '%s\n' 'No arguments to display.' || return $?
        return 0
    fi

    printf 'Argument count in function: %s\n' "$#" || return $?
    printf 'Preserved argument: <%s>\n' "$@" || return $?
}

if show_arguments "$@"; then
    exit 0
else
    function_status=$?
fi

printf 'ERROR: argument display failed with status %s.\n' "$function_status" >&2 || exit $?
exit "$function_status"
