# Positional Parameters

## 1. Introduction

Positional parameters are the numbered values a Bash script or function receives from its caller. They let a Linux administrator supply a username, path, department, or report label without hard-coding it into a script. This lesson builds on [Lesson 11: Functions and Variable Scope](../11-functions-variable-scope/README.md) and [Lesson 12: Root Privileges and UID Validation](../12-root-privileges-uid-validation/README.md).

The required classroom work is the demonstrations and the student exercise in this lesson. Optional independent learning is labelled separately. The exercise is a fictional report only: it must not create accounts, change files, or perform administrative operations.

## 2. Learning objectives

By the end of this lesson, students can:

- Explain the difference between `$0`, `$1` through `$9`, `${10}`, `${11}`, and `$#`.
- Explain how quoted `"$@"`, quoted `"$*"`, and unquoted expansions handle argument boundaries.
- Distinguish an argument that was not supplied from an explicitly empty argument.
- Use the six default, presence, and required-value parameter expansions safely.
- Validate argument counts and contents, then return useful status codes.
- Use `shift` only after confirming enough positional parameters are available.
- Explain how a function receives and restores its own positional parameters.
- Forward arguments without losing spaces, empty values, or literal special characters.
- Design a fictional administration preflight that treats input as data and makes no changes.

## 3. Why this matters to a Linux System Administrator

Administrative work often has to apply the same reviewed procedure to different users, directories, or service names. Positional parameters make a script reusable, while careful validation prevents a missing or malformed value from being mistaken for a valid target. Correct quoting preserves exactly what the operator supplied; correct status handling lets another script or a scheduled job tell success from failure.

An unquoted path containing spaces can become several arguments. A wildcard can expand into file names. An empty field can disappear or shift later values into the wrong role. Those mistakes are especially risky when a script eventually manages accounts or archives. Lesson 13 therefore practices these mechanics with fictional reporting rather than destructive commands.

## 4. Real-world scenario

An IT operations team receives a fictional request to prepare a backup-plan review. Each request supplies a source label and destination label, and may optionally include the responsible department. The review tool must reject missing or empty required values, use a default department only when the optional value is omitted, and preserve spaces in labels exactly. It prints a review-only report and never reads, copies, or changes files.

This scenario rehearses argument handling that will later support `poofuser.sh` without implementing account deletion or other destructive behavior in this lesson.

## 5. Detailed technical explanation

### Script positional parameters

When Bash starts `script.sh alpha 'two words'`, it sets `$0` to the script invocation name, `$1` to `alpha`, `$2` to `two words`, and `$#` to `2`. `$0` is not counted in `$#`. It often contains the path used to invoke the script, but it is not guaranteed to be an absolute path.

Parameters `$1` through `$9` refer to the first nine arguments. For a parameter with two or more digits, braces are required: `${10}` is argument ten and `${11}` is argument eleven. `$10` is parsed as `$1` followed by the literal character `0`; it is not argument ten.

`$#` is the current number of positional parameters. It is the first check to use when the script requires an exact or bounded number of values. An explicitly supplied empty value still counts as an argument:

```bash
bash report.sh ''
```

In this invocation `$#` is `1`, while `$1` is an empty string.

### Preserving argument boundaries

The difference between `"$@"` and `"$*"` matters when forwarding or displaying arguments:

| Expansion | Meaning inside double quotes |
|---|---|
| `"$@"` | One word for each positional parameter, preserving each argument boundary. With no parameters, it expands to no words. |
| `"$*"` | One word containing all parameters joined by the first character of `IFS`. With no parameters, it is one empty word. |

`IFS` is Bash's Internal Field Separator. By default, its characters are space, tab, and newline. Quoted `"$*"` joins arguments with the first character of `IFS` (normally a space). If `IFS` is unset, quoted `"$*"` also uses a space; if `IFS` is set to the empty string, it joins arguments with no separator. Example 05 demonstrates zero arguments, one empty argument, multiple values, spaces within arguments, default/unset/empty/custom IFS behavior, and that its local custom IFS does not change the caller's value.

Unquoted `$@` or `$*` undergoes word splitting and pathname expansion after parameter expansion. For example, an argument containing `two words` can split into two words, and a literal `*.log` can expand to matching file names. Example 06 demonstrates those unsafe transformations only in a controlled temporary directory and removes its fixture. In real scripts, forward arguments with `"$@"`.

### Supplied, empty, and nonempty values

The number of arguments tells whether an argument was supplied; the value tells whether it is empty:

```bash
if [[ "$#" -ge 1 ]]; then
    first_argument=$1
fi

if [[ -z "${1-}" ]]; then
    printf '%s\n' 'Argument 1 is empty or not supplied.'
fi
```

`[[ -v 1 ]]` checks whether positional parameter 1 is set in Bash 4.2 and newer. Example 07 checks the Bash version before using it and shows `$#` as the portable fallback for determining whether the first argument was supplied. `[[ -z STRING ]]` is true when a value has zero length; `[[ -n STRING ]]` is true when it has nonzero length. These complementary tests classify empty versus nonempty values, but whitespace-only text is still nonempty. Quote the expansion so the test handles empty values and spaces predictably:

