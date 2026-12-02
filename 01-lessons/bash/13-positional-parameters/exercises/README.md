# Student Exercise: `employee_request_validator.sh`

- **Submission path:** `03-exercises/session-02/employee_request_validator.sh`
- **Environment:** Develop on your workstation; validate in the assigned RHEL-compatible Linux lab.
- **Safety:** This exercise is fictional and read-only. Do not create or modify accounts, files, permissions, or system configuration.

## Scenario

An operations team receives fictional employee requests. Your script validates the request fields and prints a review-only report. It must not create an account or perform any other action.

Design and write the script yourself. This brief defines requirements, expected behavior, and tests; it is not a source-code template or complete solution.

## Invocation and requirements

```text
employee_request_validator.sh USERNAME DEPARTMENT [REQUEST_TYPE]
```

1. Accept exactly two or three arguments.
2. `USERNAME` and `DEPARTMENT` are required and must be nonempty. Whitespace-only strings count as nonempty; do not trim or rewrite them.
3. `REQUEST_TYPE` is optional and case-sensitive. Its only supported values are `onboarding`, `offboarding`, and `access-review`.
4. Default to `onboarding` only when the third argument is omitted. Reject an explicitly empty or whitespace-only request type.
5. Reject every other request type, including `transfer`, uppercase or mixed-case spellings, leading-hyphen values, wildcards, and command-substitution-looking text.
6. Username and department values need only be nonempty. Preserve spaces, whitespace-only strings, quotes, backslashes, wildcards, dollar signs, newlines, and leading hyphens as data.
7. Use reusable functions for input validation and report generation. Validate all inputs before printing any report.
8. Use quoted expansions; do not use `eval`, `sudo`, account-management commands, or file-writing commands.
9. Do not perform real account operations or read, copy, archive, or modify supplied paths.
10. Check output operations. A failed required write must stop execution with a nonzero status; do not continue as if the report or diagnostic succeeded.

### Exit status contract

| Status | Meaning |
|---:|---|
| `0` | Valid request; exact report printed |
| `1` | One or more field values are invalid |
| `2` | Argument count is not two or three |

These are exercise-defined statuses. Validate the argument count before checking field contents. When several fields are invalid, emit all applicable diagnostics in username, department, request-type order.
The exact statuses above describe successful output writes. If a required report or diagnostic write fails, stop and return a nonzero status; the write-failure status is not otherwise specified.

## Exact output contract

For this invocation:

```bash
bash 03-exercises/session-02/employee_request_validator.sh jsmith "Platform Operations"
```

stdout must contain exactly:

```text
Employee request: VALID
Username: jsmith
Department: Platform Operations
Request type: onboarding
```

stderr is empty and the status is `0`. There are no angle brackets, extra report lines, or additional success messages.

For any invalid argument count, stdout is empty and stderr contains exactly:

```text
ERROR: expected two or three arguments.
Usage: employee_request_validator.sh USERNAME DEPARTMENT [REQUEST_TYPE]
```

The status is `2`. Do not substitute the invocation path or actual argument count.

For invalid field values, stdout is empty and stderr contains the applicable lines, exactly:

```text
ERROR: username must not be empty.
ERROR: department must not be empty.
ERROR: request type must be onboarding, offboarding, or access-review.
```

Only applicable lines appear, in the order shown. The status is `1`. A supplied request type is valid only when it exactly matches one of the three allowed spellings.

## Hints

- Write pseudocode first: count check; username check; department check; request-type selection and check; report.
- `$#` determines the argument count. An explicit `''` still counts as one argument.
- `${3-onboarding}` uses the default only when parameter 3 is unset. `${3:-onboarding}` also uses it when the parameter is empty. The exercise must reject an empty supplied third argument.
- Use `[[ -z "$value" ]]` to detect empty strings. `[[ -n "$value" ]]` is the complementary nonempty check; whitespace-only data is nonempty.
- Use `case` or exact string comparisons to accept only the three supported request-type spellings. Do not lowercase or trim request types.
- Keep validation separate from report generation. A validation function's `return` reports to its caller; the caller must handle the status.
- Send diagnostics to file descriptor 2 with `>&2`; send the four success lines to stdout.
- Construct expected test output as data. Never evaluate or execute supplied values.
- A leading hyphen is ordinary data for this exercise because there is no option parser. Do not add a real downstream operation.

