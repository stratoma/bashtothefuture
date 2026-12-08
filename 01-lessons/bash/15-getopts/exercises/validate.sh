#!/usr/bin/env bash
# Purpose: Compare a student's getopts validator with its documented contract.
exercise=03-exercises/session-02/account_option_validator.sh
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
[[ -f "$exercise" && -r "$exercise" ]] ||
    setup_error "student script missing or unreadable: $exercise (run from repository root)"
repo_dir=$(pwd -P) || setup_error 'cannot resolve repository directory'
exercise_path=$repo_dir/$exercise
tmp_root=$(CDPATH='' cd -P -- "${TMPDIR:-/tmp}" && pwd -P) ||
    setup_error 'cannot resolve temporary directory'
tmp_prefix=${tmp_root%/}/lesson15.
test_dir=$(mktemp -d "${tmp_prefix}XXXXXXXX") ||
    setup_error 'cannot create temporary directory'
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
          "$original_dir" == "$repo_dir" || ! -d "$original_dir" || -L "$original_dir" ]]; then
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
    [[ -f "$exercise_path" && -r "$exercise_path" ]] ||
        setup_error 'student script became missing or unreadable'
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
    IFS= read -r actual_status <"$test_dir/status" ||
        setup_error 'cannot read child status'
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
    local label=$1 expected_status=$2 expected_stdout=$3 expected_stderr=$4
    local output_mismatch=0
    shift 4
    count=$((count + 1))
    printf '%s' "$expected_stdout" >"$test_dir/expected-out" ||
        setup_error 'cannot write expected stdout'
    printf '%s' "$expected_stderr" >"$test_dir/expected-err" ||
        setup_error 'cannot write expected stderr'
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

success_output() {
    local username=$1 action=$2 verbose=$3
    printf 'Account request: VALID\nUsername: %s\nAction: %s\nVerbose mode: %s\nExecution mode: SIMULATION\n' \
        "$username" "$action" "$verbose"
}

valid() {
    local label=$1 username=$2 action=$3 verbose=$4 expected
    shift 4
    if expected=$(success_output "$username" "$action" "$verbose"); then
        :
    else
        setup_error 'cannot generate expected success output'
    fi
    expected+=$'\n'
    run_case "$label" 0 "$expected" '' "$@"
}

