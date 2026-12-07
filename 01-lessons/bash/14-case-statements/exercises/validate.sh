#!/usr/bin/env bash
# Purpose: Compare a student's fictional action selector against the contract.
exercise=03-exercises/session-02/account_action_selector.sh
setup_error() {
    printf 'HARNESS ERROR: %s\n' "$1" >&2 || :
    exit 70
}

shopt -u nocasematch || setup_error 'cannot disable nocasematch in harness'
for tool in cmp mktemp rm; do
    command -v "$tool" >/dev/null 2>&1 || setup_error "missing command: $tool"
done
[[ -f "$BASH" && -x "$BASH" ]] || setup_error 'current Bash executable is unavailable'
BASH_ENV='' "$BASH" -c ':' || setup_error 'cannot start a child Bash'
[[ -f "$exercise" && -r "$exercise" ]] || setup_error "student script missing or unreadable: $exercise (run from repository root)"
repo_dir=$(pwd -P) || setup_error 'cannot resolve repository directory'
exercise_path=$repo_dir/$exercise
tmp_root=$(CDPATH='' cd -P -- "${TMPDIR:-/tmp}" && pwd -P) || setup_error 'cannot resolve temporary directory'
tmp_prefix=${tmp_root%/}/lesson14.
test_dir=$(mktemp -d "${tmp_prefix}XXXXXXXX") || setup_error 'cannot create temporary directory'
if [[ -z "$test_dir" || ! -d "$test_dir" || -L "$test_dir" ||
      "$test_dir" == / || "$test_dir" == "$tmp_root" || "$test_dir" == "$repo_dir" ]]; then
    setup_error 'unsafe temporary directory; refusing to enter or remove it'
fi
case "$test_dir" in
    "$tmp_prefix"????????) ;;
    *) setup_error 'unexpected temporary directory path; refusing to enter or remove it' ;;
esac
tmp_suffix=${test_dir#"$tmp_prefix"}
case "$tmp_suffix" in
    *[!a-zA-Z0-9]*) setup_error 'unexpected temporary directory name; refusing to enter or remove it' ;;
esac
original_dir=$test_dir

cleanup() {
    local original_status=$? cleanup_status=0
    trap - EXIT
    if [[ -z "$original_dir" || "$test_dir" != "$original_dir" ||
          "$original_dir" == / || "$original_dir" == "$tmp_root" ||
          "$original_dir" == "$repo_dir" ||
          ! -d "$original_dir" || -L "$original_dir" ]]; then
        printf '%s\n' 'HARNESS ERROR: unsafe cleanup target; refusing cleanup.' >&2 || :
        cleanup_status=70
    else
        case "$original_dir" in
            "$tmp_prefix"????????)
                if ! rm -rf -- "$original_dir"; then
                    printf '%s\n' 'HARNESS ERROR: temporary-directory cleanup failed.' >&2 || :
                    cleanup_status=70
                fi
                ;;
            *)
                printf '%s\n' 'HARNESS ERROR: unexpected cleanup path; refusing cleanup.' >&2 || :
                cleanup_status=70
                ;;
        esac
    fi
    if (( original_status != 0 )); then
        exit "$original_status"
    fi
    exit "$cleanup_status"
}
trap cleanup EXIT
cd -- "$test_dir" || setup_error 'cannot enter temporary directory'

count=0
failures=0
run_mode=normal
compare_file() {
    local result
    if cmp -s "$1" "$2"; then
        return 0
    else
        result=$?
        (( result == 1 )) && return 1
        setup_error "comparison failed: $1 and $2"
    fi
}