## Validation harness

After creating your script, run this harness from the repository root in Bash. The quoted heredoc (`<<'LESSON13_HARNESS'`) prevents the parent shell from expanding the harness text. The child Bash process contains its variables, functions, `exit` statements, and EXIT trap, so an exit or trap cannot terminate or replace state in an interactive parent shell.

The harness compares stdout and stderr byte-for-byte and checks status separately. Harness setup and comparison failures exit with status `70`, distinct from the exercise's `0`, `1`, and `2` statuses. The guarded cleanup saves the original temporary directory and triggering status, disables its EXIT trap, verifies that the cleanup target is exactly the saved directory, and preserves an original nonzero status. If cleanup alone fails, the harness returns nonzero.

The following is test infrastructure, not an exercise solution. It does not create the student script, and the 40 runtime cases run only after you write it.

```bash
bash <<'LESSON13_HARNESS'
exercise=03-exercises/session-02/employee_request_validator.sh

harness_setup_error() {
    printf 'HARNESS SETUP ERROR: %s\n' "$1" >&2 || :
    exit 70
}

for required_command in bash cmp mkdir mktemp rm; do
    if ! command -v "$required_command" >/dev/null 2>&1; then
        harness_setup_error "required command not found: $required_command"
    fi
done

if [[ ! -f "$exercise" ]]; then
    harness_setup_error "student script not found: $exercise"
fi
exercise_path=$PWD/$exercise

test_dir=''
original_test_dir=''

cleanup_harness() {
    local original_status=$?
    local cleanup_status=0
    local cleanup_target=$test_dir

    trap - EXIT

    if [[ -z "$original_test_dir" ||
        "$test_dir" != "$original_test_dir" ||
        "$cleanup_target" != "$original_test_dir" ||
        "$original_test_dir" == / ||
        "$original_test_dir" == "$PWD" ||
        ! -d "$original_test_dir" ||
        -L "$original_test_dir" ]]; then
        printf '%s\n' 'HARNESS CLEANUP ERROR: refusing unsafe temporary-directory cleanup.' >&2 || cleanup_status=1
        cleanup_status=1
    elif rm -rf -- "$cleanup_target"; then
        test_dir=''
        original_test_dir=''
    else
        printf '%s\n' 'HARNESS CLEANUP ERROR: could not remove the temporary directory.' >&2 || cleanup_status=1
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

if test_dir=$(mktemp -d); then
    :
else
    harness_setup_error 'could not create the temporary directory.'
fi
original_test_dir=$test_dir
trap cleanup_harness EXIT

if [[ -z "$test_dir" || ! -d "$test_dir" || -L "$test_dir" ||
    "$test_dir" == / || "$test_dir" == "$PWD" || ! -w "$test_dir" ]]; then
    harness_setup_error 'refusing to use an unsafe or unwritable temporary directory.'
fi

mkdir "$test_dir/glob-fixture" || harness_setup_error 'could not create the private wildcard fixture.'
if ! : >"$test_dir/glob-fixture/alpha.request" ||
    ! : >"$test_dir/glob-fixture/beta.request"; then
    harness_setup_error 'could not create wildcard fixture files.'
fi

case_count=0
failed_count=0

run_case() {
    local label=$1
    local expected_status=$2
    local expected_stdout=$3
    local expected_stderr=$4
    shift 4
    local observed_status
    local comparison_status
    local stdout_mismatch=0
    local stderr_mismatch=0

    case_count=$((case_count + 1))
    if ! printf '%s' "$expected_stdout" >"$test_dir/expected.stdout" ||
        ! printf '%s' "$expected_stderr" >"$test_dir/expected.stderr" ||
        ! : >"$test_dir/actual.stdout" ||
        ! : >"$test_dir/actual.stderr"; then
        harness_setup_error "could not prepare comparison files for: $label"
    fi

    if "$@" >"$test_dir/actual.stdout" 2>"$test_dir/actual.stderr"; then
        observed_status=0
    else
        observed_status=$?
    fi

    if cmp -s "$test_dir/expected.stdout" "$test_dir/actual.stdout"; then
        :
    else
        comparison_status=$?
        if [[ "$comparison_status" -gt 1 ]]; then
            harness_setup_error "could not compare stdout for: $label"
        fi
        stdout_mismatch=1
    fi
    if cmp -s "$test_dir/expected.stderr" "$test_dir/actual.stderr"; then
        :
    else
        comparison_status=$?
        if [[ "$comparison_status" -gt 1 ]]; then
            harness_setup_error "could not compare stderr for: $label"
        fi
        stderr_mismatch=1
    fi

    if [[ "$observed_status" -ne "$expected_status" ||
        "$stdout_mismatch" -ne 0 || "$stderr_mismatch" -ne 0 ]]; then
        printf 'FAIL: %s (expected status %s; observed %s)\n' \
            "$label" "$expected_status" "$observed_status" >&2 ||
            harness_setup_error "could not report case: $label"
        return 1
    fi
    printf 'PASS: %s (status %s)\n' "$label" "$observed_status" ||
        harness_setup_error "could not report case: $label"
}

run_test() {
    if run_case "$@"; then
        :
    else
        failed_count=$((failed_count + 1))
    fi
}

run_from_directory() {
    local directory=$1
    shift
    (
        cd "$directory" || exit 70
        "$@"
    )
}

expected_report() {
    printf 'Employee request: VALID\nUsername: %s\nDepartment: %s\nRequest type: %s\n' \
        "$1" "$2" "$3"
}

count_error=$'ERROR: expected two or three arguments.\nUsage: employee_request_validator.sh USERNAME DEPARTMENT [REQUEST_TYPE]\n'
username_error=$'ERROR: username must not be empty.\n'
department_error=$'ERROR: department must not be empty.\n'
request_type_error=$'ERROR: request type must be onboarding, offboarding, or access-review.\n'
literal_command_text='$(printf marker)'
literal_marker=''
printf -v literal_marker '$(printf marker > %q)' "$test_dir/unintended-command-marker"

# 1-4: Count validation takes precedence over field contents.
run_test 'zero arguments' 2 '' "$count_error" bash "$exercise_path"
run_test 'one argument' 2 '' "$count_error" bash "$exercise_path" jsmith
run_test 'four arguments' 2 '' "$count_error" bash "$exercise_path" jsmith Platform onboarding extra
run_test 'count validation precedes empty-field validation' 2 '' "$count_error" bash "$exercise_path" '' Platform onboarding extra

# 5-8: The default and each supported request type.
run_test 'omitted request type defaults to onboarding' 0 \
    "$(expected_report jsmith 'Platform Operations' onboarding)"$'\n' '' \
    bash "$exercise_path" jsmith 'Platform Operations'
run_test 'explicit onboarding request type' 0 \
    "$(expected_report jsmith Platform onboarding)"$'\n' '' bash "$exercise_path" jsmith Platform onboarding
run_test 'explicit offboarding request type' 0 \
    "$(expected_report jsmith Platform offboarding)"$'\n' '' bash "$exercise_path" jsmith Platform offboarding
run_test 'explicit access-review request type' 0 \
    "$(expected_report jsmith Platform access-review)"$'\n' '' bash "$exercise_path" jsmith Platform access-review

# 9-13: Required and optional field validation.
run_test 'empty username' 1 '' "$username_error" bash "$exercise_path" '' Platform
run_test 'empty department' 1 '' "$department_error" bash "$exercise_path" jsmith ''
run_test 'empty username and department' 1 '' "$username_error$department_error" \
    bash "$exercise_path" '' ''
run_test 'empty explicit request type' 1 '' "$request_type_error" \
    bash "$exercise_path" jsmith Platform ''
run_test 'whitespace-only request type' 1 '' "$request_type_error" \
    bash "$exercise_path" jsmith Platform '   '

# 14-19: Unsupported request types must be rejected literally and case-sensitively.
run_test 'unsupported transfer request type' 1 '' "$request_type_error" \
    bash "$exercise_path" jsmith Platform transfer
run_test 'uppercase request type' 1 '' "$request_type_error" \
    bash "$exercise_path" jsmith Platform ONBOARDING
run_test 'mixed-case request type' 1 '' "$request_type_error" \
    bash "$exercise_path" jsmith Platform Offboarding
run_test 'leading-hyphen request type' 1 '' "$request_type_error" \
    bash "$exercise_path" jsmith Platform --onboarding
run_test 'literal wildcard request type' 1 '' "$request_type_error" \
    run_from_directory "$test_dir/glob-fixture" bash "$exercise_path" jsmith Platform '*.request'
run_test 'command-substitution-looking request type' 1 '' "$request_type_error" \
    bash "$exercise_path" jsmith Platform "$literal_command_text"

# 20-33: Username and department are nonempty data and remain byte-for-byte intact.
run_test 'literal dollar signs in username' 0 \
    "$(expected_report 'staff $HOME' Platform onboarding)"$'\n' '' \
    bash "$exercise_path" 'staff $HOME' Platform
run_test 'literal dollar signs in department' 0 \
    "$(expected_report jsmith 'Platform $USER' onboarding)"$'\n' '' \
    bash "$exercise_path" jsmith 'Platform $USER'
run_test 'embedded single and double quotes' 0 \
    "$(expected_report "o'neal \"J\"" 'Platform "Ops"' onboarding)"$'\n' '' \
    bash "$exercise_path" "o'neal \"J\"" 'Platform "Ops"'
run_test 'embedded backslashes' 0 \
    "$(expected_report 'staff\backup' 'Platform\Ops' onboarding)"$'\n' '' \
    bash "$exercise_path" 'staff\backup' 'Platform\Ops'
run_test 'embedded newline in username' 0 \
    "$(expected_report $'jsmith\ncontractor' Platform onboarding)"$'\n' '' \
    bash "$exercise_path" $'jsmith\ncontractor' Platform
run_test 'embedded newline in department' 0 \
    "$(expected_report jsmith $'Platform\nOperations' onboarding)"$'\n' '' \
    bash "$exercise_path" jsmith $'Platform\nOperations'
run_test 'username containing spaces' 0 \
    "$(expected_report 'Taylor Lee' Platform onboarding)"$'\n' '' \
    bash "$exercise_path" 'Taylor Lee' Platform
run_test 'department containing spaces' 0 \
    "$(expected_report jsmith 'Platform Operations' onboarding)"$'\n' '' \
    bash "$exercise_path" jsmith 'Platform Operations'
run_test 'whitespace-only username and department' 0 \
    "$(expected_report '  ' $'\t' onboarding)"$'\n' '' \
    bash "$exercise_path" '  ' $'\t'
run_test 'wildcards in username and department with matching paths' 0 \
    "$(expected_report '*.request' '*.request' onboarding)"$'\n' '' \
    run_from_directory "$test_dir/glob-fixture" bash "$exercise_path" '*.request' '*.request'
run_test 'leading hyphen in username' 0 \
    "$(expected_report '-staff' Platform onboarding)"$'\n' '' \
    bash "$exercise_path" '-staff' Platform
run_test 'leading hyphen in department' 0 \
    "$(expected_report jsmith '-Platform' onboarding)"$'\n' '' \
    bash "$exercise_path" jsmith '-Platform'
run_test 'command-substitution-looking username' 0 \
    "$(expected_report "$literal_marker" Platform onboarding)"$'\n' '' \
    bash "$exercise_path" "$literal_marker" Platform
run_test 'command-substitution-looking department' 0 \
    "$(expected_report jsmith "$literal_marker" onboarding)"$'\n' '' \
    bash "$exercise_path" jsmith "$literal_marker"

# 34-36: Diagnostics include every invalid field, in the specified order.
run_test 'all three fields invalid' 1 '' "$username_error$department_error$request_type_error" \
    bash "$exercise_path" '' '' ''
run_test 'username and request type invalid' 1 '' "$username_error$request_type_error" \
    bash "$exercise_path" '' Platform ''
run_test 'department and request type invalid' 1 '' "$department_error$request_type_error" \
    bash "$exercise_path" jsmith '' ''

# 37-38: Check for unintended evaluation and verify the standard report.
run_test 'marker-looking request type has the expected diagnostic' 1 '' "$request_type_error" \
    bash "$exercise_path" jsmith Platform "$literal_marker"
if [[ -e "$test_dir/unintended-command-marker" ]]; then
    printf '%s\n' 'FAIL: marker command ran while processing supplied text.' >&2 ||
        harness_setup_error 'could not report marker-test failure.'
    failed_count=$((failed_count + 1))
else
    printf '%s\n' 'PASS: marker command did not run.' ||
        harness_setup_error 'could not report marker-test result.'
fi
run_test 'byte-exact standard report' 0 \
    $'Employee request: VALID\nUsername: jsmith\nDepartment: Platform Operations\nRequest type: onboarding\n' '' \
    bash "$exercise_path" jsmith 'Platform Operations'

# 39-40: Closed streams must not be mistaken for successful output.
case_count=$((case_count + 1))
if bash "$exercise_path" jsmith Platform >"$test_dir/closed.stdout" \
    2>"$test_dir/closed.stderr" 1>&-; then
    printf '%s\n' 'FAIL: valid report returned zero with stdout closed.' >&2 ||
        harness_setup_error 'could not report closed-stdout failure.'
    failed_count=$((failed_count + 1))
else
    observed_status=$?
    if [[ "$observed_status" -eq 0 ]]; then
        harness_setup_error 'could not capture closed-stdout status.'
    fi
    printf '%s\n' 'PASS: valid report returned nonzero with stdout closed.' ||
        harness_setup_error 'could not report closed-stdout result.'
fi

case_count=$((case_count + 1))
if bash "$exercise_path" '' >"$test_dir/closed-stderr.stdout" \
    2>&-; then
    printf '%s\n' 'FAIL: invalid invocation returned zero with stderr closed.' >&2 ||
        harness_setup_error 'could not report closed-stderr failure.'
    failed_count=$((failed_count + 1))
else
    observed_status=$?
    if [[ "$observed_status" -eq 0 ]]; then
        harness_setup_error 'could not capture closed-stderr status.'
    fi
    if [[ -s "$test_dir/closed-stderr.stdout" ]]; then
        printf '%s\n' 'FAIL: invalid invocation wrote stdout with stderr closed.' >&2 ||
            harness_setup_error 'could not report closed-stderr stdout.'
        failed_count=$((failed_count + 1))
    else
        printf '%s\n' 'PASS: invalid invocation returned nonzero with stderr closed and stdout empty.' ||
            harness_setup_error 'could not report closed-stderr result.'
    fi
fi

printf 'Completed %s runtime cases; %s failed.\n' "$case_count" "$failed_count" ||
    harness_setup_error 'could not print final summary.'
if [[ "$case_count" -ne 40 ]]; then
    harness_setup_error "expected 40 runtime cases but counted $case_count."
fi
if [[ "$failed_count" -ne 0 ]]; then
    exit 1
fi
LESSON13_HARNESS
```

