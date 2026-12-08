# Student exercise: account option validator

**Required independent practice.** Write your own `03-exercises/session-02/account_option_validator.sh`. Develop on your personal workstation and validate in the assigned RHEL-compatible Linux lab. The scenario is fictional: validate and report a simulated request only. This contract, hints, and test harness are not a complete solution.

## Invocation and supported options

```text
account_option_validator.sh -u USERNAME -a ACTION [-v]
account_option_validator.sh -h
```

| Option | Meaning | Requirement |
|---|---|---|
| `-u USERNAME` | Fictional employee username | Required, exactly once |
| `-a ACTION` | Requested simulated action | Required, exactly once |
| `-v` | Enable verbose mode in the report | Optional; may be repeated |
| `-h` | Print help | Optional, but must be used alone |

Supported action values are exactly `lock`, `unlock`, `expire`, `archive`, and `report`. Actions are simulations, not account operations.

## Functional requirements

1. Use a `while` loop around `getopts`, an option string with a leading colon, and a `case` statement.
2. Use reusable validation and reporting functions. Parse and validate the entire request before printing the successful report.
3. Reject unsupported options, missing option values, duplicate `-u` or `-a`, unexpected positional values, invalid help combinations, and missing required options.
4. Reject an empty username and an empty or unsupported action. Preserve the username exactly as supplied; whitespace-only usernames are nonempty.
5. Ensure action matching is case-sensitive even if `nocasematch` is inherited. Accept repeated `-v` options without changing the result.
6. Support valid combined flags such as `-vv`; support value arguments both separately (`-u jsmith`) and attached (`-ujsmith`).
7. Treat all input as literal data. Never execute it, elevate privileges, or change accounts, files, permissions, or system configuration.
8. Check every required output write. If a write fails, stop immediately with a nonzero status; do not print success after failed validation or output.
9. Reject any unexpected positional arguments. `--` ends option parsing but does not make trailing values valid.

### Limited OPTIND preview

For orientation only, `$((OPTIND - 1))` subtracts one from `OPTIND` to preview how many argument positions have been processed. `OPTIND` points to the next argument position, not a count of individual option letters: combined flags may occupy one argument. Do not implement the argument-shifting workflow here; Lesson 16 develops parser state, arithmetic, and `shift`.

## Help behavior

Only standalone `-h` is valid. It prints exactly:

```text
Usage: account_option_validator.sh -u USERNAME -a ACTION [-v]
       account_option_validator.sh -h
```

Exit status is `0`; stderr is empty. Reject `-h` with other options or positional arguments using the precedence and diagnostic below.

## Successful output contract

For:

```bash
bash 03-exercises/session-02/account_option_validator.sh -u jsmith -a lock -v
```

stdout is exactly:

```text
Account request: VALID
Username: jsmith
Action: lock
Verbose mode: ON
Execution mode: SIMULATION
```

Status is `0`, stderr is empty. Without `-v`, `Verbose mode: OFF` is printed. These are five output lines and five logical report fields. A username containing embedded newlines is preserved exactly, so its field can span physical lines.

## Diagnostics, precedence, and statuses

All errors go to stderr; stdout must be empty. Each diagnostic ends in one newline.

| Status | Meaning |
|---:|---|
| `0` | Valid request or standalone help |
| `1` | Application-level value validation failure |
| `2` | Option parsing or invocation failure |

Use these exact diagnostics:

```text
ERROR: unsupported option: -OPTION
ERROR: option -OPTION requires an argument.
ERROR: option -u must not be repeated.
ERROR: option -a must not be repeated.
ERROR: option -u is required.
ERROR: option -a is required.
ERROR: username must not be empty.
ERROR: action must be lock, unlock, expire, archive, or report.
ERROR: unexpected positional arguments.
ERROR: -h must be used alone.
```

Substitute the offending option character for `OPTION`. For example, unsupported `-x` is `ERROR: unsupported option: -x`.

Apply errors in this deterministic order:

1. Stop at the first option parsing error or prohibited duplicate.
2. Reject invalid help combinations.
3. Reject unexpected positional arguments.
4. Report missing required options, username (`-u`) then action (`-a`).
5. Validate provided values, username then action.

