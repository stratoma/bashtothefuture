# Case Statements

## 1. Introduction

A Bash `case` statement selects a branch by comparing one value with shell patterns. It is useful when an administrator must choose among several named actions. This lesson uses fictional, simulated requests only: no example changes accounts or system configuration.

Required: participate in the demonstrations, run the examples, and complete the [exercise](exercises/README.md). Advanced terminators are optional independent learning.

## 2. Learning objectives

You can:

- Explain the purpose of `case` and choose it or `if`/`elif`/`else` appropriately.
- Write `case`, `in`, patterns, `)`, `;;`, and `esac`; select exact strings and alternatives with `|`.
- Match `*`, `?`, and character classes; explain shell patterns versus regular expressions.
- Explain first-match ordering, case sensitivity, and the default `*)` branch.
- Handle empty, unsupported, interactive, and command-line inputs.
- Put selection in functions, report errors on stderr, and propagate exit statuses and output failures.
- Design safe simulated administrative action selection.
- Optionally explain `;&` and `;;&` and their Bash 4.0 requirement.

## 3. Why this matters to a Linux System Administrator

Administrative tools often accept a small set of explicit actions. A visible allowlist makes unsupported requests fail safely instead of falling into an unintended operation. Exact matching, validation, meaningful exit statuses, and preserving input protect the operator's intent. A selection is not authorization: real tools need additional checks before any system change.

## 4. Real-world scenario

An operations team receives a fictional action and account label for review. A dispatcher distinguishes a report from a requested account change. For this lesson it prints a simulation only; it does not inspect or modify accounts. Before running each example, predict its output and status.

## 5. Detailed technical explanation

`case WORD in` expands WORD once, then tests patterns in source order. The first matching pattern selects its body. With the normal `;;` terminator, Bash leaves the entire `case`; later matches do not run. If no pattern matches and no default exists, no body runs and `case` normally returns status 0. Put specific patterns before broad ones, and use `*)` last for unsupported input. `*` also matches an empty string, so use `''` first when empty input needs a distinct diagnostic.

Patterns are **shell patterns**, not regular expressions. `*` matches any sequence (including zero characters), `?` matches one character, and `[abc]` matches one character from the listed set. For example `OPS-*` matches `OPS-` and `OPS-42`; `desk-?` matches `desk-A` but not `desk-AB`; `P[0123]` matches `P2`. In a regular expression, `*` repeats the preceding expression; that is not its meaning here. These are string matches, not filesystem searches or pathname expansion. Bracket ranges and named character classes can depend on locale; explicit digits are used here.

Patterns are normally case-sensitive: `report` does not match `Report`. When Bash's `nocasematch` option is enabled, it makes `case` patterns and string pattern comparisons such as `[[ "$request" == report ]]` case-insensitive; it also affects `[[ STRING =~ REGEX ]]`, where `=~` tests a regular expression. In Bash 4 and newer, `BASHOPTS` lists enabled shell options; exporting it passes those settings to a child Bash. Bash 3.2 does not support this inheritance, but startup files can still enable the option. Examples that depend on letter case check `shopt -u nocasematch` before matching; example 02 needs it for both its conditional and its `case`. Examples 11 and 15 use only fixed numeric or lowercase inputs, so their demonstrated outcomes do not depend on letter case. A literal `*` in input remains data: it is not reinterpreted as a pattern or executed. Quoting the selected value and variable expansions preserves spaces, quotes, backslashes, newlines, and wildcard characters. Use a constant `printf` format and pass input as an argument, not as the format string or shell code.

Use `case` for readable selection among many patterns on one value. Use `if`/`elif`/`else` for unrelated conditions, numeric comparisons, file tests, or combining conditions; see [Lesson 05](../05-conditional-statements/README.md) and [Lesson 06](../06-string-test-operators/README.md). An empty string differs from whitespace-only text. `read` accepts one line; `IFS= read -r` preserves leading/trailing whitespace and backslashes. A nonzero `read` status can mean EOF or input error; example 11 rejects even a partial line at EOF and stops rather than looping.

Validate `$#` before accessing required arguments, then validate each value before producing a success report. See [Lesson 13](../13-positional-parameters/README.md). Functions receive their own arguments and can `return` a status; the caller checks it, as in [Lesson 11](../11-functions-variable-scope/README.md). A successful output write normally returns 0; a failed write must stop the script with nonzero status. Diagnostics belong on stderr, not stdout. Status meanings 1 and 2 in this lesson are a documented convention, not a universal rule.

