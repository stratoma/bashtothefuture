#!/usr/bin/env bash
# Safely demonstrate word splitting and pathname expansion in a private fixture.

fixture_dir=''
original_fixture_dir=''

# The EXIT trap invokes this cleanup handler indirectly.
# shellcheck disable=SC2329
cleanup_fixture() {
    local original_status=$?
    local cleanup_status=0
    local cleanup_target=$fixture_dir

    trap - EXIT

    if [[ -z "$original_fixture_dir" ||
        "$fixture_dir" != "$original_fixture_dir" ||
        "$cleanup_target" != "$original_fixture_dir" ||
        "$original_fixture_dir" == / ||
        "$original_fixture_dir" == "$PWD" ||
        ! -d "$original_fixture_dir" ||
        -L "$original_fixture_dir" ]]; then
        printf '%s\n' 'ERROR: refusing unsafe fixture cleanup.' >&2 || cleanup_status=1
        cleanup_status=1
    elif rm -rf -- "$cleanup_target"; then
        fixture_dir=''
        original_fixture_dir=''
    else
        printf '%s\n' 'ERROR: could not remove the argument-expansion fixture.' >&2 || cleanup_status=1
        cleanup_status=1
    fi

    if [[ "$original_status" -ne 0 ]]; then
        exit "$original_status"
    fi
    if [[ "$cleanup_status" -ne 0 ]]; then
        exit 1
    fi
    exit 0
}

if [[ "$#" -ne 0 ]]; then
    printf 'Usage: %s\n' "$0" >&2 || exit $?
    exit 2
fi

if fixture_dir=$(mktemp -d); then
    :
else
    temporary_status=$?
    printf '%s\n' 'ERROR: could not create the argument-expansion fixture.' >&2 || exit "$temporary_status"
    exit "$temporary_status"
fi

original_fixture_dir=$fixture_dir
trap cleanup_fixture EXIT

if [[ -z "$fixture_dir" || ! -d "$fixture_dir" || -L "$fixture_dir" ||
    "$fixture_dir" == / || "$fixture_dir" == "$PWD" || ! -w "$fixture_dir" ]]; then
    printf '%s\n' 'ERROR: refusing an unsafe or unwritable fixture directory.' >&2 || exit $?
    exit 1
fi

if ! printf '%s\n' 'fictional alpha fixture' >"$fixture_dir/alpha.log" ||
    ! printf '%s\n' 'fictional beta fixture' >"$fixture_dir/beta.log"; then
    printf '%s\n' 'ERROR: could not create controlled glob fixtures.' >&2 || exit $?
    exit 1
fi

describe_arguments() {
    local description=$1

    if shift 1; then
        :
    else
        shift_status=$?
        printf 'ERROR: could not separate argument description (status %s).\n' \
            "$shift_status" >&2 || return 74
        return "$shift_status"
    fi

    printf '%s: count after expansion: %s\n' "$description" "$#" || return $?
    if [[ "$#" -eq 0 ]]; then
        printf '%s\n' '  (no arguments remain)' || return $?
    else
        printf '  <%s>\n' "$@" || return $?
    fi
}

demonstrate_expansions() {
    (
        local IFS=$' \t\n'
        local scenario_status=0

        cd "$fixture_dir" || exit $?
        set -- 'team blue' '*.log' ''

        GLOBIGNORE=''
        shopt -u failglob nocaseglob dotglob globstar extglob
        shopt -s nullglob
        set +f

        printf 'Original argument count: %s\n' "$#" || exit $?
        describe_arguments 'Original quoted "$@" arguments' "$@" || exit $?

        printf 'Argument count before unquoted $@ expansion: %s\n' "$#" || exit $?
        # Intentionally unquoted to demonstrate splitting and pathname expansion.
        # shellcheck disable=SC2068
        describe_arguments 'Unquoted $@' $@ || scenario_status=$?
        if [[ "$scenario_status" -ne 0 ]]; then
            exit "$scenario_status"
        fi

        printf 'Original parameter count after unquoted $@ expansion: %s\n' "$#" || exit $?
        # Intentionally unquoted to demonstrate splitting and pathname expansion.
        # shellcheck disable=SC2048,SC2086
        describe_arguments 'Unquoted $*' $* || scenario_status=$?
        if [[ "$scenario_status" -ne 0 ]]; then
            exit "$scenario_status"
        fi
        printf 'Original parameter count after unquoted $* expansion: %s\n' "$#" || exit $?
    )
}

if demonstrate_expansions; then
    exit 0
else
    demonstration_status=$?
fi

printf 'ERROR: expansion demonstration failed with status %s.\n' \
    "$demonstration_status" >&2 || exit $?
exit "$demonstration_status"