Parsing errors, duplicate options, invalid help combinations, unexpected positionals, and missing required options return status `2`. Empty usernames and invalid or empty actions return status `1`. If multiple field values are invalid, print both applicable diagnostics in username-then-action order. A required output failure stops immediately with a nonzero status; the exact write-failure status is not fixed.

`getopts` only validates option syntax. It does not automatically reject duplicate options, empty values, or unexpected positional arguments. A value-taking option consumes the next token even when it looks like another option: `-u -v` gives `-v` as the username value. Your application validation decides whether that data is acceptable.

## Hints

- Write pseudocode first: parse; stop on parser/duplicate error; check help combination; check remaining arguments; check required options; validate fields; report.
- `getopts ':u:a:vh' option` is a useful syntax model, not an exercise solution. The initial colon selects silent errors, and the colons after `u` and `a` mark required values.
- In silent mode, `?` indicates an unsupported option and `:` indicates a recognized option missing its argument. Use `OPTARG` for the offending option character. Quote or escape literal `?` in a `case` pattern.
- Use an explicit policy for repeated `-u` and `-a`; repeated `-v` can simply leave verbose mode on.
- `OPTIND <= $#` is a useful clue that unparsed arguments remain. Account for `--` and do not implement `shift` here.
- Guarantee case-sensitive action validation even when `nocasematch` is inherited: use a checked `shopt -u nocasematch` before matching actions.
- Use fixed `printf` formats and quoted variables. A string that looks like shell syntax remains data when properly quoted and never needs `eval`.
- Keep validation and report generation in functions; stop on any failed required `printf`.

## Validation instructions

Run all commands from the repository root.

### 1. Syntax

```bash
bash -n 03-exercises/session-02/account_option_validator.sh
```

`bash -n` parses the script without running it.

### 2. ShellCheck

```bash
shellcheck 03-exercises/session-02/account_option_validator.sh
```

ShellCheck reports common Bash issues. If it is unavailable in your environment, arrange it according to local lab policy; missing ShellCheck is not a pass.

### 3. Runtime harness

```bash
bash 01-lessons/bash/15-getopts/exercises/validate.sh
```

The [standalone harness](validate.sh) has **84 actual runtime invocations**. It compares stdout and stderr byte-for-byte, and checks exit status separately. It checks marker creation after every test to detect execution of selected command-substitution-looking inputs. Cases 60–66 start the student Bash with `nocasematch` enabled and verify all lowercase actions remain valid while uppercase and mixed-case actions remain invalid.

Harness statuses are distinct: `0` means all cases passed, `1` means one or more student tests failed, and `70` means harness infrastructure failed. If the student script is missing or unreadable, status `70` means tests did not run; it is not a pass. Each closed-stream test verifies a nonzero child exit status, empty captured stdout, and absence of the unintended-command marker. These tests do not compare exact stderr content, and cannot independently prove that every diagnostic write failure was detected or that execution stops immediately after a failed write. Review the student source manually.

The harness uses guarded temporary files and reports cleanup failures. Path checks reduce accidental cleanup risk but do not guarantee directory identity or form a security sandbox. Run only trusted student scripts; do not use the harness to test intentionally destructive or hostile code.

### Runtime test inventory

Each row maps to actual harness calls; there are no unlisted runtime invocations.