The closed-stderr case uses an invalid invocation and verifies stdout remains empty. Its nonzero status alone cannot prove the diagnostic write was handled: invalid input already requires a nonzero status. Manually inspect the validation function's diagnostic `printf` handling to confirm a failed write cannot be mistaken for a successfully reported validation error. The closed-stdout case uses valid input, so a nonzero result tests failure of the required report write.

### Harness syntax and safety notes

- `command -v NAME` checks that a required command is available. `mktemp -d` makes a private directory; `mkdir` and `: >FILE` create only the controlled wildcard fixtures and comparison files inside it.
- The cleanup function captures `$?` immediately, saves the original path, disables its own `EXIT` trap with `trap - EXIT`, verifies the target against the saved path, and removes only that exact directory with `rm -rf -- "$cleanup_target"`. The `--` stops option parsing. Cleanup preserves an earlier nonzero status and returns nonzero if cleanup alone fails.
- `run_case` receives a label, expected status, expected stdout, expected stderr, then the command and arguments. `shift 4` removes the four harness-only values. `"$@"` preserves the tested command's argument boundaries.
- `cmp -s` compares captured streams byte-for-byte: status `0` means identical, `1` means different, and a larger status means the comparison failed. A comparison/setup failure is reported as harness status `70`, not as a student assertion.
- `expected_report` uses `printf` with `%s` placeholders. It inserts supplied values as data; it does not evaluate them. The quoted heredoc prevents the parent shell from expanding the harness source.
- `$'...\n'` and `$'...\t'` are Bash ANSI-C quoting forms for a newline and tab. They are used to express exact expected bytes and controlled test inputs.
- The wildcard test runs in the private fixture directory where two `*.request` files exist. The marker tests pass command-substitution-looking text as each accepted field and as a rejected request type. It could create a marker only if the script wrongly evaluates it; the marker path is inside the harness temporary directory. Case 37 checks that no marker was created by any of these invocations.

