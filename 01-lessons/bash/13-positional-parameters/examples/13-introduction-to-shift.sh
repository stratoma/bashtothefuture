#!/usr/bin/env bash
# Demonstrate guarded shifts while preserving script-level positional parameters.

print_script_arguments() {
    printf 'Script argument count: %s\n' "$#" || return $?
    if [[ "$#" -eq 0 ]]; then
        printf '%s\n' '  (no script arguments)' || return $?
    else
        printf '  Script argument: <%s>\n' "$@" || return $?
    fi
}

demonstrate_shift() {
    local mode=$1
    local control_count=$#
    local shift_status
    local argument_count

    if shift 1; then
        :
    else
        shift_status=$?
        printf 'ERROR: could not remove the shift mode argument (status %s).\n' \
            "$shift_status" >&2 || return 74
        return 70
    fi

    argument_count=$#
    printf 'Function mode: %s; data argument count: %s\n' "$mode" "$argument_count" || return 74

    if [[ "$mode" == 'shift 2' && "$argument_count" -lt 2 ]]; then
        if printf 'EXPECTED REFUSAL: shift 2 needs two data arguments; received %s.\n' \
            "$argument_count" >&2; then
            return 2
        else
            return 74
        fi
    fi

    if [[ "$mode" == 'bare shift' ]]; then
        if shift; then
            :
        else
            shift_status=$?
            printf 'ERROR: bare shift unexpectedly failed with status %s.\n' \
                "$shift_status" >&2 || return 74
            return 70
        fi
    elif [[ "$mode" == 'shift 1' ]]; then
        if shift 1; then
            :
        else
            shift_status=$?
            printf 'ERROR: shift 1 unexpectedly failed with status %s.\n' \
                "$shift_status" >&2 || return 74
            return 70
        fi
    elif [[ "$mode" == 'shift 2' ]]; then
        if shift 2; then
            :
        else
            shift_status=$?
            printf 'ERROR: shift 2 failed after its count precheck (status %s).\n' \
                "$shift_status" >&2 || return 74
            return 70
        fi
    else
        printf 'ERROR: unknown shift demonstration mode <%s>.\n' "$mode" >&2 || return 74
        return 64
    fi

    printf 'Function sees %s unchanged: <%s>\n' "\$0" "$0" || return 74
    printf 'Function data count after %s: %s\n' "$mode" "$#" || return 74
    if [[ "$#" -eq 0 ]]; then
        printf '%s\n' '  (no function arguments remain)' || return 74
    else
        printf '  Remaining function argument: <%s>\n' "$@" || return 74
    fi

    if [[ "$control_count" -ne $((argument_count + 1)) ]]; then
        printf '%s\n' 'ERROR: internal shift-control accounting did not match.' >&2 || return 74
        return 70
    fi
}

if [[ "$#" -eq 0 ]]; then
    printf '%s\n' 'ERROR: provide at least one argument to demonstrate shift.' >&2 || exit $?
    printf 'Usage: %s ARG1 [ARG2 ...]\n' "$0" >&2 || exit $?
    exit 2
fi

original_script_count=$#
printf 'Script invocation before function calls: <%s>\n' "$0" || exit $?
print_script_arguments "$@" || exit $?

if demonstrate_shift 'bare shift' "$@"; then
    :
else
    demonstration_status=$?
    printf 'ERROR: bare-shift demonstration failed with status %s.\n' \
        "$demonstration_status" >&2 || exit $?
    exit "$demonstration_status"
fi

if demonstrate_shift 'shift 1' "$@"; then
    :
else
    demonstration_status=$?
    printf 'ERROR: shift-1 demonstration failed with status %s.\n' \
        "$demonstration_status" >&2 || exit $?
    exit "$demonstration_status"
fi

if demonstrate_shift 'shift 2' "$@"; then
    :
else
    shift_two_status=$?
    if [[ "$#" -lt 2 && "$shift_two_status" -eq 2 ]]; then
        printf 'Caller confirmed expected shift-2 refusal for %s script argument(s).\n' \
            "$#" || exit $?
    else
        printf 'ERROR: shift 2 had an unexpected failure context (arguments=%s, status=%s).\n' \
            "$#" "$shift_two_status" >&2 || exit $?
        exit "$shift_two_status"
    fi
fi

if [[ "$#" -ne "$original_script_count" ]]; then
    printf '%s\n' 'ERROR: a function changed the script-level argument count.' >&2 || exit $?
    exit 70
fi
printf 'Script invocation after function calls: <%s>\n' "$0" || exit $?
print_script_arguments "$@" || exit $?
exit 0