| Cases | Actual inputs and expected result |
|---|---|
| 01–05 | Unsupported `-x`; missing `-u` and `-a` values; duplicate `-u` and `-a`: exact status-2 diagnostics. |
| 06–10 | Parser-error precedence; case 07 uses `-a Delete -u` to verify a missing `-u` parser error wins over the invalid action; duplicate precedence; case 09 verifies `--long` is reported as unsupported option `--`; positional input before required-option checks. |
| 11–13 | No required options; only `-u`; only `-a`: username/action missing diagnostics in order. |
| 14–17 | Empty username; empty action; uppercase and mixed-case actions: exact status-1 diagnostics. |
| 18–25 | Unexpected positional; `--` positional cases; invalid help combined with options or positionals: status 2. |
| 26–29 | Empty username with `-v`; two invalid values in username-then-action order; duplicate option precedence; whitespace-only action. |
| 30–34 | Option-looking `-u`/`-a` values consumed as data; case 33 supplies an empty username but omits `-a`, verifying the missing-action diagnostic precedes empty-value validation; parser error before invalid-help handling. |
| 35–39 | Valid simulated `lock`, `unlock`, `expire`, `archive`, and `report` requests. |
| 40–46 | Verbose on/off; reordered options; combined/repeated flags; attached option values. |
| 47–56 | Usernames with spaces; whitespace; leading hyphen; quotes/backslash; dollar/wildcards; newline; substitution-looking text; backticks; printf format markers; equals-sign prefix. |
| 57–59 | `--` without operands; exact standalone help; repeated verbose flags. |
| 60–64 | Each lowercase supported action with inherited `nocasematch`: all valid. |
| 65–66 | Uppercase and mixed-case actions with inherited `nocasematch`: invalid. |
| 67–70 | Closed stdout; closed stderr for invalid action, missing option, and unsupported option: nonzero status with no stdout. |
| 71–78 | `-h --`; repeated `-h`; unsupported uppercase `-U`, `-A`, `-V`, and `-H`; lone `-`; options after the first positional argument. |
| 79–82 | Usernames with a trailing newline, only a newline, and a tab; a command-substitution-looking action remains literal and creates no marker. |
| 83–84 | Standalone help with stdout closed; missing required options with stderr closed. Both must fail nonzero with empty captured stdout and no unintended-command marker; exact stderr content is not compared. |

The harness generates a marker only as a **test fixture**; it does not generate or contain the student solution. It checks marker absence after each relevant invocation and once at the end. Automated tests cannot prove there are no other side effects. Inspect the script.

### Instructor-provided harness internals

The harness is supplied test infrastructure, not a prerequisite for implementing the exercise. Students are expected to understand `getopts`, `case`, argument validation, functions, quoting, `printf`, and exit statuses. They are **not** expected to master every harness implementation detail before completing the task.

- `command -v TOOL` checks whether a required utility can be found through `PATH`.
- `mktemp -d` creates a uniquely named temporary directory. The harness honors `TMPDIR` for its parent location and validates the resulting path before entering it.
- `pwd -P` reports the physical current directory; `cd -P` changes directory while resolving symbolic links physically.
- `cmp -s FILE1 FILE2` compares captured output without printing differences; status 0 means equal, 1 means different, and other statuses indicate comparison errors.
- `trap cleanup EXIT` registers cleanup to run when the harness exits.
- `rm -f` removes a specific marker file; guarded `rm -rf` removes only the validated harness temporary directory. Cleanup checks the target and reports failures.
- File descriptor closure such as `1>&-` closes stdout; `2>&-` closes stderr. These tests check that output failures produce a nonzero child status and no stdout, but source review is still required to verify every required write is checked and execution stops immediately after a failed write.
- ANSI-C quoting such as `$'first\nsecond'` creates arguments containing newline or other escaped characters for exact preservation tests.
- Arithmetic counters such as `count=$((count + 1))` track runtime test invocations.
- `local` declares function-local variables so helpers do not unintentionally overwrite harness state.
- Exit-status preservation saves the harness's original status before cleanup and returns that earlier nonzero status even if cleanup also fails; cleanup failure is reported explicitly.

Temporary-path checks reduce accidental cleanup risk but do not guarantee directory identity or provide a security sandbox. Run only trusted student scripts; do not use the harness to test intentionally destructive or hostile code.

### 4. Linux, platform, and manual checks

Repeat syntax, ShellCheck, and harness checks in the RHEL-compatible Linux lab. macOS commonly ships Bash 3.2, which supports the short-option features in this lesson. Windows Git Bash is useful for practice but does not replace Linux validation. Default `getopts` diagnostic wording can vary by version and locale.

Review the student source to confirm there are no account-management commands, privilege elevation, `eval`, file or system modifications, or unchecked required outputs. Verify validation precedes the success report and no output follows a failed write. Test a valid invocation and standalone help manually, and inspect all changes before submission.

## Git submission

Use the focused branch `lesson-15-account-option-validator` and the established workflow: **personal workstation → personal GitHub fork → Linux lab**.