## Validation matrix

The harness executes cases 1–40. Syntax, static review, Linux execution, and Git submission are separate checks; they are not included in its runtime count. Unless a write fails, invalid cases also require empty stdout and exact applicable stderr; valid cases require empty stderr.

| # | Test | Harness / separate | Expected result |
|---:|---|---|---|
| 1 | Zero arguments | Harness | Empty stdout; exact fixed count diagnostic and usage; status `2` |
| 2 | One argument | Harness | Same count output; status `2` |
| 3 | Four arguments | Harness | Same count output; status `2` |
| 4 | Invalid count with an empty field | Harness | Count validation takes precedence; status `2` |
| 5 | Omitted request type | Harness | Exact report, default `onboarding`; status `0` |
| 6 | Explicit `onboarding` | Harness | Exact report; status `0` |
| 7 | Explicit `offboarding` | Harness | Exact report; status `0` |
| 8 | Explicit `access-review` | Harness | Exact report; status `0` |
| 9 | Empty username | Harness | Username diagnostic; status `1` |
| 10 | Empty department | Harness | Department diagnostic; status `1` |
| 11 | Both required fields empty | Harness | Both diagnostics in order; status `1` |
| 12 | Explicitly empty request type | Harness | Request-type diagnostic; status `1` |
| 13 | Whitespace-only request type | Harness | Request-type diagnostic; status `1` |
| 14 | Unsupported `transfer` | Harness | Request-type diagnostic; status `1` |
| 15 | Uppercase request type | Harness | Request-type diagnostic; status `1` |
| 16 | Mixed-case request type | Harness | Request-type diagnostic; status `1` |
| 17 | Leading-hyphen request type | Harness | Request-type diagnostic; status `1` |
| 18 | Literal wildcard request type with matching fixture files | Harness | No glob expansion; request-type diagnostic; status `1` |
| 19 | Command-substitution-looking request type | Harness | Treated literally; request-type diagnostic; status `1` |
| 20 | Literal dollar signs in username | Harness | Exact report preserves value; status `0` |
| 21 | Literal dollar signs in department | Harness | Exact report preserves value; status `0` |
| 22 | Embedded single and double quotes | Harness | Exact report preserves both; status `0` |
| 23 | Embedded backslashes | Harness | Exact report preserves backslashes; status `0` |
| 24 | Embedded newline in username | Harness | Exact report preserves newline; status `0` |
| 25 | Embedded newline in department | Harness | Exact report preserves newline; status `0` |
| 26 | Username containing spaces | Harness | Preserved as one value; status `0` |
| 27 | Department containing spaces | Harness | Preserved as one value; status `0` |
| 28 | Whitespace-only username and department | Harness | Preserved as nonempty values; status `0` |
| 29 | Wildcards in username and department while matching files exist | Harness | Both preserved literally; status `0` |
| 30 | Leading hyphen in username | Harness | Exact report preserves value; status `0` |
| 31 | Leading hyphen in department | Harness | Exact report preserves value; status `0` |
| 32 | Command-substitution-looking username | Harness | Exact report preserves literal value; status `0` |
| 33 | Command-substitution-looking department | Harness | Exact report preserves literal value; status `0` |
| 34 | All fields invalid | Harness | Three diagnostics in username/department/type order; status `1` |
| 35 | Username and request type invalid | Harness | Applicable diagnostics in order; status `1` |
| 36 | Department and request type invalid | Harness | Applicable diagnostics in order; status `1` |
| 37 | Marker-based unintended-execution test | Harness | Invalid type rejected; marker file absent after cases 32, 33, and 37 |
| 38 | Byte-exact standard success report | Harness | Exactly four required lines; status `0` |
| 39 | Valid input with stdout closed | Harness | Nonzero; manually inspect that no success continuation occurs |
| 40 | Invalid input with stderr closed | Harness | Nonzero and stdout empty; manually inspect diagnostic failure handling |
| S1 | Bash syntax check | Separate | `bash -n` succeeds |
| S2 | ShellCheck | Separate | No unintended diagnostics |
| S3 | Linux lab execution | Separate / required | Run all 40 harness cases in the assigned Linux lab; record actual results |
| S4 | Git submission verification | Separate | Confirm focused branch, intended file only, staged diff, and approved push/PR |
| S5 | Function and side-effect review | Manual | Reusable validators/report function; no `eval`, elevation, or system changes |