```bash
if [[ -z "$value" ]]; then
    printf '%s\n' 'empty'
elif [[ -n "$value" ]]; then
    printf '%s\n' 'nonempty'
fi
```

Do not silently treat an empty required value as a valid identifier or path. Conversely, do not trim whitespace unless the requirements explicitly say whitespace-only data is invalid; trimming changes the caller's input.

### Default, presence, and required-value expansions

The six forms below behave differently for an unset parameter, a parameter set to an empty string, and a parameter set to `ready`. “Empty string” means the expansion contributes no characters; the table uses `(empty)` to make that visible.

| Form | Unset | Set but empty | Set to `ready` |
|---|---|---|---|
| `${1-DEFAULT}` | `DEFAULT` | `(empty)` | `ready` |
| `${1:-DEFAULT}` | `DEFAULT` | `DEFAULT` | `ready` |
| `${1+VALUE}` | `(empty)` | `VALUE` | `VALUE` |
| `${1:+VALUE}` | `(empty)` | `(empty)` | `VALUE` |
| `${1?MESSAGE}` | Error; shell stops in noninteractive use | `(empty)` | `ready` |
| `${1:?MESSAGE}` | Error; shell stops in noninteractive use | Error; shell stops in noninteractive use | `ready` |

The `+` and `:+` rows explicitly expand to an empty string when their condition is not satisfied. Without a colon, the condition tests whether the parameter is unset; with a colon, it tests whether the parameter is unset or empty. Thus `${3-onboarding}` supplies `onboarding` only when argument 3 is omitted, while `${3:-onboarding}` also supplies it for an explicit empty argument.

`${parameter?MESSAGE}` and `${parameter:?MESSAGE}` report an error and terminate a noninteractive shell when their respective conditions fail. An interactive shell does not necessarily terminate; the expansion fails in its command context and the interactive shell can continue. Example 11 checks each behavior in a dedicated noninteractive child Bash process.

Expansion and assignment are different operations. `${3-onboarding}` expands to a value but does not assign that value to argument 3. `${name:=WORD}` can assign a default to an assignable named variable when it is unset or empty. Positional parameters cannot be assigned this way; to keep a default in a variable, use an assignment such as `request_type=${3-onboarding}`.

### Required-value expansions

Required-value expansions are useful when immediate noninteractive termination is intended. They are less suitable when a script must choose its own status, print a usage message, or validate several fields before deciding what to do. Example 11 verifies the expected status, stdout, and controlled diagnostic for each child; an unrelated child failure cannot satisfy an expected expansion-error assertion.

### Validation and exit statuses

Validate the argument count before reading fields whose presence is required. Then validate field content. A common classroom contract is:

| Status | Meaning |
|---:|---|
| `0` | Valid request completed |
| `1` | A supplied value failed content validation |
| `2` | The invocation used the wrong number of arguments |

These are script-defined meanings, not universal Bash meanings. Keep the contract documented and consistent. Use standard output for normal reports and standard error for diagnostics. A failed `printf` must not be followed by a success message or later operation; check its status and stop or return immediately.

For reusable functions, `return STATUS` reports a result to the caller. It does not terminate the whole script. The top-level caller decides whether to continue and what final status to use. `exit STATUS` terminates the current shell process.

### `shift` and function parameters

`shift` removes the first positional parameter from the current positional-parameter list. `shift 2` removes the first two. The remaining values move down: the former `$3` becomes `$1`, and `$#` decreases by two. `$0` does not change.

Before `shift 2`, verify that at least two parameters exist. Otherwise Bash reports an error and returns nonzero. Example 13 checks the count and returns a documented status instead of attempting an invalid shift. `shift` is introduced here as a single safe operation; parsing option loops and `getopts` are taught later.

When a function is called as `my_function "$@"`, it receives its own positional parameters for the duration of that call. The caller's `$1`, `$2`, and `$#` are restored after the function returns. A function's `$0` still refers to the script or shell invocation, not the function name. Bash provides `FUNCNAME` for function names; Example 14 uses it to make the distinction visible.

### Safe argument forwarding and administration boundaries

Pass a caller's entire argument list with `some_function "$@"` or `command "$@"`; do not use unquoted `$@` or `eval`. `eval` parses text as shell code and is not appropriate for forwarding ordinary user input.

Quoting prevents word splitting and wildcard expansion, but a receiving command may still interpret an argument beginning with `-` as an option. Where that command documents support for `--`, put it before user-supplied operands. `--` is not universal; confirm the target utility's interface. Never turn a label or path into a command with `eval`.

The Lesson 13 examples use `printf`, local variables, and a controlled temporary fixture. Example 16 prints a fictional read-only backup plan. It does not inspect or change the paths supplied as arguments.

In Example 06, `shopt -s nullglob` makes an unmatched wildcard disappear instead of remaining literal; `shopt -u failglob` prevents an unmatched pattern from aborting the shell. The script disables `nocaseglob`, `dotglob`, `globstar`, and `extglob` so the fixture uses straightforward, case-sensitive `*.log` matches without dotfiles, recursive matching, or extended patterns. `GLOBIGNORE=''` removes inherited ignored patterns, and `set +f` turns pathname expansion back on if the current Bash had disabled it with `set -f` (`-f` disables pathname expansion; `+f` reenables it). These settings live only in the demonstration subshell.