**Optional independent learning — advanced terminators:** Bash 4.0 introduced `;&` and `;;&`. `;&` executes the next branch body without testing its pattern. `;;&` resumes testing subsequent patterns and can execute a later matching body. Neither is needed for the exercise. Older Bash must not parse these tokens: example 15 first checks `BASH_VERSINFO`, then supplies the syntax through a quoted heredoc to a child of the same Bash only if supported. The parent parses the heredoc as data. A child failure is reported.

## 6. Syntax breakdown

```bash
case "$action" in
    report) printf '%s\n' 'Simulation: report' || exit 1 ;;
    lock|unlock) printf '%s\n' 'Simulation: change' || exit 1 ;;
    '') printf '%s\n' 'ERROR: empty action' >&2 || exit 1; exit 1 ;;
    *) printf '%s\n' 'ERROR: unsupported action' >&2 || exit 1; exit 1 ;;
esac
```

`case` begins selection, `"$action"` supplies the quoted value, and `in` starts the pattern list. Each `)` ends a pattern list and starts its commands. `|` means alternatives **within a pattern list**, not a pipe here. `;;` ends a branch and exits selection; `esac` ends the statement. The `''` pattern is an empty string, while `*)` is the catch-all. `|| exit 1` exits if output fails; the following `; exit 1` makes the error branch fail even when writing its diagnostic succeeds.

## 7. Command, operator, and special syntax explanations

| Element | Purpose |
|---|---|
| `#!/usr/bin/env bash` | Shebang: `env` finds `bash` on `PATH` when the file is executed directly. Running `bash FILE` explicitly chooses the `bash` found by the shell. |
| `name=value`, `$name`, `"$name"` | Assign a value, expand it, and preserve the expansion as one argument. Quotes do not execute its contents. |
| `${1-report}`, `${1-}` | Expand positional argument 1, using `report` or an empty string only if it is **unset**, not when supplied empty. |
| `$1`, `$2`, `$#` | First and second arguments and argument count; function arguments are local to the function call. |
| `if`, `then`, `elif`, `else`, `fi` | Test a command's status and select commands. `[[ ... ]]` is a Bash conditional; `==` compares strings, `-z` tests an empty string, and `-ne` compares integers for inequality. |
| `printf FORMAT ARGUMENT...` | Write formatted output; `%s` inserts a string and `\n` adds a newline. A fixed format keeps input literal. |
| `>&2` | Redirect output to file descriptor 2 (stderr); stdout is descriptor 1 and stdin is descriptor 0. |
| `\|\|`, `;` | Run the right command after failure; separate commands on one line. Neither is the `\|` pattern separator. |
| `exit N`, `return N` | Exit the current shell or return from a function with status N. `0` indicates success, nonzero failure. |
| `IFS= read -r selection` | Temporarily set the input field separator empty for `read`; `-r` keeps backslashes literal and `selection` receives the line. |
| `shopt -u nocasematch` | Disable Bash's case-insensitive matching option (`-u` unsets it); the examples check its status and report failure. |
| `(( BASH_VERSINFO[0] < 4 ))` | Arithmetic test of the running Bash's major version. `BASH_VERSINFO` is a Bash-provided version array; index `0` is the major version. |
| `"$BASH" <<'ADVANCED_CASE'` | Run the current Bash executable with a heredoc as stdin. The quoted delimiter prevents expansion by the parent; the matching delimiter ends the input. |
| `:` | Bash builtin that succeeds without doing work, used after a successful child. |

`case` returns the status of the last command executed in the selected branch, or zero if nothing matched. Do not rely on this as validation without an explicit failing default. Review [Lesson 09](../09-exit-status-codes/README.md) and [Lesson 10](../10-standard-streams-pipes-redirection/README.md) for statuses and streams.

## 8. Practical examples

Run from the repository root with `bash` followed by the path; quote user-supplied arguments. Examples with a default use it only if the first argument is omitted. Each checks output operations; an unsupported value produces a diagnostic and nonzero status. The menu reads one selection and exits.