The harness tests return statuses, stdout, stderr, output-write failures, literal input handling, and diagnostic ordering. The Linux lab and Git checks cannot be inferred from macOS results. Do not mark separate checks as passed unless you performed them.

## Troubleshooting

- **A whitespace-only username or department is rejected:** Check for trimming or a test that treats whitespace as empty. Only zero-length values are invalid for these fields.
- **An empty third argument defaults:** Confirm that the script distinguishes omission using `$#` and rejects an explicitly supplied empty request type.
- **A request type such as `Offboarding` is accepted:** Use exact, case-sensitive validation against the three permitted values.
- **A value with spaces or newlines is split:** Quote expansions and forward lists with `"$@"`.
- **A wildcard or `$(...)` expands:** Check for unquoted expansion, `eval`, or an unsafe command string. These values must remain literal data.
- **The wrong diagnostic or status appears:** Count errors are status `2`; field errors are status `1`. Validate count first and report all invalid fields in the prescribed order.
- **A validator returns an error but execution continues:** `return` only reports a status; ensure the caller branches on it before calling the report function.
- **A closed-stream case fails:** Check each `printf` status and ensure no success-shaped output follows a failed write. The closed-stderr nonzero status alone does not establish correct handling; inspect that code path manually.
- **Harness status `70` appears:** This is a harness setup/cleanup/comparison failure, not a student-script result. Check required commands, the submission path, fixture creation, and guarded cleanup.