## 6. Syntax breakdown

```bash
script.sh ARG1 [ARG2 ...]
```

- `script.sh` is the program being invoked.
- `ARG1` is a required first argument in this notation.
- Square brackets in documentation mark an optional part; they are not typed.
- `...` means additional arguments may be supplied; it is notation, not a command.

```bash
printf 'Argument <%s>\n' "$1"
```

- `printf` formats and writes text.
- `%s` inserts a string; `\n` ends the line.
- `"$1"` is one quoted argument even if it is empty or contains spaces.

```bash
if [[ "$#" -lt 2 || "$#" -gt 3 ]]; then
    ...
fi
```

- `if ...; then ...; fi` runs the body when the test succeeds.
- `[[ ... ]]` is Bash's conditional-expression syntax.
- `-lt` and `-gt` compare integers as “less than” and “greater than.”
- `||` means logical OR inside this test.
- `"$#"` is the argument count.

```bash
value=${3-onboarding}
shift 2
```

- `${3-onboarding}` uses `onboarding` only if parameter 3 is unset.
- `shift 2` removes two positional parameters from the current script or function.
- Check the argument count before shifting.

```bash
some_function "$@"
```

The quoted `"$@"` forwards every argument as a separate word, including empty arguments, without splitting or glob expansion.

## 7. Command, operator, and special syntax explanations

- **`$0`** — invocation name of the script or current shell. It is not the first user argument.
- **`$1` ... `$9`** — first through ninth positional arguments.
- **`${10}`, `${11}`** — braced references to multi-digit positional parameters.
- **`$#`** — number of positional parameters currently available.
- **`"$@"` and `"$*"`** — quoted argument-list expansions; their different boundary behavior is explained in Section 5.
- **`IFS`** — Internal Field Separator. Its first character joins values in quoted `"$*"`.
- **`${parameter-WORD}`, `${parameter:-WORD}`, `${parameter+WORD}`, `${parameter:+WORD}`, `${parameter?MESSAGE}`, `${parameter:?MESSAGE}`** — unset, empty, presence, and required-value forms described in Section 5.
- **`${#parameter}`** — expands to the number of characters in the parameter's value. Example 07 uses it to show the length of an argument.
- **`[[ ... ]]`** — Bash conditional syntax; it avoids many of the parsing ambiguities of the older `[` command.
- **`-z STRING` and `-n STRING`** — true when a string is empty or nonempty, respectively. **`-v NAME`** — true when a Bash variable/parameter is set; positional `-v` use requires Bash 4.2 or newer.
- **`-f PATH`, `-d PATH`, `-w PATH`, `-L PATH`** — test for a regular file, directory, writable path, or symbolic link. Example 06 uses these tests to guard its temporary fixture.
- **`-eq`, `-ne`, `-lt`, `-gt`, `-ge`, `-le`** — integer comparison operators used inside `[[ ... ]]`. Do not use them to compare arbitrary text.
- **`==` and `!=` inside `[[ ... ]]`** — string equality and inequality tests. Quote data values being compared.
- **`&&` and `||`** — logical AND and OR in conditions, or command-list operators when used between commands.
- **`! COMMAND`** — reverses a command's success/failure status in a conditional.
- **`printf`** — writes formatted output. `%s` is a string placeholder; `\n` is a newline. `>&2` redirects that output to file descriptor 2 (standard error). When more values than conversion placeholders are supplied, Bash's `printf` reuses the format string; Example 15 uses that behavior to display each argument.
- **`$?`** — status of the most recently completed command. Capture it immediately if it must be handled; another command changes it.
- **`local NAME=VALUE`** — declares a function-local variable. `local IFS=':;'` in Example 05 confines the custom separator to that function.
- **`return STATUS` and `exit STATUS`** — return from a function versus terminate the current shell process.
- **`shift [N]`** — discard the first `N` positional parameters; the default is one. Example 13 guards `shift 2`.
- **`set -- WORD...`** — replaces the current positional parameters with the words that follow `--`. Example 06 uses it in a subshell nested in a function, so only the demonstration process's positional list is replaced.
- **`bash -c STRING NAME ARG...`** — runs `STRING` in a child Bash. `NAME` becomes the child's `$0`; later arguments become its positional parameters. Example 11 uses it to contain required-value expansion errors.
- **`FUNCNAME`** — Bash array of active function names. `${FUNCNAME[0]}` identifies the current function in Example 14; `$0` continues to identify the script or shell invocation.
- **`BASH_VERSINFO`** — Bash-provided version array; index `[0]` is the major version and `[1]` is the minor version. Example 07 checks it before using `[[ -v 1 ]]`.
- **`(( EXPRESSION ))`** — evaluates an arithmetic expression as a conditional; Example 07 compares the major/minor Bash version numbers.
- **`$'STRING'`** — Bash ANSI-C quoting, which turns escapes such as `\t` and `\n` into tab and newline characters. Example 06 uses it to set a controlled IFS value.
- **`$(COMMAND)`** — command substitution; runs a command and substitutes its standard output. Example 06 captures the path printed by `mktemp -d`.
- **`cd DIRECTORY`** — changes the current working directory. Example 06 runs it inside a subshell so the caller's working directory is unchanged; it stops if the change fails.
- **`shopt -s OPTION` / `shopt -u OPTION`** — enable or disable Bash shell options. Example 06 explicitly enables `nullglob` and disables `failglob`, `nocaseglob`, `dotglob`, `globstar`, and `extglob` to make the fixture's simple `*.log` matches predictable.
- **`set +f`** — enables pathname expansion after any inherited `noglob` state; Example 06 runs it only inside its demonstration subshell.
- **`GLOBIGNORE`** — patterns in this Bash variable can suppress pathname matches. Example 06 sets it empty and disables `dotglob`, avoiding inherited ignore patterns or dotfile behavior in its fixture.
- **`mktemp -d`** — creates a uniquely named temporary directory. Example 06 uses it for harmless files that demonstrate glob expansion.
- **`trap FUNCTION EXIT`** — asks Bash to run the named function when the process exits. Example 06 checks the saved temporary-directory path before removing its fixture.
- **`trap - EXIT`** — removes the EXIT trap from the current Bash process. Example 06 disables its trap before the cleanup code finishes.
- **`:`** — Bash's no-op builtin. `: >FILE` performs the redirection, creating or emptying a file without writing content; it is used for harness setup in the exercise brief.
- **`command -v NAME`** — asks the current shell whether a named command can be found; Example 11 checks for Bash and its assertion utilities before running child tests.
- **`cmp -s FILE1 FILE2`** — compares file contents silently; status `0` means identical, `1` means different, and a larger status indicates an error. Example 11 compares captured child streams.
- **`printf -v NAME FORMAT ARG...`** — formats text into a named Bash variable instead of writing it to a stream. Example 11 uses it to construct the expected controlled diagnostic.
- **`LC_ALL=C` and `BASH_ENV=` before a command** — set only that child command's locale and disable inherited noninteractive Bash startup text; Example 11 uses them so expected diagnostics are stable.
- **`bash --noprofile --norc -c COMMAND NAME ARG...`** — runs a command string in a child Bash without login or interactive startup files. The options prevent profile/rc customization from changing the assertion, while `-c` supplies the command string.
- **`rm -rf -- PATH`** — removes the explicitly named fixture directory and its contents; `-r` is recursive, `-f` forces removal without prompting and ignores nonexistent operands, and `--` ends option parsing. This appears only in Example 06's guarded cleanup. Never broaden the cleanup path or use this pattern casually.