| Example | Concept and sample invocation |
|---|---|
| [01](examples/01-basic-case-statement.sh) | Exact strings: `bash 01-lessons/bash/14-case-statements/examples/01-basic-case-statement.sh lock` |
| [02](examples/02-case-versus-if-elif.sh) | `if` versus `case`: run with `report`. |
| [03](examples/03-multiple-patterns.sh) | Alternatives: run with `status`, `report`, or `lock`. |
| [04](examples/04-default-case.sh) | Default rejection: run with `unknown`. |
| [05](examples/05-wildcard-patterns.sh) | `*`: run with `OPS-104` and `OPS-`. |
| [06](examples/06-single-character-patterns.sh) | `?`: compare `desk-A` and `desk-AB`. |
| [07](examples/07-character-class-patterns.sh) | `[0123]`: compare `P2` and `P9`. |
| [08](examples/08-pattern-matching-order.sh) | First-match order: compare `OPS-urgent` and `OPS-123`. |
| [09](examples/09-case-sensitive-matching.sh) | Case sensitivity: compare `report` and `Report`. |
| [10](examples/10-empty-input-validation.sh) | Empty versus unsupported: compare `''` and `unknown`. |
| [11](examples/11-interactive-menu.sh) | Read one menu selection; try `1`, an empty line, an invalid value, and EOF. |
| [12](examples/12-command-line-action-selection.sh) | Argument count and action selection: try `report` and no arguments. |
| [13](examples/13-case-statements-in-functions.sh) | Selection in a function: try `review` and `unknown`. |
| [14](examples/14-case-exit-status-handling.sh) | Function return status: try `report` and `unknown`. |
| [15](examples/15-advanced-case-terminators.sh) | Optional Bash 4.0+ child demonstration of `;&` and `;;&`. |
| [16](examples/16-administrative-action-workflow.sh) | Safe workflow: pass `inspect 'Team A'`; no account commands are run. |

For examples 02–16, use the same path prefix as example 01 and substitute the linked filename; quote `''`, wildcard characters, or values with spaces.

## 9. Expected output

Run these complete invocations from the repository root. Unless stdin is explicitly piped in, these examples do not read it. In the tables, **empty** means no bytes and `<br>` separates output lines; every shown output line ends in a newline. Statuses assume successful output writes. `printf` produces the indicated piped bytes; `|` connects its stdout to the script's stdin. In a pipeline, the displayed status is the script's status (the last command). Examples 12 and 16 require command-line arguments; the other noninteractive examples accept the shown argument or need none.

### 01. Basic case

| Invocation | stdout | stderr | Status |
|---|---|---|---:|
| `bash 01-lessons/bash/14-case-statements/examples/01-basic-case-statement.sh lock` | Lock requested (simulation). | empty | 0 |
| `bash 01-lessons/bash/14-case-statements/examples/01-basic-case-statement.sh unknown` | empty | ERROR: unsupported request: unknown | 1 |

### 02. Case versus if/elif

| Invocation | stdout | stderr | Status |
|---|---|---|---:|
| `bash 01-lessons/bash/14-case-statements/examples/02-case-versus-if-elif.sh report` | Both selectors accepted: report | empty | 0 |
| `bash 01-lessons/bash/14-case-statements/examples/02-case-versus-if-elif.sh Report` | empty | ERROR: unsupported request. | 1 |

### 03. Multiple patterns

| Invocation | stdout | stderr | Status |
|---|---|---|---:|
| `bash 01-lessons/bash/14-case-statements/examples/03-multiple-patterns.sh status` | Read-only review selected. | empty | 0 |
| `bash 01-lessons/bash/14-case-statements/examples/03-multiple-patterns.sh lock` | Account change simulation selected. | empty | 0 |

### 04. Default case

| Invocation | stdout | stderr | Status |
|---|---|---|---:|
| `bash 01-lessons/bash/14-case-statements/examples/04-default-case.sh review` | Review selected. | empty | 0 |
| `bash 01-lessons/bash/14-case-statements/examples/04-default-case.sh unknown` | empty | ERROR: unsupported action: unknown | 1 |

### 05. Wildcard patterns

| Invocation | stdout | stderr | Status |
|---|---|---|---:|
| `bash 01-lessons/bash/14-case-statements/examples/05-wildcard-patterns.sh OPS-104` | Operations ticket: OPS-104 | empty | 0 |
| `bash 01-lessons/bash/14-case-statements/examples/05-wildcard-patterns.sh DEV-1` | empty | ERROR: expected an OPS- ticket. | 1 |

### 06. Single-character patterns