## Acceptance criteria

- The script accepts exactly two or three arguments and validates count before field contents.
- It accepts only the three supported case-sensitive request types and defaults only when the third argument is omitted.
- It prints the exact report or exact applicable diagnostics, with no extra stdout on invalid input.
- It returns `0`, `1`, or `2` according to the exercise contract.
- It uses reusable input-validation and report-generation functions; all validation finishes before reporting.
- It preserves accepted username and department data, including whitespace-only values and special characters.
- It checks output writes and does not continue as if a failed write succeeded.
- It performs no account, filesystem, permission, or configuration operation and never elevates privileges.
- Syntax, ShellCheck, all harness cases, and required Linux lab tests pass; skipped checks are labelled honestly.
- The student can explain their validation order, parameter expansions, function statuses, and output streams.

## Reflection questions

1. Why should argument count be checked before accessing required fields?
2. Why does an empty argument still increase `$#`?
3. Why does this exercise accept whitespace-only username and department values?
4. What is the difference between `${3-onboarding}` and `${3:-onboarding}`?
5. Why does the exercise reject an empty third argument instead of silently defaulting?
6. How would unquoted `$@` change an argument containing spaces?
7. How does quoted `"$@"` preserve an empty argument?
8. Why is `"$*"` not a safe replacement for `"$@"` when forwarding?
9. Why is a leading hyphen ordinary data for this exercise?
10. What would change if a future program passed that value to another utility?
11. Why should the script print nothing to stdout on validation failure?
12. How should the caller handle a validation function that returns status `2`?
13. Why can `return` not be used to end the entire script?
14. What should the program do if `printf` cannot write its success report?
15. Which tests prove the default applies only to an omitted argument?