### Platform comparison

| Platform | What to expect |
|---|---|
| RHEL-compatible Linux | This is the target classroom environment. Bash and utilities are supplied by the distribution; exact Bash and utility versions depend on the release. Run the final exercise in the assigned Linux lab. |
| macOS | The built-in `/bin/bash` is Bash 3.2 and lacks positional-parameter support for `[[ -v 1 ]]`, which requires Bash 4.2 or newer. Example 07 checks the version and falls back to `$#`. macOS also ships BSD utilities, so some command options differ from GNU/Linux. |
| Windows Git Bash | Git Bash provides a Bash-like environment, but it runs on Windows rather than a Linux kernel. Paths, permissions, identity behavior, and utility implementations can differ; it is useful for Bash practice but does not replace Linux lab validation. |

Check the Bash process running a script with `printf 'Bash version: %s\n' "$BASH_VERSION"`. `bash --version` reports the Bash executable found through `PATH`, which may differ from the current shell. Invoke these examples with Bash, such as `bash path/to/script.sh`; do not use `sh path/to/script.sh`, because `sh` may be a different shell that does not implement Bash syntax. CRLF line endings add carriage-return characters that can corrupt a shebang or make Bash treat `\r` as part of a command; save scripts with LF endings and check line-ending settings when a script works on one platform but not another.

## 8. Practical examples

### Required classroom demonstrations

The essential live set is Examples 01, 02, 04, 05, 07, 08, and 13. Use fictional values. This small set fits the 15-minute plan in Section 10.

### Required independent practice

Run Examples 03, 06, 09, 10, 11, 12, 14, 15, and 16. Compare detailed expansion states, practice the fixture in Example 06 only in its built-in temporary directory, and test valid and invalid counts. Example 16 is review-only and must never be extended into a file-copy or account-management script.

### Optional independent learning

Compare how an empty third argument behaves under `${3-WORD}` and `${3:-WORD}`. Try literal spaces, a wildcard, an empty argument, and a leading-hyphen label in the argument-forwarding examples. Keep all work fictional and side-effect-free.

## 9. Expected output

`$0` and user-supplied values vary by invocation. Examples below show representative cases. Child Bash expansion diagnostics and status values may differ by Bash version.

### Example 01 — `01-positional-parameters-basics.sh`

The script labels each state without nesting angle brackets around the placeholder. With no arguments, its argument lines are:

```text
Argument $1: (not supplied)
Argument $2: (not supplied)
Argument $3: (not supplied)
```

With `''`, the first line is `Argument $1: (explicitly empty)`. With `jsmith '' 'two words'`, the lines are:

```text
Argument $1: <jsmith>
Argument $2: (explicitly empty)
Argument $3: <two words>
```

### Example 02 — `02-argument-count.sh`

Run with zero, one, and two or more arguments. The script reports `0`, `1`, or the actual count and labels the corresponding case. It returns `0` for each demonstration.