run_student() {
    local stream_mode=$1 actual_status
    shift
    [[ -f "$exercise_path" && -r "$exercise_path" ]] || setup_error 'student script became missing or unreadable'
    [[ -f "$BASH" && -x "$BASH" ]] || setup_error 'current Bash executable became unavailable'
    if [[ "$run_mode" == inherited ]]; then
        BASH_ENV="$test_dir/enable-nocasematch" "$BASH" -c 'shopt -q nocasematch' ||
            setup_error 'cannot enable nocasematch in child Bash'
    fi
    if (
        exec 3>"$test_dir/out" 4>"$test_dir/err" 5>"$test_dir/status" || exit 70
        BASH_ENV=''
        export BASH_ENV || exit 70
        if [[ "$run_mode" == inherited ]]; then
            shopt -s nocasematch || exit 70
            export BASHOPTS || exit 70
            BASH_ENV=$test_dir/enable-nocasematch
        fi
        case "$stream_mode" in
            normal)
                if "$BASH" "$exercise_path" "$@" >&3 2>&4 3>&- 4>&- 5>&-; then actual_status=0; else actual_status=$?; fi
                ;;
            closed_stdout)
                if "$BASH" "$exercise_path" "$@" 1>&- 2>&4 3>&- 4>&- 5>&-; then actual_status=0; else actual_status=$?; fi
                ;;
            closed_stderr)
                if "$BASH" "$exercise_path" "$@" >&3 2>&- 3>&- 4>&- 5>&-; then actual_status=0; else actual_status=$?; fi
                ;;
            *) exit 70 ;;
        esac
        printf '%s\n' "$actual_status" >&5 || exit 70
    ); then
        :
    else
        setup_error 'could not set up capture descriptors or record child status'
    fi
    IFS= read -r actual_status <"$test_dir/status" || setup_error 'cannot read child status'
    case "$actual_status" in
        ''|*[!0-9]*) setup_error 'invalid child status capture' ;;
    esac
    student_status=$actual_status
}

marker_created() {
    if [[ -e "$test_dir/marker" || -L "$test_dir/marker" ]]; then
        rm -f -- "$test_dir/marker" || setup_error 'cannot remove marker'
        return 0
    fi
    return 1
}

run_case() {
    local label=$1 expected_status=$2 output_mismatch=0
    shift 2
    count=$((count + 1))
    run_student normal "$@"
    compare_file "$test_dir/expected-out" "$test_dir/out" || output_mismatch=1
    compare_file "$test_dir/expected-err" "$test_dir/err" || output_mismatch=1
    if marker_created; then
        printf 'FAIL %s: input was executed (marker created)\n' "$label" || exit 70
        failures=$((failures + 1))
    elif [[ "$student_status" -ne "$expected_status" || "$output_mismatch" -ne 0 ]]; then
        printf 'FAIL %s: expected status %s, got %s or output differs\n' \
            "$label" "$expected_status" "$student_status" || exit 70
        failures=$((failures + 1))
    else
        printf 'PASS %s\n' "$label" || exit 70
    fi
}

valid() {
    local label=$1 action=$2 username=$3
    printf 'Account action: VALID\nAction: %s\nUsername: %s\nExecution mode: SIMULATION\n' \
        "$action" "$username" >"$test_dir/expected-out" || setup_error 'cannot write expected stdout'
    : >"$test_dir/expected-err" || setup_error 'cannot write expected stderr'
    run_case "$label" 0 "$action" "$username"
}

invalid() {
    local label=$1 action=$2 username=$3 action_bad=$4 user_bad=$5
    : >"$test_dir/expected-out" || setup_error 'cannot write expected stdout'
    : >"$test_dir/expected-err" || setup_error 'cannot write expected stderr'
    if [[ "$action_bad" == yes ]]; then
        printf '%s\n' 'ERROR: action must be lock, unlock, expire, archive, or report.' >>"$test_dir/expected-err" || setup_error 'cannot write diagnostic fixture'
    fi
    if [[ "$user_bad" == yes ]]; then
        printf '%s\n' 'ERROR: username must not be empty.' >>"$test_dir/expected-err" || setup_error 'cannot write diagnostic fixture'
    fi
    run_case "$label" 1 "$action" "$username"
}

bad_count() {
    local label=$1
    shift
    : >"$test_dir/expected-out" || setup_error 'cannot write expected stdout'
    printf '%s\n' 'ERROR: expected exactly two arguments.' \
        'Usage: account_action_selector.sh ACTION USERNAME' >"$test_dir/expected-err" || setup_error 'cannot write diagnostic fixture'
    run_case "$label" 2 "$@"
}