## Copilot learning prompts

1. “Help me turn the requirements into pseudocode, but do not write the Bash solution.”
2. “Ask me questions to verify I distinguish omitted, empty, and whitespace-only parameters.”
3. “Explain how `"$@"` preserves an empty argument, using a small prediction exercise.”
4. “Give me a hint about choosing between `${3-WORD}` and `${3:-WORD}` for this contract.”
5. “Review my validation order and identify an edge case I have not considered; do not rewrite it.”
6. “Explain the meaning of my Bash status without changing my code.”
7. “Review my output-stream handling and ask how I know a failed write cannot continue.”
8. “Review my tests for literal wildcards and command-substitution-looking data without giving me a complete implementation.”
9. “Explain any ShellCheck diagnostic I paste, including the relevant option or parameter.”
10. “Ask me to explain how the function's returned status becomes the script's final status.”
11. “Point out side effects in my draft and help me remove them without supplying a replacement script.”
12. “Create a few additional test inputs only; do not provide the exercise solution.”

## Git checkpoint

Do not stage, commit, push, or open a pull request until directed by your instructor.

1. Check location, branch, worktree, and remotes:
   ```bash
   git status --short
   git branch --show-current
   git remote -v
   ```
   `origin` should be your fork; `upstream` should be the instructor repository. Preserve any uncommitted changes before synchronizing.