### Example 03 — `03-multi-digit-parameters.sh`

Run with eleven values, such as `a b c d e f g h i tenth eleventh`. It prints argument 1, argument 10, argument 11, and the `$10` interpretation (`a0`). Fewer than eleven arguments produces a usage diagnostic on stderr and status `2`.

### Example 04 — `04-quoted-at-expansion.sh`

Run `bash examples/04-quoted-at-expansion.sh 'two words' '' '*.log'`. The function receives exactly three arguments, including the empty second value and literal wildcard.

### Example 05 — `05-quoted-star-expansion.sh`

Run with no arguments, then with `''`, multiple values, and values containing spaces. Each scenario reports its argument count before showing `"$*"` with unset IFS (space separator), empty IFS (no separator), and custom `IFS=':;'` (colon separator). For `alpha beta gamma`, the joined values are `<alpha beta gamma>`, `<alphabetagamma>`, and `<alpha:beta:gamma>`. The function checks that its local custom IFS has not changed the caller's IFS.

### Example 06 — `06-unquoted-argument-expansion.sh`

Run with no arguments. It prints the original three arguments using quoted `"$@"` before intentionally demonstrating unquoted `$@` and `$*`. The private fixture contains only `alpha.log` and `beta.log`. With the original values `team blue`, `*.log`, and empty, the quoted count is three; each unquoted form becomes four arguments (`team`, `blue`, `alpha.log`, `beta.log`). The script explicitly controls Bash glob options inside its subshell, reports the post-expansion counts, and removes only its guarded fixture directory.

### Example 07 — `07-missing-versus-empty-arguments.sh`

Run once without arguments and once with `''`. It distinguishes “not supplied” from “supplied but empty,” prints the value length, and uses `[[ -v 1 ]]` when supported.

### Example 08 — `08-required-argument-validation.sh`

One nonempty value is accepted with status `0`. A wrong count prints an error and usage to stderr and returns `2`; an empty required value prints an error and returns `1`.

### Example 09 — `09-multiple-argument-validation.sh`

Two nonempty values produce a fictional username/department report and status `0`. Wrong count returns `2`; empty required values return `1` with diagnostics on stderr.

### Example 10 — `10-optional-arguments-and-defaults.sh`

Run with two values, then with a third value, and then with an explicitly empty third value. It contrasts unset-only defaulting (`-`), unset-or-empty defaulting (`:-`), set detection (`+`), and nonempty detection (`:+`).

### Example 11 — `11-parameter-expansion-comparison.sh`

Run without arguments. It prints five `PASS` assertions: `${1?}` with unset (nonzero plus the exact controlled diagnostic), `${1:?}` with unset (nonzero plus exact diagnostic), `${1?}` with empty (zero and exact output), `${1:?}` with empty (nonzero plus exact diagnostic), and both forms with `ready` (zero and exact output). It checks for Bash, runs children with `LC_ALL=C` and empty `BASH_ENV`, and compares stdout and stderr separately. The parent exits zero only if all five status and stream assertions match.

### Example 12 — `12-usage-and-exit-status.sh`

Run with `audit /srv/fictional/config`, then try an empty required field or empty supplied label. A valid call prints a fictional service report. Count errors return `2`; content errors return `1`.

### Example 13 — `13-introduction-to-shift.sh`

Run with one argument, exactly two, and more than two. A useful boundary run is `bash examples/13-introduction-to-shift.sh 'first value' '' 'third value'`. The function receives a control-mode argument followed by the data arguments; it checks and removes only that control argument before demonstrating the selected shift. All `shift` commands are checked. With one data argument the `shift 2` path prints an `EXPECTED REFUSAL` diagnostic and returns status `2`; the caller treats it as expected only when the original count is below two. Other shift or output failures are unexpected. The script prints its original arguments and `$0` before and after the function calls.

### Example 14 — `14-function-positional-parameters.sh`

Run with `alpha 'two words'`. The script first displays those two original values, then calls the function with a deliberately different three-value list (`training-user`, `Platform Ops`, and empty). The function shows its own count, values, `${FUNCNAME[0]}`, and unchanged `$0`; after return, the original script count and values appear again.

### Example 15 — `15-safe-argument-forwarding.sh`

Run with `alpha 'two words' '' '*.log'`. The receiver gets four separate values unchanged, including the empty argument and literal wildcard. With no arguments it reports that none were received.

### Example 16 — `16-administrative-argument-workflow.sh`

Run `bash examples/16-administrative-argument-workflow.sh /srv/fictional/source /srv/fictional/archive`. It prints a review-only backup plan, uses `Operations` only when the department is omitted, and explicitly states that no files were read, copied, or changed. Wrong count writes both a diagnostic and reusable usage text to stderr, returns `2`, and writes no stdout report. Empty values return `1`; all validation completes before the report function runs.

## 10. Required live classroom demonstrations

Use the same essential live set as Section 8: Examples 01, 02, 04, 05, 07, 08, and 13. Detailed expansion comparisons and additional examples are independent practice, not live requirements for this 15-minute block.

### 15-minute classroom plan