invalid() {
    local label=$1 expected_status=$2 diagnostics=''
    shift 2
    while (($#)) && [[ "$1" == ERROR:* ]]; do
        diagnostics+="$1"$'\n'
        shift
    done
    run_case "$label" "$expected_status" '' "$diagnostics" "$@"
}

usage='Usage: account_option_validator.sh -u USERNAME -a ACTION [-v]
       account_option_validator.sh -h
'
invalid '01 unsupported option' 2 'ERROR: unsupported option: -x' -x
invalid '02 missing -u argument' 2 'ERROR: option -u requires an argument.' -u
invalid '03 missing -a argument' 2 'ERROR: option -a requires an argument.' -a
invalid '04 repeated -u' 2 'ERROR: option -u must not be repeated.' -u one -u two
invalid '05 repeated -a' 2 'ERROR: option -a must not be repeated.' -a lock -a report
invalid '06 unsupported before missing required' 2 \
    'ERROR: unsupported option: -x' -x -u one -a lock
invalid '07 parser error precedes invalid action' 2 'ERROR: option -u requires an argument.' -a Delete -u
invalid '08 duplicate before missing required options' 2 \
    'ERROR: option -u must not be repeated.' -u one -u two
invalid '09 unsupported long option' 2 'ERROR: unsupported option: --' --long
invalid '10 unexpected positional before missing options' 2 \
    'ERROR: unexpected positional arguments.' stray
invalid '11 no arguments reports both required options' 2 \
    'ERROR: option -u is required.' 'ERROR: option -a is required.'
invalid '12 only username reports action required' 2 \
    'ERROR: option -a is required.' -u jsmith
invalid '13 only action reports username required' 2 \
    'ERROR: option -u is required.' -a lock
invalid '14 empty username' 1 \
    'ERROR: username must not be empty.' -u '' -a lock
invalid '15 empty action' 1 \
    'ERROR: action must be lock, unlock, expire, archive, or report.' -u jsmith -a ''
invalid '16 uppercase action' 1 \
    'ERROR: action must be lock, unlock, expire, archive, or report.' -u jsmith -a LOCK
invalid '17 mixed case action' 1 \
    'ERROR: action must be lock, unlock, expire, archive, or report.' -u jsmith -a Lock
invalid '18 extra positional' 2 \
    'ERROR: unexpected positional arguments.' -u jsmith -a lock extra
invalid '19 end marker with positional' 2 \
    'ERROR: unexpected positional arguments.' -u jsmith -a lock -- extra
invalid '20 action before -- then extra' 2 \
    'ERROR: unexpected positional arguments.' -- -u jsmith -a lock
invalid '21 help combined with verbose' 2 'ERROR: -h must be used alone.' -h -v
invalid '22 help combined short options' 2 'ERROR: -h must be used alone.' -hv
invalid '23 help with positional' 2 'ERROR: -h must be used alone.' -h extra
invalid '24 help with parsed values' 2 'ERROR: -h must be used alone.' -h -u jsmith
invalid '25 help plus end marker argument' 2 'ERROR: -h must be used alone.' -h -- extra
invalid '26 empty username despite verbose' 1 \
    'ERROR: username must not be empty.' -v -u '' -a report
invalid '27 invalid action and username precedence' 1 \
    'ERROR: username must not be empty.' \
    'ERROR: action must be lock, unlock, expire, archive, or report.' -u '' -a Delete
invalid '28 repeated user before action validation' 2 \
    'ERROR: option -u must not be repeated.' -u first -u second -a Delete
invalid '29 whitespace-only action' 1 \
    'ERROR: action must be lock, unlock, expire, archive, or report.' -u jsmith -a '   '
invalid '30 option-looking missing value token is consumed' 2 \
    'ERROR: option -a is required.' -u -x
invalid '31 option-looking action is an invalid value' 1 \
    'ERROR: action must be lock, unlock, expire, archive, or report.' -u jsmith -a -v
invalid '32 option-looking username value consumes -a' 2 \
    'ERROR: unexpected positional arguments.' -u -a lock
invalid '33 missing action precedes empty username validation' 2 \
    'ERROR: option -a is required.' -u ''
invalid '34 parser error precedes invalid help' 2 \
    'ERROR: unsupported option: -x' -h -x

valid '35 lock' jsmith lock OFF -u jsmith -a lock
valid '36 unlock' jsmith unlock OFF -u jsmith -a unlock
valid '37 expire' jsmith expire OFF -u jsmith -a expire
valid '38 archive' jsmith archive OFF -u jsmith -a archive
valid '39 report' jsmith report OFF -u jsmith -a report
valid '40 verbose on' jsmith lock ON -u jsmith -a lock -v
valid '41 verbose off' jsmith report OFF -u jsmith -a report
valid '42 alternate order' jsmith expire ON -a expire -v -u jsmith
valid '43 combined flags' jsmith report ON -u jsmith -a report -vvv
valid '44 combined options with value' jsmith lock ON -vujsmith -alock
valid '45 attached username and action values' jsmith unlock OFF -ujsmith -aunlock
valid '46 value attached after combined flag' jsmith archive ON -vujsmith -aarchive
valid '47 username with spaces' 'Jane Smith' report OFF -u 'Jane Smith' -a report
valid '48 whitespace username' '   ' report OFF -u '   ' -a report
valid '49 leading hyphen username' -operator lock OFF -u -operator -a lock
valid '50 username quotes and backslash' "O'Brien \"Q\" \\staff" archive OFF -u "O'Brien \"Q\" \\staff" -a archive
# These values must remain literal; expanding them would invalidate the tests.
# shellcheck disable=SC2016
valid '51 username dollar and glob characters' '$HOME *?[abc]' report OFF -u '$HOME *?[abc]' -a report
valid '52 username newline' $'first\nsecond' lock OFF -u $'first\nsecond' -a lock
# shellcheck disable=SC2016
valid '53 username substitution-looking literal' '$(printf injected > marker)' report OFF -u '$(printf injected > marker)' -a report
# shellcheck disable=SC2016
valid '54 username backtick literal' '`printf injected > marker`' lock OFF -u '`printf injected > marker`' -a lock
valid '55 username percent format literal' '%s%n' expire OFF -u '%s%n' -a expire
valid '56 attached equals value preserved' '=jsmith' lock OFF -u=jsmith -a lock
valid '57 end marker without operands' jsmith lock OFF -u jsmith -a lock --
run_case '58 standalone help' 0 "$usage" '' -h
valid '59 repeated verbose combined' jsmith report ON -u jsmith -a report -vvv

printf '%s\n' 'shopt -s nocasematch || exit 70' >"$test_dir/enable-nocasematch" ||
    setup_error 'cannot write nocasematch startup fixture'
run_mode=inherited
valid '60 inherited nocasematch lowercase lock' jsmith lock OFF -u jsmith -a lock
valid '61 inherited nocasematch lowercase unlock' jsmith unlock OFF -u jsmith -a unlock
valid '62 inherited nocasematch lowercase expire' jsmith expire OFF -u jsmith -a expire
valid '63 inherited nocasematch lowercase archive' jsmith archive OFF -u jsmith -a archive
valid '64 inherited nocasematch lowercase report' jsmith report OFF -u jsmith -a report
invalid '65 inherited nocasematch uppercase action' 1 \
    'ERROR: action must be lock, unlock, expire, archive, or report.' -u jsmith -a LOCK
invalid '66 inherited nocasematch mixed case action' 1 \
    'ERROR: action must be lock, unlock, expire, archive, or report.' -u jsmith -a Lock
run_mode=normal

closed_stream_case() {
    local label=$1 stream_mode=$2
    local stdout_mismatch=0
    shift 2
    count=$((count + 1))
    : >"$test_dir/expected-out" || setup_error 'cannot write closed-stream stdout fixture'
    run_student "$stream_mode" "$@"
    compare_file "$test_dir/expected-out" "$test_dir/out" || stdout_mismatch=1
    if marker_created; then
        printf 'FAIL %s: input was executed (marker created)\n' "$label" || exit 70
        failures=$((failures + 1))
    elif [[ "$student_status" -eq 0 || "$stdout_mismatch" -ne 0 ]]; then
        printf 'FAIL %s: expected nonzero status and empty stdout; got status %s\n' \
            "$label" "$student_status" || exit 70
        failures=$((failures + 1))
    else
        printf 'PASS %s\n' "$label" || exit 70
    fi
}
closed_stream_case '67 closed stdout' closed_stdout -u jsmith -a lock
closed_stream_case '68 closed stderr with invalid action' closed_stderr -u jsmith -a invalid
closed_stream_case '69 closed stderr with missing option' closed_stderr -u
closed_stream_case '70 closed stderr with unsupported option' closed_stderr -x
invalid '71 help followed by end marker' 2 'ERROR: -h must be used alone.' -h --
invalid '72 repeated help option' 2 'ERROR: -h must be used alone.' -h -h
invalid '73 unsupported uppercase -U' 2 'ERROR: unsupported option: -U' -U
invalid '74 unsupported uppercase -A' 2 'ERROR: unsupported option: -A' -A
invalid '75 unsupported uppercase -V' 2 'ERROR: unsupported option: -V' -V
invalid '76 unsupported uppercase -H' 2 'ERROR: unsupported option: -H' -H
invalid '77 standalone hyphen is positional' 2 \
    'ERROR: unexpected positional arguments.' -
invalid '78 options after first positional' 2 \
    'ERROR: unexpected positional arguments.' -u jsmith stray -a lock
valid '79 username with trailing newline' $'jsmith\n' lock OFF -u $'jsmith\n' -a lock
valid '80 newline-only username' $'\n' lock OFF -u $'\n' -a lock
valid '81 username with tab' $'js\tmith' lock OFF -u $'js\tmith' -a lock
# shellcheck disable=SC2016
invalid '82 command-substitution-looking action remains literal' 1 \
    'ERROR: action must be lock, unlock, expire, archive, or report.' \
    -u jsmith -a '$(printf injected > marker)'
closed_stream_case '83 standalone help with closed stdout' closed_stdout -h
closed_stream_case '84 closed stderr with missing required options' closed_stderr

if marker_created; then
    setup_error 'unintended marker remained after all applicable tests'
fi
printf 'Runtime cases: %s; failures: %s\n' "$count" "$failures" || exit 70
(( failures == 0 )) || exit 1
