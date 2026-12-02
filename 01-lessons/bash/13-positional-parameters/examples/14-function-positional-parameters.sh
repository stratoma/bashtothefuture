#!/usr/bin/env bash
# Show a function's independent positional parameters and restored script arguments.

print_script_arguments() {
    printf 'Script argument count: %s\n' "$#" || return $?
    if [[ "$#" -eq 0 ]]; then
        printf '%s\n' '  (no script arguments)' || return $?
    else
        printf '  Script argument: <%s>\n' "$@" || return $?
    fi
}

inspect_function_arguments() {
    # Keep the expansion notation literal in this explanatory output label.
    # shellcheck disable=SC2016
    printf 'Function name (${FUNCNAME[0]}): %s\n' \
        "${FUNCNAME[0]-<not available>}" || return $?
    printf 'Function sees %s unchanged: <%s>\n' "\$0" "$0" || return $?
    printf 'Function argument count: %s\n' "$#" || return $?
    if [[ "$#" -eq 0 ]]; then
        printf '%s\n' '  (no function arguments)' || return $?
    else
        printf '  Function argument: <%s>\n' "$@" || return $?
    fi
}

original_script_count=$#
printf 'Script invocation before function call: <%s>\n' "$0" || exit $?
printf 'Original script arguments before function call:\n' || exit $?
print_script_arguments "$@" || exit $?

if inspect_function_arguments 'training-user' 'Platform Ops' ''; then
    :
else
    function_status=$?
    printf 'ERROR: function demonstration failed with status %s.\n' \
        "$function_status" >&2 || exit $?
    exit "$function_status"
fi

if [[ "$#" -ne "$original_script_count" ]]; then
    printf '%s\n' 'ERROR: function call changed the script-level argument count.' >&2 || exit $?
    exit 70
fi
printf 'Restored script arguments after function call:\n' || exit $?
print_script_arguments "$@" || exit $?
printf 'Script invocation after function call: <%s>\n' "$0" || exit $?
exit 0