| Minutes | Activity |
|---:|---|
| 0–3 | **Individual parameters and argument count:** predict `$0`, `$#`, and `$1` for `script.sh 'two words' ''`; run Examples 01–02. |
| 3–7 | **Quoted `$@` versus quoted `$*`:** compare preserved argument boundaries with joining behavior in Examples 04–05. |
| 7–10 | **Missing, empty, and optional arguments:** contrast no argument with `''` in Example 07; reserve full expansion tables for independent practice. |
| 10–13 | **Argument validation and usage:** predict the invalid-count and empty-value outcomes in Example 08; distinguish stderr and status. |
| 13–15 | **Shift, functions, and project connection:** demonstrate the guarded `shift 2` case in Example 13 and connect positional values to upcoming option parsing and `poofuser.sh`. |

Ask learners to predict each result before executing a command. Do not skip input validation to save time.

## 11. Common mistakes

- Writing `$10` when argument ten was intended; use `${10}`.
- Assuming `$#` includes `$0`; it counts positional arguments only.
- Assuming “not supplied” and `''` are the same state.
- Using unquoted `$@` and losing argument boundaries through splitting or pathname expansion.
- Assuming quoted `"$*"` preserves separate arguments; it produces one joined word.
- Using `${3:-default}` when the requirement is to default only when argument 3 is omitted.
- Using `${3-WORD}` when an explicitly empty value should also trigger a default.
- Attempting to assign to `$1` through `${1:=WORD}`; use a named variable.
- Assuming `${1+VALUE}` or `${1:+VALUE}` returns `VALUE` when its condition is false; both then expand to an empty string.
- Assuming `?` and `:?` behave identically; the colon form also rejects an empty value.
- Treating a required-value expansion failure as certain to terminate an interactive shell.
- Treating whitespace-only request types as supported exercise values or comparing supported names case-insensitively.
- Calling `shift 2` without first confirming at least two parameters are available.
- Expecting a function to keep a changed caller argument list after it returns.
- Assuming a function's `$0` is its name.
- Printing a success report before validating every required field.
- Checking `$?` after another command has already overwritten it.
- Treating a user-provided leading hyphen as safe for every receiving command; review the target utility's `--` behavior.
- Depending on ambient glob settings or the current directory when demonstrating pathname expansion.
- Treating any nonzero child Bash status as proof that a required-value expansion failed as expected.

## 12. Troubleshooting

| Symptom | Likely cause | Diagnostic step |
|---|---|---|
| Argument ten displays a value like `a0` | `$10` was parsed as `$1` plus `0` | Use `${10}` and run Example 03 with eleven distinct words. |
| A label with spaces becomes several values | An expansion was unquoted | Print the receiving function's `$#` and compare `$@` with `"$@"`. |
| A wildcard becomes file names | Unquoted expansion caused pathname expansion | Use a harmless fixture and restore quoting; see Example 06. |
| Empty and omitted inputs look identical | The script checks only the value, not `$#` | Run Example 07 once with no arguments and once with `''`. |
| The default appears for an explicitly empty value | The `:-` form was used | Decide whether empty counts as supplied, then select `-` or `:-`. |
| An exercise accepts `transfer` or `Offboarding` | Request-type validation is missing or case-insensitive | Compare the third argument exactly against the three permitted spellings. |
| A `+` expansion seems to disappear | The parameter condition is false | Check whether it is unset (`+`) or unset/empty (`:+`) and remember the result is an empty string. |
| `shift` reports an error | The script shifted more values than it had | Check `$#` before shifting and handle the function's nonzero result. |
| A function's arguments seem different after it returns | The function was called with a different argument list | Compare `$#` before and after the call; function parameters are restored. |
| A required-value expansion terminates the demonstration | It ran in the current shell | Isolate the experiment in a child Bash and inspect its status. |
| Example 11 fails a child assertion | The child's status or diagnostic differs, or Bash could not run | Check Bash availability, `LC_ALL=C`, the exact controlled diagnostic marker, and both captured streams. |
| Example 06 produces unexpected glob matches | Shell options or ignored patterns were inherited | Confirm `nullglob`, `failglob`, `nocaseglob`, `dotglob`, `globstar`, `extglob`, and `GLOBIGNORE` are controlled in its subshell. |
| Example 06 leaves a fixture after simulated `rm` failure | The cleanup failure test intentionally prevented removal | Confirm the reported status, then remove only the known fixture path with a trusted absolute `rm` command. |
| ShellCheck flags a demonstration | The example intentionally shows unsafe expansion or `$10` | Read the local suppression and keep it narrowly scoped; do not suppress unrelated findings. |
| A script reports success after a failed output write | The `printf` status was ignored | Check output commands and stop before printing success or continuing. |

## 13. Student exercise

### Required lesson exercise: `employee_request_validator.sh`

- **Submission path:** `03-exercises/session-02/employee_request_validator.sh`
- **Exercise brief and validation harness:** [exercises/README.md](./exercises/README.md)
- **Required activity:** design and write the script yourself using the exercise contract.
- **Optional independent learning:** add more valid username/department values and boundary tests without changing the supported request-type list or adding side effects.

The exercise accepts exactly two or three arguments: a nonempty username, a nonempty department, and an optional case-sensitive request type from `onboarding`, `offboarding`, or `access-review`. It defaults to `onboarding` only when the third argument is omitted. Empty, whitespace-only, unsupported, or differently cased request types are invalid. Username and department values need only be nonempty; whitespace-only and special-character values are permitted. The required reusable validation and report functions print only the exact report or diagnostics in the exercise contract. No real account operation is allowed.