| Invocation | stdout | stderr | Status |
|---|---|---|---:|
| `bash 01-lessons/bash/14-case-statements/examples/06-single-character-patterns.sh desk-A` | Single-character desk label: desk-A | empty | 0 |
| `bash 01-lessons/bash/14-case-statements/examples/06-single-character-patterns.sh desk-AB` | empty | ERROR: expected desk- followed by one character. | 1 |

### 07. Character classes

| Invocation | stdout | stderr | Status |
|---|---|---|---:|
| `bash 01-lessons/bash/14-case-statements/examples/07-character-class-patterns.sh P2` | Supported priority: P2 | empty | 0 |
| `bash 01-lessons/bash/14-case-statements/examples/07-character-class-patterns.sh P9` | empty | ERROR: expected P0, P1, P2, or P3. | 1 |

### 08. Pattern order

| Invocation | stdout | stderr | Status |
|---|---|---|---:|
| `bash 01-lessons/bash/14-case-statements/examples/08-pattern-matching-order.sh OPS-urgent` | Specific urgent ticket branch. | empty | 0 |
| `bash 01-lessons/bash/14-case-statements/examples/08-pattern-matching-order.sh OPS-123` | General operations ticket branch. | empty | 0 |

### 09. Case sensitivity

| Invocation | stdout | stderr | Status |
|---|---|---|---:|
| `bash 01-lessons/bash/14-case-statements/examples/09-case-sensitive-matching.sh report` | Lowercase report accepted. | empty | 0 |
| `bash 01-lessons/bash/14-case-statements/examples/09-case-sensitive-matching.sh Report` | empty | ERROR: action must be lowercase report. | 1 |

### 10. Empty input

| Invocation | stdout | stderr | Status |
|---|---|---|---:|
| `bash 01-lessons/bash/14-case-statements/examples/10-empty-input-validation.sh report` | Report selected. | empty | 0 |
| `bash 01-lessons/bash/14-case-statements/examples/10-empty-input-validation.sh ''` | empty | ERROR: action is empty. | 1 |
| `bash 01-lessons/bash/14-case-statements/examples/10-empty-input-validation.sh unknown` | empty | ERROR: unsupported action. | 1 |

### 11. Interactive menu

No command-line arguments are required. Every case first writes `1) Review  2) Quit` and `Selection:` as two stdout lines. The table shows any additional stdout and the complete stderr. `printf ''` sends immediate EOF; `printf '1'` sends a partial line followed by EOF, without a terminating newline.

| Invocation | Additional stdout | stderr | Status |
|---|---|---|---:|
| `printf '1\n' \| bash 01-lessons/bash/14-case-statements/examples/11-interactive-menu.sh` | Review selected (simulation). | empty | 0 |
| `printf '2\n' \| bash 01-lessons/bash/14-case-statements/examples/11-interactive-menu.sh` | Quit selected. | empty | 0 |
| `printf '9\n' \| bash 01-lessons/bash/14-case-statements/examples/11-interactive-menu.sh` | empty | ERROR: invalid selection: 9 | 1 |
| `printf '\n' \| bash 01-lessons/bash/14-case-statements/examples/11-interactive-menu.sh` | empty | ERROR: selection is empty. | 1 |
| `printf '' \| bash 01-lessons/bash/14-case-statements/examples/11-interactive-menu.sh` | empty | ERROR: could not read a complete selection (EOF or input error). | 1 |
| `printf '1' \| bash 01-lessons/bash/14-case-statements/examples/11-interactive-menu.sh` | empty | ERROR: could not read a complete selection (EOF or input error). | 1 |

### 12. Command-line action

Exactly one action argument is required.

| Invocation | stdout | stderr | Status |
|---|---|---|---:|
| `bash 01-lessons/bash/14-case-statements/examples/12-command-line-action-selection.sh report` | Selected: report (simulation) | empty | 0 |
| `bash 01-lessons/bash/14-case-statements/examples/12-command-line-action-selection.sh` | empty | ERROR: expected one action. | 2 |
| `bash 01-lessons/bash/14-case-statements/examples/12-command-line-action-selection.sh unknown` | empty | ERROR: unsupported action. | 1 |

### 13. Function selection

| Invocation | stdout | stderr | Status |
|---|---|---|---:|
| `bash 01-lessons/bash/14-case-statements/examples/13-case-statements-in-functions.sh review` | Review category: review | empty | 0 |
| `bash 01-lessons/bash/14-case-statements/examples/13-case-statements-in-functions.sh unknown` | empty | ERROR: unsupported request. | 1 |

