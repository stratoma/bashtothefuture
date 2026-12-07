# Student exercise: account action selector

**Required independent practice.** Write your own script at `03-exercises/session-02/account_action_selector.sh`. Develop on your personal workstation and validate on the assigned RHEL-compatible Linux lab. The scenario is fictional: selecting an action must only print a simulation, never perform it. The [lesson](../README.md) provides examples and explains the syntax; this document specifies the contract, not a complete solution.

If the submission directory does not yet exist, create it from the repository root before writing your script:

```bash
mkdir -p 03-exercises/session-02
```

`mkdir` creates a directory; `-p` also creates missing parent directories and accepts an existing directory. This is a student setup step, not an operation performed by the submitted script.

## Invocation and requirements

```text
account_action_selector.sh ACTION USERNAME
```

1. Accept exactly two arguments. Check the count **before** accessing required arguments.
2. Select the action with `case`; accept exactly `lock`, `unlock`, `expire`, `archive`, and `report`, with matching case even when `nocasematch` is inherited. Reject all other values, including empty and whitespace-only actions.
3. Reject an empty username. Whitespace-only usernames are nonempty and must be accepted. Preserve every username byte as supplied, including spaces, leading hyphens, wildcards, quotes, backslashes, dollar signs, and newlines; never trim, normalize, interpret, or execute it.
4. Use reusable validation and reporting functions. Finish all validation before printing a success report. When both values are invalid, report both diagnostics in the order below.
5. Simulate every action. Never modify accounts, files, permissions, or system configuration; never invoke account-management commands, execute user input, or elevate privileges.
6. Check each required output operation. A failed report or diagnostic write must stop execution with a nonzero status; the exact write-failure status is not specified.

## Exact output and exit contract

On success, for:

```bash
bash 03-exercises/session-02/account_action_selector.sh lock jsmith
```

stdout contains exactly these four logical fields, stderr is empty, and status is `0`. For this particular username they appear as four newline-terminated lines:

```text
Account action: VALID
Action: lock
Username: jsmith
Execution mode: SIMULATION
```

Use the supplied action and username in their respective lines. Embedded newlines in a username remain embedded, so the visual line count can increase. Do not add spaces, labels, or messages.

For any argument count other than two, stdout is empty, status is `2`, and stderr is exactly:

```text
ERROR: expected exactly two arguments.
Usage: account_action_selector.sh ACTION USERNAME
```

Count validation takes precedence even if supplied fields are invalid.

For two arguments with invalid field values, stdout is empty and status is `1`. Print the applicable newline-terminated diagnostics to stderr, in this order:

```text
ERROR: action must be lock, unlock, expire, archive, or report.
ERROR: username must not be empty.
```

Only print diagnostics for fields that are invalid. These statuses apply when required writes succeed; if a write fails, stop with any nonzero status.

## Hints

- Write pseudocode for count, both field checks, combined result, then report.
- `"$#"` counts arguments, including an explicitly supplied `''`; `[[ -z "$value" ]]` detects an empty string but not spaces.
- In a `case`, alternatives such as `one|two)` share a body; `*)` rejects everything else. Do not use wildcard patterns to allow action names.
- Guarantee case-sensitive action validation even if a parent exported `BASHOPTS` with `nocasematch` enabled. Consider the checked shell-option operation explained in the lesson; do not assume a fresh Bash has the option disabled.
- Return validation results from a function and handle them at the caller. A single failure should not prevent checking another field unless an output write itself fails.
- `printf` with a constant format and quoted arguments preserves input as data. `>&2` sends a diagnostic to stderr. Check the status of each required write.
- Do not add a real command for any simulated action. A leading `-` in the username is ordinary data here, not an option.

## Validation

Run all commands from the repository root. Do not skip the manual checks simply because automated cases pass.

### 1. Syntax

```bash
bash -n 03-exercises/session-02/account_action_selector.sh
```

`bash -n` parses the script without running its commands. Resolve syntax errors before proceeding.

### 2. ShellCheck

```bash
shellcheck 03-exercises/session-02/account_action_selector.sh
```

ShellCheck analyzes the script for common mistakes. Install or enable it according to local lab policy if it is unavailable; absence is not a pass.

### 3. Isolated runtime harness

```bash
bash 01-lessons/bash/14-case-statements/exercises/validate.sh
```

The [harness](validate.sh) is instructor-provided test infrastructure, not a student solution. You do not need to understand its advanced internals before completing the exercise. It runs the student script in a guarded temporary directory, compares captured stdout and stderr **byte-for-byte**, and compares statuses. It tests a marker after each invocation to detect execution of substitution-looking input; it cannot detect every possible side effect. Fixture files are confined to its temporary directory. It checks the generated path before entering it and again before cleanup; cleanup failures are reported, and an earlier nonzero status is preserved.