For `bash 03-exercises/session-02/employee_request_validator.sh jsmith "Platform Operations"`, stdout must be exactly:

```text
Employee request: VALID
Username: jsmith
Department: Platform Operations
Request type: onboarding
```

Stderr is empty and status is `0`. An invalid argument count produces no stdout and exactly `ERROR: expected two or three arguments.` followed by `Usage: employee_request_validator.sh USERNAME DEPARTMENT [REQUEST_TYPE]` on stderr, with status `2`. Invalid field values produce no stdout, status `1`, and the applicable exact diagnostics in username, department, request-type order. See the [exercise brief](./exercises/README.md) for all message text and test cases.

Do not copy a complete solution from examples or Copilot. Use the requirements, hints, and tests to build and explain your own implementation.

## 14. Validation instructions

From the repository root, validate each example:

```bash
for script in 01-lessons/bash/13-positional-parameters/examples/*.sh; do
    bash -n "$script" || exit $?
    shellcheck "$script" || exit $?
done
```

`bash -n` parses the script without running it. ShellCheck reviews common Bash problems. The `for NAME in WORDS; do ...; done` loop runs its body once for each matching script; `"$script"` keeps the path a single argument; `|| exit $?` stops if validation fails. Run each example with its documented normal case and at least one invalid or boundary case. For Example 06, confirm its temporary fixture is removed. For Example 11, confirm the parent script continues after child-shell errors.

Validate the student exercise by following the isolated harness in [exercises/README.md](./exercises/README.md). Run it in Bash from the repository root. It creates controlled temporary comparison files, captures stdout and stderr separately, checks status codes and byte-exact streams, and cleans up its own exact temporary directory. Run the required Linux lab case separately. Record any environment-specific tests honestly; macOS testing is not a substitute for testing in the assigned Linux lab.

For Example 06, run its normal fixture case and the documented failure simulations: make `mktemp` fail using a private fake command; make fixture-file creation fail by having a private fake `mktemp` return a controlled directory containing an `alpha.log` directory; close stdout during the demonstration; and make fixture `rm` fail using a private fake command. Keep every fake command and fixture under a separate temporary test directory. For the cleanup-failure case, verify the expected nonzero status, then remove only the known leftover fixture using the system `rm` by its absolute path. Never point these simulations at real data.

## 15. Acceptance criteria

- All 20 numbered curriculum sections remain in order, and all 16 named example scripts remain present.
- The 15-minute classroom plan and the required classroom demonstration set are preserved.
- All 16 example scripts pass `bash -n` and ShellCheck without unintended diagnostics.
- Each example demonstrates its named concept with safe, quoted values except where a controlled example intentionally illustrates an unsafe expansion.
- Example 06 controls globbing within its demonstration subshell and guards temporary-fixture cleanup.
- Example 11 asserts every required-value expansion case using status and exact stdout/stderr checks.
- Example 03 distinguishes `${10}`, `${11}`, and `$10`.
- The documentation accurately explains the behavior of `"$@"`, `"$*"`, and unset-versus-empty expansions.
- `shift` examples check available arguments and do not alter the caller's positional parameters.
- Example 16 writes count errors and usage to stderr, returns `2`, and produces no stdout report.
- The exercise implements the exact report and diagnostic text, the 0/1/2 contract, and only the three supported case-sensitive request types.
- The exercise rejects empty/unsupported request types and defaults to `onboarding` only when the third argument is absent.
- The exercise uses reusable functions for input validation and report generation and produces no stdout report before all validation succeeds.
- Its harness runs 40 runtime cases and identifies separate Linux-lab and Git-submission checks.
- The exercise prints a fictional report only; it performs no account or system changes.
- The student can explain the validation order and why each argument boundary is preserved.

## 16. Knowledge check

1. What does `$0` contain, and does it count toward `$#`?
2. What does `$#` return when a script receives no arguments?
3. How do you reference argument ten?
4. What does `$10` mean to Bash?
5. Does an explicitly supplied empty string increase `$#`?
6. What is the difference between an omitted `$2` and `$2` set to an empty string?
7. When quoted, how does `"$@"` expand with three parameters?
8. When quoted, how does `"$*"` join multiple parameters?
9. What is the first character of the default `IFS`?
10. What happens to unquoted expansions containing spaces?
11. What happens to an unquoted literal wildcard when matching files exist?
12. Which expansion defaults only when a parameter is unset?
13. Which expansion defaults when a parameter is unset or empty?
14. What does `${3+supplied}` tell you?
15. What does `${3:+supplied}` tell you?
16. How do `${1?MESSAGE}` and `${1:?MESSAGE}` differ?
17. Why does Example 11 run error expansions in child Bash processes?
18. Can `${1:=default}` assign to positional parameter 1?
19. Why should a script check the argument count before reading required fields?
20. What are the exercise meanings of statuses 0, 1, and 2?
21. Why should ordinary report output and diagnostics use different streams?
22. What does `return 2` do inside a function?
23. How does `exit 2` differ from `return 2`?
24. What does `shift` remove by default?
25. What does `shift 2` do to `$1`, `$2`, and `$#`?
26. Why should a script check `$#` before `shift 2`?
27. Does a function's `$0` become the function name?
28. What happens to a script's positional parameters after a function called with `"$@"` returns?
29. Why is `some_function "$@"` safer than `some_function $@`?
30. Why should `eval` not be used to forward user-provided values?
31. What can `--` protect against when passing values to a utility?
32. Why is `--` not a universal solution for every command?
33. Why does the exercise accept whitespace-only username and department values?
34. What must happen if the exercise's report output fails?
35. What does Example 16 explicitly promise not to do?