### 14. Exit statuses

| Invocation | stdout | stderr | Status |
|---|---|---|---:|
| `bash 01-lessons/bash/14-case-statements/examples/14-case-exit-status-handling.sh report` | Action accepted (simulation). | empty | 0 |
| `bash 01-lessons/bash/14-case-statements/examples/14-case-exit-status-handling.sh unknown` | empty | ERROR: action rejected. | 1 |

### 15. Optional advanced terminators

No arguments or stdin are required. On Bash 4.0 or newer:

```bash
bash 01-lessons/bash/14-case-statements/examples/15-advanced-case-terminators.sh
```

stdout is exactly:

```text
Matched report; execute next branch.
Next body ran without testing lock.
Matched report; test remaining patterns.
Later r* pattern matched.
```

stderr is empty and status is 0. On a machine where `/bin/bash` is Bash 3.2, this alternative:

```bash
/bin/bash 01-lessons/bash/14-case-statements/examples/15-advanced-case-terminators.sh
```

produces empty stdout, stderr `ERROR: this optional demonstration requires Bash 4.0 or newer.` followed by a newline, and status 1. If `/bin/bash` is newer, it instead produces the four lines above.

### 16. Administrative workflow

Exactly two arguments, action and label, are required; both branches simulate requests.

| Invocation | stdout | stderr | Status |
|---|---|---|---:|
| `bash 01-lessons/bash/14-case-statements/examples/16-administrative-action-workflow.sh inspect 'Team A'` | Inspect request: Team A<br>Mode: SIMULATION | empty | 0 |
| `bash 01-lessons/bash/14-case-statements/examples/16-administrative-action-workflow.sh inspect` | empty | ERROR: expected ACTION and LABEL. | 2 |
| `bash 01-lessons/bash/14-case-statements/examples/16-administrative-action-workflow.sh unknown 'Team A'` | empty | ERROR: unsupported action. | 1 |

## 10. Required live classroom demonstrations

**15-minute plan:**

1. **0–3 min:** Predict example 01 for `lock` and an unknown action. Explain `case`, `in`, `)`, `;;`, `esac`, status, and stderr.
2. **3–6 min:** Compare example 02 with 03; explain why `|` groups alternatives and why conditions on different values may favor `if`.
3. **6–9 min:** Run examples 05–08 with the values above. Predict wildcard lengths and why the specific first match wins.
4. **9–12 min:** Compare `report` and `Report`, then empty and unsupported input. Run menu 11 with `1`, blank input, invalid input, and EOF (Ctrl-D on an empty line).
5. **12–15 min:** Run examples 12 and 16, inspect status with `printf 'Status: %s\n' "$?"`, and trace validation before simulation. `$?` is the immediately preceding command's status.

## 11. Common mistakes

- Omitting `;;`, `)` or `esac` causes syntax errors or unintended control flow.
- Placing `*)` first hides every later branch, including empty input.
- Treating `*` as a regular-expression repetition operator misunderstands the match.
- Assuming matching ignores letter case or forgetting `nocasematch` may change it.
- Running a user-supplied string as a command, or using it as a `printf` format, is unsafe.
- Checking only one field or printing a success report before all validation allows invalid requests to appear valid.
- Ignoring failed `read`, function, or output operations can make failure look successful.

## 12. Troubleshooting

- Syntax error: run `bash -n FILE`; check each `)` and `;;` and the final `esac`.
- Unexpected pattern: inspect branch order, the precise input including whitespace, and `nocasematch`.
- Menu stops on EOF: this is intentional; send a complete line followed by newline.
- Missing diagnostic: check `>&2`; an unavailable or closed stream makes a write fail.
- `;&` syntax error: check `bash --version`; macOS system Bash is commonly 3.2. Run example 15 with a separately installed Bash 4.0+.
- Unexpected behavior across machines: inspect the actual Bash version and locale; use the Linux lab for the required final run.

## 13. Student exercise

Independently design `03-exercises/session-02/account_action_selector.sh` using the [exercise contract and hints](exercises/README.md). It accepts exactly an action and username, validates both, and reports a simulation. Do not copy a complete solution or perform any account changes.

## 14. Validation instructions

Follow the exercise's separate syntax, ShellCheck, 57-case runtime harness, Linux, Git submission, and manual side-effect checks. From the repository root, `bash -n FILE` checks syntax without executing; `shellcheck FILE` analyzes common shell problems; `bash 01-lessons/bash/14-case-statements/exercises/validate.sh` runs the isolated exact-output harness after you create the student file. A missing ShellCheck is a prerequisite to resolve, not a pass.

