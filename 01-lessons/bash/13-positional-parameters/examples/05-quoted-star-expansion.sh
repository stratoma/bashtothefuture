#!/usr/bin/env bash
# Demonstrate quoted "$*" joining for empty, single, and multiple arguments.

show_joining() {
    local scenario=$1

    if shift 1; then
        :
    else
        shift_status=$?
        printf 'ERROR: could not separate the scenario label (status %s).\n' \
            "$shift_status" >&2 || return 74
        return "$shift_status"
    fi

    printf '%s: argument count: %s\n' "$scenario" "$#" || return $?

    (
        unset IFS
        printf '%s: unset IFS, quoted "$*": <%s>\n' "$scenario" "$*" || exit $?
    ) || return $?

    (
        IFS=''
        printf '%s: empty IFS, quoted "$*": <%s>\n' "$scenario" "$*" || exit $?
    ) || return $?

    local IFS=':;'
    printf '%s: custom IFS, quoted "$*": <%s>\n' "$scenario" "$*" || return $?
}

run_scenario() {
    local scenario=$1
    local before_ifs_state=${IFS+x}
    local before_ifs_value=${IFS-}
    local function_status

    if shift 1; then
        :
    else
        function_status=$?
        printf 'ERROR: could not separate the scenario label (status %s).\n' \
            "$function_status" >&2 || return 74
        return "$function_status"
    fi

    if show_joining "$scenario" "$@"; then
        :
    else
        return $?
    fi

    if [[ "${IFS+x}" != "$before_ifs_state" || "${IFS-}" != "$before_ifs_value" ]]; then
        printf 'ERROR: caller IFS changed during scenario <%s>.\n' "$scenario" >&2 || return 74
        return 1
    fi
    printf '%s: caller IFS remains unchanged.\n' "$scenario" || return $?
}

if run_scenario 'Zero arguments'; then
    :
else
    status=$?
    printf 'ERROR: zero-argument demonstration failed with status %s.\n' "$status" >&2 || exit $?
    exit "$status"
fi

if run_scenario 'One explicitly empty argument' ''; then
    :
else
    status=$?
    printf 'ERROR: empty-argument demonstration failed with status %s.\n' "$status" >&2 || exit $?
    exit "$status"
fi

if run_scenario 'Multiple arguments' alpha beta gamma; then
    :
else
    status=$?
    printf 'ERROR: multiple-argument demonstration failed with status %s.\n' "$status" >&2 || exit $?
    exit "$status"
fi

if run_scenario 'Arguments containing spaces' 'team blue' 'two words'; then
    :
else
    status=$?
    printf 'ERROR: spaced-argument demonstration failed with status %s.\n' "$status" >&2 || exit $?
    exit "$status"
fi

exit 0