On the workstation, from the repository root:

```bash
git switch -c lesson-15-account-option-validator
git status
git diff -- 03-exercises/session-02/account_option_validator.sh
git add -- 03-exercises/session-02/account_option_validator.sh
git diff --cached -- 03-exercises/session-02/account_option_validator.sh
git commit -m "Add simulated account option validator"
git push -u origin lesson-15-account-option-validator
```

If the branch already exists, use `git switch lesson-15-account-option-validator`. `git status` shows working-tree state; `git diff` reviews unstaged changes; `git add -- PATH` stages only the student script; `git diff --cached` reviews the staged version; `git commit -m` records the change; and `git push -u` publishes the branch and sets its upstream. Check `git remote -v` and confirm `origin` is your personal fork. Do not stage unrelated work.

In the Linux lab, update your fork and check out the submitted branch:

```bash
git fetch origin
git switch lesson-15-account-option-validator
git pull --ff-only
git status
```

`git fetch` downloads remote references; `git switch` selects the local branch; `git pull --ff-only` updates only if no merge commit is needed. If the branch is not local yet, use `git switch -c lesson-15-account-option-validator --track origin/lesson-15-account-option-validator`. Repeat validation in the lab. Resolve access or merge problems with the instructor; do not discard work. Do not use SCP.

## Acceptance criteria

- Correct `getopts` leading-colon parsing in a `while`/`case` workflow.
- Correct parser/application error distinction, precedence, diagnostics, and statuses.
- Standalone help, required options, case-sensitive actions despite inherited `nocasematch`, explicit duplicate policy, and extra-argument rejection.
- Literal username preservation and reusable validation/reporting functions.
- Exact success/help output, empty stdout on error, and checked output failures.
- Simulation only: no account, file, permission, or system changes and no input execution.
- Syntax, ShellCheck, all 84 harness cases, Linux lab validation, manual review, and Git submission completed.

## Reflection questions

1. Which exercise options are flags and which require values?
2. Why does the option string begin with a colon?
3. Why do `u` and `a` have colons after them?
4. What information does `OPTARG` contain for `-u`?
5. What does `OPTARG` contain for an unsupported option in silent mode?
6. Why does the parser stop at the first parsing error?
7. Why is duplicate detection application logic?
8. Why is an explicitly empty username different from an omitted `-u`?
9. Why does `-u -v` treat `-v` as a value?
10. Why is an attached value useful?
11. What happens when `-v` is repeated?
12. Why must `-h` be standalone?
13. How does `--` affect option parsing?
14. How do you detect unexpected positionals without shifting?
15. Why check required options before validating values?
16. Why does username validation precede action validation?
17. Why must action matching stay case-sensitive?
18. How can `nocasematch` undermine validation?
19. Why quote the username in a `printf` argument?
20. What could the harness's marker reveal?
21. What can the marker test not prove?
22. Why must stdout be empty on an error?
23. What should the program do after a failed output write?
24. Why is status `2` different from status `1` here?
25. What does `$((OPTIND - 1))` preview?
26. Why is this not a complete count of option letters?
27. Which Lesson 16 topics are intentionally deferred?
28. What additional safety checks would a real account operation need?
29. Why repeat tests in the Linux lab?
30. How does a focused branch help review this script?

## Copilot learning prompts

Use these for reasoning and feedback, not to obtain the finished submission:

1. Help me map the exercise requirements into validation stages.
2. Explain how leading-colon `getopts` reports unsupported options.
3. Give a hint for distinguishing a missing `-u` value from an empty one.
4. Review my option-string interpretation without writing my script.
5. Help me plan deterministic handling for repeated `-u`.
6. Explain why `-u -v` consumes `-v` as a value.
7. Help me reason about `OPTIND` after combined options.
8. Review my error precedence against the written contract.
9. Explain how to keep action matching case-sensitive.
10. Suggest edge cases for username preservation.
11. Help me understand a specific failing harness case without providing a fix.
12. Review my output-failure handling and point out unchecked writes.
13. Explain why `--` does not validate the remaining values.
14. Give feedback on my Git diff without generating the exercise.
15. Help me compare my simulation boundary with the future project requirements.