2. Fast-forward your local course branch:
   ```bash
   git fetch upstream
   git switch main
   git pull --ff-only upstream main
   ```
   Use the configured default-branch name if it is not `main`. Stop and ask for help if Git cannot fast-forward; do not force or discard changes.
3. Create and use the shared focused branch:
   ```bash
   git switch -c lesson-13-employee-request-validator
   ```
   If it already exists, inspect it and use `git switch lesson-13-employee-request-validator`.
4. Create only `03-exercises/session-02/employee_request_validator.sh`, run syntax, ShellCheck, and harness checks, then inspect:
   ```bash
   git diff -- 03-exercises/session-02/employee_request_validator.sh
   ```
   A new, untracked file does not appear in `git diff`; check `git status --short` and read the file itself before staging. Review its staged diff after approval in the next step.
5. With instructor approval, stage only the exercise and review the staged result:
   ```bash
   git status --short
   git add 03-exercises/session-02/employee_request_validator.sh
   git diff --cached --check
   git diff --cached
   ```
6. Only when approved, commit and push to your fork:
   ```bash
   git commit -m "Complete Lesson 13 employee request validator"
   git push -u origin lesson-13-employee-request-validator
   ```
7. In the Linux lab, verify the worktree and fetch the branch:
   ```bash
   git status --short
   git fetch origin
   git switch --track origin/lesson-13-employee-request-validator
   ```
   If the branch already exists locally, switch to it and update with `git pull --ff-only origin lesson-13-employee-request-validator`. Run and record the actual Linux tests.
8. Select `lesson-13-employee-request-validator` as the pull-request source branch. Do not use SCP; Git preserves the branch history and enables review.

Never stage lesson files, temporary outputs, or another student's work. Review conflicts rather than overwriting either side.

## Connection to `poofuser.sh`

`poofuser.sh` accepts multiple usernames and options. This exercise builds the habits needed to preserve each supplied argument, validate values before acting, distinguish an omitted value from an empty one, and propagate statuses to a caller. The final project will add option parsing and account-specific safeguards in later lessons; this exercise itself remains fictional and read-only.

## Results record

Record only work actually performed:

| Validation | Result | Notes |
|---|---|---|
| `bash -n` | Not run | |
| ShellCheck | Not run | |
| Harness runtime cases | Not run | |
| Linux lab validation | Not run | |
| Git submission verification | Not run | |
| Side-effect review | Not run | |