valid '01 lock' lock jsmith
valid '02 unlock' unlock jsmith
valid '03 expire' expire jsmith
valid '04 archive' archive jsmith
valid '05 report' report jsmith
valid '06 username spaces' lock 'Jane Smith'
valid '07 username spaces only' report '   '
valid '08 username tab only' report $'\t'
valid '09 leading hyphen username' lock '-operator'
valid '10 wildcard username' lock '*?[abc]'
valid '11 quoted username' lock "O'Brien \"Q\""
valid '12 backslash username' lock 'team\user'
# These inputs must remain literal; expanding them would invalidate the tests.
# shellcheck disable=SC2016
valid '13 dollar username' lock '$HOME'
valid '14 embedded newline username' lock $'first\nsecond'
valid '15 trailing newline username' lock $'first\n'
# shellcheck disable=SC2016
valid '16 substitution-looking username' lock '$(printf injected > marker)'
valid '17 semicolon username' report 'a; printf injected > marker'
valid '18 empty-looking username' report '""'
valid '19 newline only username' unlock $'\n'
valid '20 literal percent username' expire '%s%n'
# shellcheck disable=SC2016
valid '21 backtick username' archive '`printf injected > marker`'
invalid '22 empty action' '' jsmith yes no
invalid '23 unsupported action' delete jsmith yes no
invalid '24 uppercase action' LOCK jsmith yes no
invalid '25 mixed-case action' Lock jsmith yes no
invalid '26 spaces action' '   ' jsmith yes no
invalid '27 tab action' $'\t' jsmith yes no
invalid '28 leading hyphen action' -lock jsmith yes no
invalid '29 star action' '*' jsmith yes no
invalid '30 question action' '?' jsmith yes no
invalid '31 class action' '[lr]*' jsmith yes no
invalid '32 quote action' '"lock"' jsmith yes no
invalid '33 backslash action' 'lo\ck' jsmith yes no
# shellcheck disable=SC2016
invalid '34 dollar action' '$action' jsmith yes no
invalid '35 newline action' $'lock\n' jsmith yes no
# shellcheck disable=SC2016
invalid '36 substitution-looking action' '$(printf injected > marker)' jsmith yes no
invalid '37 empty username' lock '' no yes
invalid '38 both empty' '' '' yes yes
invalid '39 both invalid ordered' DELETE '' yes yes
invalid '40 leading space action' ' lock' jsmith yes no
invalid '41 trailing space action' 'lock ' jsmith yes no
bad_count '42 no arguments'
bad_count '43 one action' lock
bad_count '44 one empty argument' ''
bad_count '45 three arguments' lock jsmith extra
bad_count '46 count precedence over invalid fields' '' '' extra
bad_count '47 four arguments' lock jsmith extra extra

closed_stream_case() {
    local label=$1 stream_mode=$2 output_mismatch=0
    shift 2
    count=$((count + 1))
    run_student "$stream_mode" "$@"
    if [[ "$stream_mode" == closed_stderr ]]; then
        : >"$test_dir/expected-out" || setup_error 'cannot write expected stdout'
        compare_file "$test_dir/expected-out" "$test_dir/out" || output_mismatch=1
    fi
    if marker_created; then
        printf 'FAIL %s: input was executed (marker created)\n' "$label" || exit 70
        failures=$((failures + 1))
    elif [[ "$student_status" -eq 0 || "$output_mismatch" -ne 0 ]]; then
        printf 'FAIL %s: expected nonzero status and no unexpected stdout\n' "$label" || exit 70
        failures=$((failures + 1))
    else
        printf 'PASS %s\n' "$label" || exit 70
    fi
}

closed_stream_case '48 closed stdout' closed_stdout lock jsmith
closed_stream_case '49 closed stderr with invalid fields' closed_stderr invalid ''
closed_stream_case '50 closed stderr with invalid count' closed_stderr

printf '%s\n' 'shopt -s nocasematch || exit 70' >"$test_dir/enable-nocasematch" ||
    setup_error 'cannot write child Bash startup fixture'
run_mode=inherited
valid '51 inherited nocasematch lock' lock jsmith
valid '52 inherited nocasematch unlock' unlock jsmith
valid '53 inherited nocasematch expire' expire jsmith
valid '54 inherited nocasematch archive' archive jsmith
valid '55 inherited nocasematch report' report jsmith
invalid '56 inherited nocasematch uppercase' LOCK jsmith yes no
invalid '57 inherited nocasematch mixed case' Lock jsmith yes no

printf 'Runtime cases: %s; failures: %s\n' "$count" "$failures" || exit 70
(( failures == 0 )) || exit 1