## 17. Copilot learning prompts

Use Copilot to support reasoning, not to write the exercise solution:

1. “Trace `$0`, `$#`, `$1`, and `${3-}` for `script.sh 'two words' ''`. Do not write a script.”
2. “Explain why `$10` is not argument ten and design a safe prediction question.”
3. “Compare `"$@"`, `"$*"`, `$@`, and `$*` using an argument containing spaces and an empty value.”
4. “For an unset, empty, and populated parameter, explain the behavior of `-`, `:-`, `+`, and `:+` expansions.”
5. “Give me a hint for distinguishing an omitted optional third argument from an empty third argument, without solving my exercise.”
6. “Review my pseudocode for validating the argument count before validating required fields. Ask me to explain the status contract.”
7. “Explain what `shift 2` does and help me identify the boundary check it needs.”
8. “Review my function call for safe argument forwarding. Point out boundary loss without rewriting the code.”
9. “Help me interpret this Bash or ShellCheck diagnostic. Explain the command and option involved.”
10. “Ask me questions that verify my fictional report has no side effects and handles output failure.”

## 18. Git checkpoint

The exercise workflow teaches branches and review; do not commit or push until your instructor or team workflow approves it.

1. Check location, branch, and worktree before synchronizing:
   ```bash
   git status --short
   git branch --show-current
   git remote -v
   ```
   `origin` should be your fork and `upstream` the instructor repository. Do not overwrite or discard uncommitted changes to make synchronization work; preserve them or ask for help first.
2. Fast-forward the local course branch from the instructor repository:
   ```bash
   git fetch upstream
   git switch main
   git pull --ff-only upstream main
   ```
   Use your configured default-branch name if it is not `main`. `--ff-only` prevents an automatic merge commit; stop if Git cannot fast-forward.
3. Create and switch to the agreed focused branch:
   ```bash
   git switch -c lesson-13-employee-request-validator
   ```
   If it already exists, inspect it and use `git switch lesson-13-employee-request-validator`.
4. Create `03-exercises/session-02/employee_request_validator.sh`, run the syntax check, ShellCheck, and harness from the exercise brief, then inspect the intended diff:
   ```bash
   git diff -- 03-exercises/session-02/employee_request_validator.sh
   bash -n 03-exercises/session-02/employee_request_validator.sh
   shellcheck 03-exercises/session-02/employee_request_validator.sh
   ```
   A new, untracked file does not appear in `git diff`; check `git status --short` and read the file itself before staging. Review its staged diff after approval in the next step.
5. If your instructor approves submission, inspect status and stage only the exercise file:
   ```bash
   git status --short
   git add 03-exercises/session-02/employee_request_validator.sh
   git diff --cached --check
   git diff --cached
   ```
   Never stage lesson files, temporary outputs, or another student's work.
6. Only after approval, create a descriptive commit and push the focused branch to your fork:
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
   If the local branch already exists, switch to it and update only with `git pull --ff-only origin lesson-13-employee-request-validator`. Run the required Linux tests and record actual results.
8. Select `lesson-13-employee-request-validator` as the pull-request source branch. Do not use SCP; Git preserves branch history and enables review.

Resolve conflicts by understanding both changes rather than overwriting another student's work. Do not stage, commit, push, or open a pull request without the required instructor approval.

## 19. Connection to `poofuser.sh`

`poofuser.sh` will accept multiple usernames and options. Correct positional-parameter handling is essential for preserving each username and for distinguishing an omitted option value from an empty one. The quoting and validation practices from this lesson support safe argument parsing; later lessons will introduce `case`, `getopts`, and more advanced option workflows.

Next, [Lesson 14: Case Statements](../14-case-statements/README.md) introduces branching on values, [Lesson 15: Getopts](../15-getopts/README.md) introduces option parsing, [Lesson 16: OPTIND, Arithmetic, and Shift](../16-optind-arithmetic-shift/README.md) develops parsing state and argument movement, and [Lesson 17: For and While Loops](../17-for-and-while-loops/README.md) develops iteration. These concepts build toward the Session 2 milestone, `process_args.sh`, before the final `poofuser.sh` project.

This lesson does not implement deletion, archiving, account expiration, or privilege elevation. Those operations require explicit requirements, safe defaults, root and account checks, archive verification, and functional tests in the final project.

## 20. Lesson summary

Positional parameters are the interface between a Bash script and its caller. Use braces for multi-digit parameter numbers, `$#` to validate counts, `"$@"` to preserve argument boundaries, and deliberate expansions to distinguish unset from empty values. Guard `shift`, keep function results explicit, and use status codes and output streams consistently. Treat arguments as data and keep the exercise read-only and fictional.