The harness exits `0` when all cases pass, `1` for student failures, and `70` for harness setup, capture, comparison, or cleanup failures (unless preserving an earlier nonzero status). `PASS` and `FAIL` identify runtime cases; a status or byte mismatch is a student failure. Output from the harness itself is not part of the student's required output. A write to a closed stream may cause Bash to print its own error: cases 48–50 require a nonzero status, not a specific write-failure diagnostic. Cases 49–50 also require empty stdout. A nonzero status alone cannot prove that every required output operation is checked or that execution stopped immediately after a failed write; review the source manually.

The following inventory accounts for all 57 actual individual harness invocations. Each normal case checks exact stdout, stderr, and status. Expected success usernames are unchanged; field errors check exact applicable messages and their order.

| Cases | Actual inputs and expected result |
|---|---|
| 01–05 | Each of `lock`, `unlock`, `expire`, `archive`, `report` with `jsmith`: success. |
| 06–10 | Username `Jane Smith`, three spaces, one tab, `-operator`, and `*?[abc]`: success. |
| 11–15 | Username containing single and double quotes, a backslash, literal `$HOME`, an embedded newline, and a trailing newline: success. |
| 16–21 | Username resembling command substitution, a semicolon command, two literal double quotes, a newline alone, `%s%n`, and backtick substitution: success; input must not run. |
| 22–27 | Empty, `delete`, `LOCK`, `Lock`, three spaces, and a tab as actions: action error. |
| 28–36 | Actions `-lock`, `*`, `?`, `[lr]*`, quoted `lock`, backslash-containing `lo\ck`, literal `$action`, `lock` with newline, and substitution-looking text: action error. |
| 37 | Action `lock`, empty username: username error. |
| 38–39 | Both fields empty, then `DELETE` with empty username: both errors in action-then-username order. |
| 40–41 | Action ` lock` and `lock `: action error. |
| 42–47 | Zero arguments, one action, one empty argument, three arguments, three with both invalid fields, and four arguments: count error only. |
| 48 | Valid invocation with stdout closed: nonzero status. |
| 49 | Two invalid fields with stderr closed: nonzero status and empty stdout. |
| 50 | No arguments with stderr closed: nonzero status and empty stdout. |
| 51–55 | Each of the five lowercase actions with `jsmith`, with `nocasematch` inherited by the student Bash: exact success. |
| 56–57 | `LOCK` and `Lock` with `jsmith`, with `nocasematch` inherited: exact action error. |

For cases 51–57, the harness enables `nocasematch` and exports `BASHOPTS`, then uses a controlled `BASH_ENV` startup file to enable and verify the option inside the student Bash before it reads the script. `BASH_ENV` names a file that a noninteractive Bash reads at startup. This also covers Bash 3.2, which does not inherit the option through `BASHOPTS`. The harness uses `$(...)`-looking and backtick-looking strings as **literal test data**, not as shell code. A marker file inside its temporary directory reveals execution of those particular payloads. The path checks do **not** guarantee the directory's identity against replacement or races, and the harness is not a security sandbox: it does not prevent arbitrary access by a malicious script. Run only trusted student scripts.

#### Optional: understanding the harness infrastructure

These are explanations for curious readers, not prerequisites for the exercise:

| Tool or syntax | Role in the harness |
|---|---|
| `command -v NAME` | Check whether a required command can be found; `-v` prints its resolution, which the harness redirects away. |
| `mktemp -d TEMPLATE` | Create a uniquely named temporary directory; `-d` requests a directory. The harness checks its path, type, and location before use. |
| `cmp -s FILE1 FILE2` | Compare files byte-for-byte; `-s` suppresses comparison output. Status 0 means equal, 1 means different, and a higher status is an infrastructure error. |
| `trap cleanup EXIT` | Run the cleanup function when the harness shell exits. `trap - EXIT` removes that trap inside cleanup to prevent recursion. |
| `rm -f -- PATH` | Remove the specific marker file; `-f` suppresses missing-file errors and `--` ends options. |
| `rm -rf -- PATH` | Remove the guarded temporary directory and its contents; `-r` is recursive and `-f` forces removal. The checks reduce accidental deletion risk but are not an identity guarantee. |
| `cd -P -- DIR`, `pwd -P` | Resolve the physical directory path, following symbolic links rather than retaining logical path components; `--` ends `cd` options. |
| `TMPDIR` | Optional environment variable selecting the parent of the temporary directory; otherwise `/tmp` is used. |
| `1>&-`, `2>&-` | Close file descriptor 1 (stdout) or 2 (stderr) for a child to simulate a failed output operation. |
| `$'...'` | ANSI-C quoting interprets escapes such as `\t` and `\n`, allowing literal tabs and newlines in test arguments. |
| `$((count + 1))` | Arithmetic expansion increments a case or failure counter; assignment saves the result. |
| `local NAME` | A function-local variable; it does not overwrite the caller's variable of the same name. |
| `$?`, `exit STATUS` | `$?` captures the preceding command's status. Cleanup saves the triggering status before other commands and exits with it if nonzero; otherwise a cleanup failure returns 70. |