## 15. Acceptance criteria

- All five supported lowercase actions and any nonempty username produce the exact four-field report and status 0, even when `nocasematch` is inherited; uppercase and mixed-case actions remain invalid.
- Count errors and field errors produce the specified stderr, empty stdout, and statuses; both field errors appear in order.
- Validation uses `case` and reusable validation and reporting functions before any success output.
- Input is preserved as data, all actions are simulations, and required output failures stop execution.
- Syntax, ShellCheck, all 57 harness cases, RHEL-compatible lab, Git submission, and manual side-effect checks are completed as specified in the exercise.

## 16. Knowledge check

1. What problem does `case` solve?
2. When is `if` clearer than `case`?
3. What value does `case` examine?
4. What do `in` and `esac` mark?
5. What does `)` mark?
6. What does `;;` do?
7. What does `|` mean between patterns?
8. What does `*` match?
9. What does `?` match?
10. What does `[0123]` match?
11. How does shell `*` differ from regex `*`?
12. What does `*)` do?
13. Why put the default last?
14. What happens if two patterns match?
15. What happens when no pattern matches and there is no default?
16. How do you distinguish empty from unsupported input?
17. Is whitespace-only input empty?
18. Does `report` match `Report` by default?
19. What effect does `nocasematch` have?
20. Why quote input expansions?
21. Why use `%s` rather than input as a format?
22. What does `IFS= read -r` preserve?
23. What does the menu do on EOF?
24. Why check argument count before `$1` and `$2`?
25. What does `$#` count?
26. Why validate all fields before reporting success?
27. What is the difference between `return` and `exit`?
28. Which stream should diagnostics use?
29. Why check a failed output write?
30. Why is selecting an action not permission to change an account?
31. How does `;&` differ from `;;`?
32. How does `;;&` differ from `;&`?
33. Why isolate advanced syntax from older Bash's parser?
34. What Bash version first supports both advanced terminators?

## 17. Copilot learning prompts

Ask for explanations and hints, not a completed exercise:

1. Explain `case` using a fictional service request.
2. Compare `case` and `if` for selecting a single action.
3. Explain `;;` without writing the exercise.
4. Give a new example of multiple patterns with `|`.
5. Explain how `*`, `?`, and `[abc]` differ.
6. Contrast shell patterns with regular expressions.
7. Help me reason about a broad pattern placed before a specific one.
8. Explain how `nocasematch` affects matching.
9. Give hints for handling an empty line and EOF from `read`.
10. Explain why a constant `printf` format matters.
11. Help me trace a function's failure status.
12. Explain the compatibility strategy for `;&` and `;;&`.

## 18. Git checkpoint

Use the [exercise Git workflow](exercises/README.md#git-submission) on the focused `lesson-14-account-action-selector` branch: personal workstation → personal GitHub fork → Linux lab. The branch is a student instruction, not a branch created by this lesson. Git supports reviewing Bash changes; it is not a separate Git course.

## 19. Connection to `poofuser.sh`

Case selection can dispatch validated modes in future scripts, but this lesson does not implement the Session 2 milestone `process_args.sh` or `poofuser.sh`. Next, [Lesson 15: Getopts](../15-getopts/README.md) introduces option parsing, [Lesson 16: OPTIND, Arithmetic, and Shift](../16-optind-arithmetic-shift/README.md) tracks parsing state, and [Lesson 17: For and While Loops](../17-for-and-while-loops/README.md) handles repeated inputs. Final-project operations require their own privilege, account, and archive checks; simulation is not authorization.

## 20. Lesson summary

Select one value with ordered shell patterns, end ordinary branches with `;;`, reject unexpected input, and check errors. Preserve supplied data, validate before reporting, and keep administrative actions simulated until a later, separately verified design.

**Compatibility:** RHEL, Rocky Linux, AlmaLinux, and CentOS Stream lab systems provide Bash; verify the installed version. macOS may default to Bash 3.2, so required ordinary `case` examples work there but example 15 requires a newer Bash. Windows Git Bash supplies Bash in an emulated environment: use Unix-style line endings, verify the version, and repeat required testing in the RHEL-compatible Linux lab. ShellCheck is a separate tool and may need installation according to local policy.
