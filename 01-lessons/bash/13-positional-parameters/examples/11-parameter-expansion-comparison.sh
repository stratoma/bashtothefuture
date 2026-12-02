#!/usr/bin/env bash
# Assert the behavior of required-value expansions in isolated child Bash processes.
# The single-quoted child-code arguments preserve parameter expansions for child Bash.
# shellcheck disable=SC2016

if [[ "$#" -ne 0 ]]; then
    printf 'Usage: %s\n' "$0" >&2 || exit $?
    exit 2
fi

if bash_path=$(command -v bash) && [[ -x "$bash_path" ]]; then
    :
else
    printf '%s\n' 'ERROR: Bash is unavailable for the required-value checks.' >&2 || exit 69
    exit 69
fi

for required_command in cmp mktemp rm; do
    if ! command -v "$required_command" >/dev/null 2>&1; then
        printf 'ERROR: required command not found: %s\n' "$required_command" >&2 || exit 69
        exit 69
    fi
done

temporary_dir=''
original_temporary_dir=''

# The EXIT trap invokes this cleanup handler indirectly.
# shellcheck disable=SC2329
cleanup_temporary_directory() {
    local original_status=$?
    local cleanup_status=0
    local cleanup_target=$temporary_dir

    trap - EXIT

    if [[ -z "$original_temporary_dir" ||
        "$temporary_dir" != "$original_temporary_dir" ||
        "$cleanup_target" != "$original_temporary_dir" ||
        "$original_temporary_dir" == / ||
        "$original_temporary_dir" == "$PWD" ||
        ! -d "$original_temporary_dir" ||
        -L "$original_temporary_dir" ]]; then
        printf '%s\n' 'ERROR: refusing unsafe diagnostics cleanup.' >&2 || cleanup_status=1
        cleanup_status=1
    elif rm -rf -- "$cleanup_target"; then
        temporary_dir=''
        original_temporary_dir=''
    else
        printf '%s\n' 'ERROR: could not remove the diagnostics directory.' >&2 || cleanup_status=1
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

if temporary_dir=$(mktemp -d); then
    :
else
    setup_status=$?
    printf '%s\n' 'ERROR: could not create the diagnostics directory.' >&2 || exit "$setup_status"
    exit "$setup_status"
fi
original_temporary_dir=$temporary_dir
trap cleanup_temporary_directory EXIT

if [[ -z "$temporary_dir" || ! -d "$temporary_dir" || -L "$temporary_dir" ||
    "$temporary_dir" == / || "$temporary_dir" == "$PWD" || ! -w "$temporary_dir" ]]; then
    printf '%s\n' 'ERROR: refusing an unsafe diagnostics directory.' >&2 || exit 1
    exit 1
fi

assert_child_behavior() {
    local label=$1
    local expected_mode=$2
    local expected_stdout=$3
    local diagnostic_marker=$4
    local child_code=$5
    local expected_status_kind
    local child_status
    local stdout_cmp_status
    local stderr_cmp_status
    local expected_diagnostic=''

    shift 5

    if [[ "$expected_mode" == failure ]]; then
        expected_status_kind='nonzero'
        printf -v expected_diagnostic '%s: line 1: 1: %s\n' "$label" "$diagnostic_marker"
    else
        expected_status_kind='zero'
    fi

    if ! printf '%s' "$expected_stdout" >"$temporary_dir/expected.stdout" ||
        ! printf '%s' "$expected_diagnostic" >"$temporary_dir/expected.stderr" ||
        ! : >"$temporary_dir/actual.stdout" ||
        ! : >"$temporary_dir/actual.stderr"; then
        printf 'ERROR: could not prepare assertions for %s.\n' "$label" >&2 || return 70
        return 70
    fi

    if LC_ALL=C BASH_ENV='' "$bash_path" --noprofile --norc -c "$child_code" \
        "$label" "$@" >"$temporary_dir/actual.stdout" 2>"$temporary_dir/actual.stderr"; then
        child_status=0
    else
        child_status=$?
    fi

    if [[ "$expected_status_kind" == nonzero && "$child_status" -eq 0 ]]; then
        printf 'FAIL: %s unexpectedly returned zero.\n' "$label" >&2 || return 74
        return 1
    fi
    if [[ "$expected_status_kind" == zero && "$child_status" -ne 0 ]]; then
        printf 'FAIL: %s returned unexpected status %s.\n' "$label" "$child_status" >&2 || return 74
        return 1
    fi

    if cmp -s "$temporary_dir/expected.stdout" "$temporary_dir/actual.stdout"; then
        :
    else
        stdout_cmp_status=$?
        if [[ "$stdout_cmp_status" -gt 1 ]]; then
            printf 'ERROR: stdout comparison failed for %s.\n' "$label" >&2 || return 70
            return 70
        fi
        printf 'FAIL: unexpected stdout for %s.\n' "$label" >&2 || return 74
        return 1
    fi

    if cmp -s "$temporary_dir/expected.stderr" "$temporary_dir/actual.stderr"; then
        :
    else
        stderr_cmp_status=$?
        if [[ "$stderr_cmp_status" -gt 1 ]]; then
            printf 'ERROR: stderr comparison failed for %s.\n' "$label" >&2 || return 70
            return 70
        fi
        printf 'FAIL: expected expansion diagnostic was not exact for %s.\n' "$label" >&2 || return 74
        return 1
    fi

    printf 'PASS: %s (status %s, expected %s, exact streams)\n' \
        "$label" "$child_status" "$expected_status_kind" || return 74
}

if assert_child_behavior \
    'lesson13-unset-only' failure '' 'LESSON13_UNSET_ONLY' \
    ': "${1?LESSON13_UNSET_ONLY}"'; then
    :
else
    test_status=$?
    exit "$test_status"
fi

if assert_child_behavior \
    'lesson13-unset-or-empty-unset' failure '' 'LESSON13_UNSET_OR_EMPTY_UNSET' \
    ': "${1:?LESSON13_UNSET_OR_EMPTY_UNSET}"'; then
    :
else
    test_status=$?
    exit "$test_status"
fi

if assert_child_behavior \
    'lesson13-unset-only-empty' success $'Value: <>\n' '' \
    'printf "Value: <%s>\\n" "${1?LESSON13_UNSET_ONLY_EMPTY}"' ''; then
    :
else
    test_status=$?
    exit "$test_status"
fi

if assert_child_behavior \
    'lesson13-unset-or-empty-empty' failure '' 'LESSON13_UNSET_OR_EMPTY_EMPTY' \
    ': "${1:?LESSON13_UNSET_OR_EMPTY_EMPTY}"' ''; then
    :
else
    test_status=$?
    exit "$test_status"
fi

if assert_child_behavior \
    'lesson13-populated' success $'Unset-only: <ready>\nUnset-or-empty: <ready>\n' '' \
    'printf "Unset-only: <%s>\\n" "${1?LESSON13_POPULATED_UNSET_ONLY}"; printf "Unset-or-empty: <%s>\\n" "${1:?LESSON13_POPULATED_UNSET_OR_EMPTY}"' \
    ready; then
    :
else
    test_status=$?
    exit "$test_status"
fi

exit 0