Capture files and status channels are opened and checked before launching the student script. A capture setup failure is an infrastructure failure, not a student result or a successful closed-descriptor test.

### 4. Linux execution and compatibility

Run the same syntax, ShellCheck, and harness checks on the RHEL-compatible Linux lab, not just locally. Verify `bash --version` (`--version` displays version information). Required lesson examples and the exercise use ordinary Bash syntax supported by macOS's commonly installed Bash 3.2; optional example 15 requires Bash 4.0+. Windows Git Bash is a useful practice environment but does not replace Linux validation. Keep scripts in Unix LF line endings and check that `shellcheck` is available on each machine.

### 5. Manual side-effect and review checks

Read your source and confirm there are no account-management commands, privilege elevation, code execution from input, file writes, permission changes, or system configuration changes. Confirm every action is simulated, every required output operation is checked, validation precedes reporting, execution stops immediately after a failed write, and error messages go to stderr. Check that the script preserves unusual usernames without invoking or expanding them. Automated tests are not proof that every write is checked or that no side effects exist.

### 6. Git submission

On your **personal workstation**, from the repository root, create and switch to the focused branch if it does not yet exist:

```bash
git switch -c lesson-14-account-action-selector
git status
```

`git switch -c` creates and switches to the named branch; `git status` shows working-tree and staging changes. If the branch already exists, use `git switch lesson-14-account-action-selector` instead. Review your own changes, then stage only your exercise and commit it:

```bash
git diff -- 03-exercises/session-02/account_action_selector.sh
git add -- 03-exercises/session-02/account_action_selector.sh
git diff --cached -- 03-exercises/session-02/account_action_selector.sh
git commit -m "Add simulated account action selector"
git push -u origin lesson-14-account-action-selector
```

`git diff -- PATH` shows tracked unstaged changes (a new untracked file is not shown until staged); `git add -- PATH` stages only that path, and `git diff --cached -- PATH` reviews staged content. `git commit -m` records the staged changes with a message. `git push -u origin BRANCH` pushes the branch to the `origin` remote and records its upstream; confirm `origin` is **your personal GitHub fork** before pushing (`git remote -v` shows fetch/push URLs). Do not stage unrelated work.

On the **Linux lab**, use your personal fork's clone and check out the same branch:

```bash
git fetch origin
git switch lesson-14-account-action-selector
git pull --ff-only
git status
```

`fetch` downloads remote references, `switch` selects the branch, and `pull --ff-only` updates it only when a fast-forward is possible; it refuses a divergent merge. If the local branch does not exist, `git switch -c lesson-14-account-action-selector --track origin/lesson-14-account-action-selector` creates it tracking the fetched branch. `--track` sets its upstream. Run all validation again in the lab. Resolve conflicts or missing access with your instructor rather than discarding work.

## Acceptance criteria

- Exact argument count and field validation contract, diagnostics, ordering, and statuses.
- All five actions selected with `case`; no extra or case-insensitive action accepted, including when `nocasematch` is inherited.
- A nonempty username is preserved literally; validation and reporting use reusable functions.
- No success output until validation succeeds, and failed output operations stop with nonzero status.
- Simulation only: no account, file, permission, or configuration changes and no execution of input.
- Syntax, ShellCheck, all 57 runtime cases, Linux execution, manual review, and Git submission completed.

## Reflection questions

1. Why check argument count first?
2. Does `''` count as an argument?
3. Why is a space-only username valid here?
4. Why is a space-only action invalid?
5. Why is `Lock` invalid?
6. How would `nocasematch` affect your design?
7. Why is a default branch useful?
8. Why must the default come last?
9. How are both field errors collected without a success report?
10. Which diagnostic appears first when both fields are invalid?
11. Why should validation and reporting be functions?
12. What happens when stdout is closed?
13. What happens when stderr is closed?
14. Why is `%s` safer than putting the username in a format string?
15. Why do quotes and backslashes remain data?
16. What does a leading hyphen mean in this exercise?
17. Why does the harness test a substitution-looking username?
18. What can automated tests not prove about side effects?
19. Why repeat the tests in a Linux lab?
20. What would be required before a future real administrative action?

## Copilot learning prompts

Ask for explanations or feedback, not the finished script:

1. Help me turn the contract into pseudocode without writing the solution.
2. Explain how `$#` distinguishes missing from empty arguments.
3. Give me a hint for an exact case allowlist.
4. Explain how to collect two validation errors in order.
5. Review my own validation function for missing error checks.
6. Explain how to return a validation status to a caller.
7. Explain fixed `printf` formats with literal special characters.
8. Help me reason about a username containing a newline.
9. Explain why closed stdout must cause failure.
10. Help me interpret a harness byte mismatch without changing my code.
11. Review my script for accidental side effects, without implementing it.
12. Explain how my branch moves from workstation to fork to lab.
