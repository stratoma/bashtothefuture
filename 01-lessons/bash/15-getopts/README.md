# Getopts

## 1. Introduction

`getopts` is Bash's builtin short-option parser. It reads options such as `-u jsmith`, stores each option's value in `OPTARG` when required, and updates `OPTIND` as it processes arguments. This lesson builds on [Lesson 13: Positional Parameters](../13-positional-parameters/README.md) and [Lesson 14: Case Statements](../14-case-statements/README.md).

Required classroom practice uses fictional employee requests and simulation only. Do not run real account-management commands. Complete the [student exercise](exercises/README.md) independently; the examples are not a complete exercise solution.

## 2. Learning objectives

By the end of this lesson, students can:

- Explain options versus positional arguments and why `getopts` is a Bash builtin.
- Parse short flags and options with required arguments using `while`, `getopts`, and `case`.
- Define option strings and explain `OPTARG`, `OPTIND`, and `OPTERR`.
- Handle unsupported options and missing option arguments in normal and silent modes.
- Explain combined short flags, attached option values, repeated options, and `--`.
- Validate application-required values separately from parser behavior.
- Build a safe, case-sensitive simulated administrative option workflow.
- Explain why `getopts` does not provide long options and why it differs from external `getopt`.

## 3. Why this matters to a Linux System Administrator

Options make a reviewed script easier to operate consistently: `-u` can identify an employee and `-a` can select an action, while `-v` can request more explanation. Parsing and validating these values before any operation reduces ambiguity and catches mistakes early. In production, the parser is only one part of safety; authorization, account checks, safe defaults, dry-run behavior, and error handling remain essential.

## 4. Real-world scenario

An infrastructure team receives fictional employee service requests. Operators supply a username with `-u`, an action with `-a`, and may request verbose reporting with `-v`. This lesson builds a request validator and prints a simulation; it never creates, locks, expires, archives, or changes an account.

## 5. Detailed technical explanation

### Options and positional arguments

An option is an argument with a leading hyphen, such as `-v`. A flag is an option with no value; its presence turns a setting on. A value option such as `-u jsmith` has an option character followed by a required argument. A positional argument is an ordinary value not consumed as an option, such as a username after option processing stops. An application decides whether each option is required; `getopts` does not require `-u` or `-a` merely because they appear in an option string.

By convention, short options use one character. `getopts` can parse combined flags such as `-vf` as `-v` followed by `-f`. When an option requires a value, the value can be the following argument (`-u jsmith`) or attached to the option (`-ujsmith`). Bash may also accept a value attached with an equals sign (`-u=jsmith`); it is the literal value `=jsmith`, not an equals separator removed by `getopts`. Preserve it unless the application specifies otherwise.

### getopts and the option string

`getopts OPTSTRING NAME [ARGUMENTS...]` is a Bash builtin, so it runs inside the current shell and updates the special variable `OPTIND`. `OPTSTRING` describes accepted option letters; `NAME` receives each parsed option character; the bracketed `ARGUMENTS...` notation means an optional explicit argument list. When that list is omitted, `getopts` parses the script or function's positional parameters. Unlike external `getopt`, it does not launch a utility and behaves consistently with Bash's own argument model. External `getopt` is a separate command with its own output and option conventions. `getopts` is for short options; it does not natively parse long options such as `--verbose`. With this lesson's silent parser, `--long` starts with an unsupported option character `-` (the second hyphen), so the custom diagnostic is `ERROR: unsupported option: --`; parsing stops when the script handles that first error. An application can add long-option logic separately, but that is outside this lesson.

The option string lists recognized option characters. `vf` means flags `-v` and `-f`; `u:` means `-u` requires a value; `u:d:` means both `-u` and `-d` require values. A colon immediately after a character means that option requires an argument. A colon at the very beginning selects silent error mode. Therefore `:u:d:` means silent parser errors, with required values for `-u` and `-d`.

`getopts` is commonly used in `while` because each call processes one option and succeeds while another option is available. The loop ends when parsing is complete. Inside the loop, `case "$option" in` dispatches the option character. A normal terminator `;;` finishes a case branch, as taught in [Lesson 14](../14-case-statements/README.md).

```bash
while getopts "vf" option; do
    case "$option" in
        v) verbose=on ;;
        f) force=on ;;
    esac
done
```

In this example, `while` repeats while `getopts` returns success; `getopts` reads the option characters described by `"vf"`; `option` is the variable receiving the current character; `case` compares it with `v` and `f`; `verbose=on` and `force=on` set application state; each `;;` ends one branch; `done` closes the loop. The quotes keep the option string a single argument. `force` here is only a simulated setting, not permission to change anything.

### Option arguments and state

For an option that takes a value, `OPTARG` holds that value while the matching case branch runs. For example, with `getopts 'u:' option`, parsing `-u 'Jane Smith'` sets `option` to `u` and `OPTARG` to the exact string `Jane Smith`. Quote expansions such as `"$OPTARG"` to preserve spaces and metacharacters. A simple assignment such as `username=$OPTARG` also preserves spaces and wildcard characters: assignment values are not subject to word splitting or pathname expansion.

`OPTIND` is Bash's index of the next argument position to be processed; it starts at 1 for a new parse. It tracks positional-parameter positions, not individual option letters. Thus `-vf` contains two option letters in one argument position, and `-ujsmith` contains both an option and its value in one position. By contrast, `-u jsmith` uses two positions. A standalone `--` is consumed during option processing, so `OPTIND` advances past it; later arguments remain positional. A standalone `-` is not a normal short option, and `getopts` stops at the first non-option argument. `getopts` also stops at `--`. After parsing, `$((OPTIND - 1))` is a limited preview of the number of argument positions consumed, while `$(( $# - OPTIND + 1 ))` calculates how many argument positions remain. `${!OPTIND}` is indirect parameter expansion: it uses the value of `OPTIND` as the name/position of the parameter to expand, allowing a script to inspect the next positional argument. These are brief previews only; this lesson does not reset parser state or shift arguments. Detailed arithmetic, reset behavior, and `shift` are deferred to [Lesson 16: OPTIND, Arithmetic, and Shift](../16-optind-arithmetic-shift/README.md).

`OPTERR` controls whether Bash's `getopts` builtin prints its parser diagnostics in normal error mode; it is normally 1. Setting `OPTERR=0` suppresses those messages but does **not** make the parser return the silent-mode `:` marker. Silent behavior is selected by a leading colon in the option string.

### Normal and silent error handling

Without a leading colon, unsupported options produce `?` in the option variable, and a missing required option argument also produces `?`. Bash normally prints a diagnostic. In normal error mode, `OPTARG` is unset for parser errors; do not use it to identify the offending option. Example 08 deliberately shows a default parser diagnostic; its wording and punctuation vary by Bash version and locale.

With a leading colon, `getopts` does not print its own diagnostic. For an unsupported option, the option variable is `?` and `OPTARG` contains the offending option character. For a recognized option missing its required value, the option variable is `:` and `OPTARG` contains that option character. The `getopts` call can still return status 0 for an invalid option or a missing option argument: it has produced an option result, and the script must inspect the result and handle it. A `case` pattern for literal question mark must be quoted (`'?'`) or escaped (`\?`); bare `?` is a shell pattern that matches any one character. A colon case pattern may be written `:)`.

The parser detects option syntax errors; the application must still validate required options, empty values, allowed actions, duplicates, help combinations, and unexpected positional arguments. `getopts` does not automatically reject duplicate options, empty option values, or unexpected positional arguments. Required-option presence and option-value validation are separate: Example 12 tracks whether `-u` and `-a` occurred, then checks whether their supplied values are empty. A required option argument consumes the next token even if it looks like another option: `-u -v` means the value for `-u` is `-v`; `getopts` does not treat it as a new flag. Application rules determine whether that value is acceptable.

The special argument `--` ends option parsing and is consumed as part of option processing; arguments after it remain positional data, including strings beginning with `-`. A lone `-` is not a normal short option; it marks the start of non-option input, where parsing stops. More generally, `getopts` stops at the first non-option argument, so later options are not parsed. `getopts` does not remove parsed options from the positional-parameter list. Do not confuse `--` handling with `shift`; shifting workflows belong to Lesson 16.

The Bash option `nocasematch` changes matching behavior: it can make `case` patterns and the pattern comparison in `[[ string == pattern ]]` match without regard to letter case. A case-sensitive validator must not assume the caller left this option disabled. Use a checked `shopt -u nocasematch` before matching exact action names. The examples that perform case-sensitive action validation and the exercise contract demonstrate this safeguard.

## 6. Syntax breakdown

```bash
while getopts ':u:a:v' option; do
    case "$option" in
        u) username=$OPTARG ;;
        a) action=$OPTARG ;;
        v) verbose=on ;;
        :) printf 'ERROR: option -%s requires an argument.\n' "$OPTARG" >&2; exit 2 ;;
        \?) printf 'ERROR: unsupported option: -%s\n' "$OPTARG" >&2; exit 2 ;;
    esac
done
```

- `while COMMAND; do ... done` repeats the body while `COMMAND` exits successfully.
- `getopts` processes the next short option using the option string `:u:a:v`.
- The first `:` enables silent parser errors. The following `u:` and `a:` say those options each require a value; `v` is a flag.
- `option` receives the current option character.
- `case "$option" in` compares that character against the listed patterns.
- `u)` and `a)` are patterns for the option characters; their values are in `OPTARG`.
- `v)` handles the valueless flag.
- `:)` handles a missing required option value in silent mode.
- `\?)` handles an unsupported option; `\?` means a literal question mark.
- `>&2` sends the diagnostic to standard error (file descriptor 2).
- `exit 2` ends the script with the exercise-defined invocation/parsing error status.
- `;;` ends each selected case branch, and `esac` closes `case`.

## 7. Command, operator, and special syntax explanations

| Syntax | Meaning |
|---|---|
| `getopts OPTSTRING NAME` | Bash builtin that reads the next short option, stores its character in `NAME`, and updates parser state. |
| `while ...; do ...; done` | Loop that repeats while the test command, here `getopts`, returns status 0. |
| `case ... in`, `)`, `;;`, `esac` | Select a case branch and close the selection; review [Lesson 14](../14-case-statements/README.md). |
| `vf`, `u:`, `u:d:` | Option string entries: recognized flags and value-taking options. A colon after a letter means that option needs an argument. |
| `:vf`, `:u:d:` | Leading colon selects silent error mode; subsequent letters describe options. |
| `OPTARG` | Current value belonging to an option; in silent mode, it holds the offending option character. It is unset for parser errors in normal mode. |
| `OPTIND` | Index of the next argument position to parse, not a count of individual option letters. A standalone `--` is consumed. |
| `OPTERR` | Controls builtin diagnostic printing in normal mode. Setting it to 0 does not enable silent-mode `:` behavior. |
| `?`, `\?`, `':'` | In a case statement, `\?` or `'?'` matches a literal question mark. `:` is the silent-mode missing-argument marker. |
| `-`, `--`, and `--long` | A lone `-` is not a normal short option; standalone `--` ends and is consumed by option processing; `--long` is not a native long option. |
| `[[ ... ]]`, `-z`, `||` | Bash conditional, empty-string test, and logical OR. Use them for application validation after parsing. |
| `"$OPTARG"`, `"$@"` | Quoted expansions preserve argument text and boundaries; never evaluate user input as code. |
| `>&2`, `printf`, `exit STATUS` | Send a diagnostic to stderr, write formatted output, or terminate with a documented status. Check required writes. |
| `$((OPTIND - 1))` | Limited arithmetic preview of consumed argument positions; Lesson 16 develops arithmetic and shifting. |
| `$(( $# - OPTIND + 1 ))` | Limited arithmetic preview that calculates remaining argument positions. |
| `${!OPTIND}` | Indirect parameter expansion that inspects the positional parameter at the index held in `OPTIND`. |
| `shopt -u nocasematch` | Checked operation to disable case-insensitive pattern matching before exact action validation. |
| `BASH_ENV` | Environment variable naming a startup file read by noninteractive Bash. The exercise harness uses a controlled fixture to test inherited shell options. |

`getopts` returns zero while it finds an option and nonzero when parsing ends. Your script's exit status is a separate application contract. See [Lesson 09: Exit Status Codes](../09-exit-status-codes/README.md), [Lesson 05: Conditional Statements](../05-conditional-statements/README.md), and [Lesson 11: Functions and Variable Scope](../11-functions-variable-scope/README.md) for prior concepts.

## 8. Practical examples

Run from the repository root with `bash PATH [OPTIONS...]`. All scenarios are fictional, and no example performs account changes. Examples 12 and 16 require command-line arguments (`-u` and `-a`) for their successful demonstrations; they do not read stdin. Examples 01–06, 08–10, 12–13, and 15 intentionally focus on a parser concept and do not validate leftover positional arguments. Example 11 ignores ordinary positional arguments when help is not requested; Examples 07 and 14 display selected remaining-argument information but do not reject all extra values. These focused demonstrations are not complete production argument validators.

| Example | Main idea |
|---|---|
| [01](examples/01-basic-getopts.sh) | Parse `-v` and `-f`. |
| [02](examples/02-boolean-flags.sh) | Boolean verbose and simulation flags. |
| [03](examples/03-option-with-argument.sh) | Required value for `-u`. |
| [04](examples/04-multiple-options.sh) | Independent `-u`, `-a`, and `-v`. |
| [05](examples/05-combined-short-options.sh) | Combined short flags such as `-vf`. |
| [06](examples/06-optarg-variable.sh) | Read and preserve `OPTARG`. |
| [07](examples/07-optind-introduction.sh) | Preview `OPTIND` without shifting. |
| [08](examples/08-invalid-option-default-mode.sh) | Default parser diagnostic; wording varies by Bash version and locale. |
| [09](examples/09-silent-error-mode.sh) | Explicit unsupported-option message in silent mode. |
| [10](examples/10-missing-option-argument.sh) | Detect a missing `-u` value. |
| [11](examples/11-help-and-usage.sh) | Help handling and usage. |
| [12](examples/12-required-option-validation.sh) | Application-required options. |
| [13](examples/13-repeated-options.sh) | Explicit duplicate policy. |
| [14](examples/14-end-of-options-marker.sh) | `--` and remaining positionals. |
| [15](examples/15-option-argument-edge-cases.sh) | Empty and option-looking values. |
| [16](examples/16-administrative-option-workflow.sh) | Validated simulation. |

## 9. Expected output

In the table, `empty` means no bytes; `<br>` represents one line-feed byte. Unless noted, stderr is empty. Alternative command fragments use the same complete script path shown in that row; successful alternative output is stdout, while an `ERROR:` diagnostic is stderr with empty stdout unless otherwise stated. Error statuses assume output writes succeed. Example 08 intentionally uses default parser output: exact stderr wording can vary by Bash version or locale. Examples 12 and 16 require their listed options; invoking either without the required command-line arguments returns status 2 rather than prompting. None of the examples reads stdin.

| Example and complete invocation from repository root | stdin | Exact stdout | Exact stderr | Status; alternative invocation and result |
|---|---|---|---|---|
| `bash 01-lessons/bash/15-getopts/examples/01-basic-getopts.sh -v -f` | none | `Verbose: on<br>Force: on` | empty | 0; `-x` prints `ERROR: unsupported option: -x`, empty stdout, status 2. |
| `bash 01-lessons/bash/15-getopts/examples/02-boolean-flags.sh -vs` | none | `Verbose mode: on<br>Simulation mode: on` | empty | 0; no options prints `Verbose mode: off<br>Simulation mode: off`, status 0. |
| `bash 01-lessons/bash/15-getopts/examples/03-option-with-argument.sh -u 'Jane Smith'` | none | `Employee label: Jane Smith` | empty | 0; `-u ''` prints `ERROR: use -u USERNAME with a nonempty value.`, empty stdout, status 1. |
| `bash 01-lessons/bash/15-getopts/examples/04-multiple-options.sh -u jsmith -a report -v` | none | `Employee: jsmith<br>Action: report<br>Verbose: on` | empty | 0; `-u` prints `ERROR: option -u requires an argument.`, empty stdout, status 2. |
| `bash 01-lessons/bash/15-getopts/examples/05-combined-short-options.sh -vf` | none | `Verbose: on<br>Force: on` | empty | 0; no options prints `Verbose: off<br>Force: off`, status 0. |
| `bash 01-lessons/bash/15-getopts/examples/06-optarg-variable.sh -u 'Team One'` | none | `OPTARG value: <Team One>` | empty | 0; `-u` prints `ERROR: -u requires a value.`, empty stdout, status 2. |
| `bash 01-lessons/bash/15-getopts/examples/07-optind-introduction.sh -v employee42` | none | `Verbose: on<br>OPTIND: 2<br>Arguments processed: 1<br>Next positional value: employee42` | empty | 0; no arguments prints `Verbose: off<br>OPTIND: 1<br>Arguments processed: 0`, status 0. It displays only the first remaining value. |
| `bash 01-lessons/bash/15-getopts/examples/08-invalid-option-default-mode.sh -x` | none | `getopts returned ? for an unsupported option.` | Bash default invalid-option diagnostic; exact text varies by Bash version and locale | 2; `-v` prints `Verbose flag selected.`, empty stderr, status 0. |
| `bash 01-lessons/bash/15-getopts/examples/09-silent-error-mode.sh -x` | none | empty | `ERROR: unsupported option: -x` | 2; `-v` prints `Verbose flag selected.<br>Options accepted.`, empty stderr, status 0. |
| `bash 01-lessons/bash/15-getopts/examples/10-missing-option-argument.sh -u` | none | empty | `ERROR: option -u requires an argument.` | 2; `-u jsmith` prints `Username value: jsmith`, empty stderr, status 0. |
| `bash 01-lessons/bash/15-getopts/examples/11-help-and-usage.sh -h` | none | `Usage: 11-help-and-usage.sh -h<br>       11-help-and-usage.sh -v` | empty | 0; `-v` prints `Help: off<br>Verbose: on`, empty stderr, status 0. `-hv` prints `ERROR: use -h alone.`, empty stdout, status 2. |
| `bash 01-lessons/bash/15-getopts/examples/12-required-option-validation.sh -u jsmith -a lock` | none | `Request: lock jsmith (simulation)` | empty | 0; no options prints `ERROR: option -u is required.<br>ERROR: option -a is required.`, empty stdout, status 2. `-u '' -a lock` prints `ERROR: username must not be empty.`, status 1. |
| `bash 01-lessons/bash/15-getopts/examples/13-repeated-options.sh -u jsmith -a report -vv` | none | `Employee: jsmith<br>Action: report<br>Verbose: on` | empty | 0; `-u first -u second` prints `ERROR: -u must not be repeated.`, empty stdout, status 2. |
| `bash 01-lessons/bash/15-getopts/examples/14-end-of-options-marker.sh -v -- -report` | none | `Verbose: on<br>OPTIND: 3<br>Remaining values: 1<br>First remaining value: -report` | empty | 0; `-v` prints `Verbose: on<br>OPTIND: 2<br>Remaining values: 0`, empty stderr, status 0. It counts and displays only the first remaining value. |
| `bash 01-lessons/bash/15-getopts/examples/15-option-argument-edge-cases.sh -u ''` | none | `Username value: <><br>OPTIND: 3` | empty | 0; `-u -v` prints `Username value: <-v><br>OPTIND: 3`, status 0; `-v` is consumed as the `-u` value. |
| `bash 01-lessons/bash/15-getopts/examples/16-administrative-option-workflow.sh -u jsmith -a lock -v` | none | `Request: lock<br>Employee: jsmith<br>Verbose: on<br>Execution mode: SIMULATION` | empty | 0; an unsupported action prints `ERROR: unsupported fictional action.`, empty stdout, status 1. An extra positional argument prints `ERROR: unexpected positional arguments.`, status 2. |

Example 13 rejects duplicate `-u` and `-a` but permits repeated `-v`. Example 16 uses the last occurrence of `-u` or `-a`; repeated `-v` leaves verbose mode on. The parser-focused demonstrations intentionally differ from administrative scripts that must complete all validation before printing a success report.

Examples 08, 09, 10, and 15 intentionally print inside the parsing loop. If a valid option is processed and printed before a later invalid option is encountered, stdout already contains a partial result even though parsing fails. For example, `bash 01-lessons/bash/15-getopts/examples/08-invalid-option-default-mode.sh -vx` prints `Verbose flag selected.<br>getopts returned ? for an unsupported option.` to stdout, emits Bash's version- and locale-dependent parser diagnostic to stderr, and returns status 2. `bash 01-lessons/bash/15-getopts/examples/09-silent-error-mode.sh -vx` prints `Verbose flag selected.` to stdout, emits `ERROR: unsupported option: -x` to stderr, and returns 2. `bash 01-lessons/bash/15-getopts/examples/10-missing-option-argument.sh -u jsmith -x` prints `Username value: jsmith` before the same unsupported-option diagnostic and status 2. `bash 01-lessons/bash/15-getopts/examples/15-option-argument-edge-cases.sh -u jsmith -x` prints `Username value: <jsmith>` before that diagnostic and status 2. This happens because parsing and printing occur in the same loop, before all arguments have been validated. These examples intentionally demonstrate parser behavior; a simulated administrative workflow should validate every option and value first, then print its success report only after validation succeeds.

## 10. Required live classroom demonstrations

**15-minute plan:**

1. **0–3 min:** Contrast `-v` with a positional username. Predict example 01 with `-v`, `-vf`, and `-x`.
2. **3–6 min:** Trace example 04's option string `:u:a:v`; explain the leading silent-mode colon, the colons after `u` and `a`, `OPTARG`, and each `case` branch.
3. **6–9 min:** Compare examples 08 and 09 for `-x`; show normal versus leading-colon silent error mode. Contrast `?` and `:` outcomes.
4. **9–12 min:** Demonstrate `-u -v`, `-u ''`, `-vujsmith`, and repeated options. Ask what the parser can and cannot validate.
5. **12–15 min:** Run example 14 with `-- -report`, then example 16. Inspect status and explain why no operation occurs before validation.

Required independent practice is the [account option validator](exercises/README.md). Optional advanced learning: consult the Bash manual's `getopts` section and trace how `OPTIND` moves for attached values and combined flags; do not build a shifting loop until Lesson 16.

## 11. Common mistakes

- Forgetting the colon after a value-taking option makes the next token a positional value instead of `OPTARG`.
- Using a leading colon when expecting Bash's default diagnostic behavior, or expecting `OPTERR=0` to activate silent mode.
- Writing bare `?` as a case pattern matches any one character; escape it as `\?`.
- Treating `OPTARG` as the offending option in normal error mode.
- Assuming `getopts` rejects repeated options, empty values, or extra positional arguments automatically.
- Assuming `-u -v` means two options: `-v` is consumed as the required `-u` value.
- Validating allowed actions with case-insensitive behavior when exact case is required.
- Printing a success report before option parsing and application validation have both completed.
- Using `shift` here; full positional argument manipulation is Lesson 16.

## 12. Troubleshooting

- **Unexpected missing-argument message:** Check the colon after the option in `OPTSTRING`.
- **No custom message in normal mode:** A leading colon changes the `?`/`:` behavior; `OPTERR` controls parser printing only in normal mode.
- **Wrong option character in the diagnostic:** In silent mode, use `OPTARG`; in normal mode, do not assume it is set.
- **An option-looking value disappears as an option:** Required option arguments consume the next token. Validate the value at application level.
- **Options after a word are not parsed:** `getopts` stops at the first non-option; `--` explicitly ends parsing.
- **Unexpected action case matching:** Disable inherited `nocasematch` before case-sensitive parsing/validation and verify with tests.
- **Repeated `getopts` call in a function behaves oddly:** `OPTIND` is parser state. Reset behavior and safe multi-parse patterns are deferred to Lesson 16.
- **Default error text differs:** Bash version and locale affect the builtin message; assert your own behavior in silent mode instead.

## 13. Student exercise

Write `03-exercises/session-02/account_option_validator.sh` from the [exercise contract](exercises/README.md). It accepts `-u`, `-a`, optional `-v`, and standalone `-h`; it validates a fictional request and prints a simulation. The contract, hints, and tests are provided, but no complete student solution is included.

## 14. Validation instructions

From the repository root:

```bash
bash -n 03-exercises/session-02/account_option_validator.sh
shellcheck 03-exercises/session-02/account_option_validator.sh
bash 01-lessons/bash/15-getopts/exercises/validate.sh
```

`bash -n` parses without running. ShellCheck checks common scripting mistakes. The standalone harness compares exact stdout, stderr, and status for 84 cases, including inherited `nocasematch`, closed streams, and literal hostile-looking input. A missing student script is a harness setup failure (status 70), not a test pass. Review the exercise guide for platform checks and limits.

## 15. Acceptance criteria

- Exactly the 16 example scripts exist and pass Bash syntax and ShellCheck.
- `getopts` and a `while`/`case` loop parse short flags and required values.
- Parser errors, application validation, duplicates, help, and positionals have deliberate behavior.
- The exercise preserves user values and enforces case-sensitive actions despite inherited `nocasematch`.
- No account operations are performed; output errors stop the script.
- All 84 exercise tests pass on the student script, with Linux lab checks and manual source review.

## 16. Knowledge check

1. What is an option?
2. What is a positional argument?
3. What makes `-v` a flag?
4. What does the colon after `u` mean?
5. What does a colon at the beginning of an option string mean?
6. What does `getopts` return while options remain?
7. Why is it commonly used in a `while` loop?
8. What value does the option variable contain?
9. When is `OPTARG` populated with an option's value?
10. What does `OPTIND` index?
11. What does `OPTERR` control?
12. Does `OPTERR=0` enable silent mode?
13. In normal mode, what option character is returned for an error?
14. In silent mode, what does `?` mean?
15. In silent mode, what does `:` mean?
16. What value does `OPTARG` contain for a silent unsupported option?
17. Why escape `?` in a case pattern?
18. How are `-vf` and `-v -f` interpreted?
19. How does `-ujsmith` differ from `-u jsmith`?
20. What happens when `-u` is followed by `-v`?
21. Does `getopts` reject duplicate `-u`?
22. Does `getopts` reject an empty `-u ''` value?
23. Does `getopts` reject an extra positional argument?
24. What does `--` do?
25. Does `getopts` provide `--verbose`?
26. What is one difference between `getopts` and external `getopt`?
27. Why separate parser errors from application validation?
28. Why validate all inputs before reporting success?
29. Why quote `"$OPTARG"`?
30. How can `nocasematch` affect option-value validation?
31. What does `$((OPTIND - 1))` preview?
32. Which lesson introduces `shift` and parser-state resets?
33. How should scripts handle a failed `printf`?
34. Why does default diagnostic wording vary?
35. What does the exercise's status 2 communicate?

## 17. Copilot learning prompts

Use prompts to build understanding rather than request a completed exercise:

1. Explain a `getopts` loop one line at a time.
2. Help me determine whether an option needs a colon in the option string.
3. Compare `OPTARG` in normal and silent error modes.
4. Give a hint for distinguishing `?` from `:` without writing my script.
5. Trace `OPTIND` for `-vujsmith`.
6. Explain what happens when an option argument begins with a hyphen.
7. Review my option parsing pseudocode for error precedence.
8. Help me design tests for duplicate options.
9. Explain why `--verbose` is not parsed as a long option.
10. Explain the difference between `OPTERR=0` and a leading colon.
11. Give feedback on my error-handling flow without filling in missing code.
12. Help me understand the `--` marker and remaining arguments.

## 18. Git checkpoint

Use the focused student branch `lesson-15-account-option-validator`. On the personal workstation, create or switch to the branch, inspect `git status`, then review and stage only the exercise script. Commit it with a descriptive message and push it to the personal GitHub fork. On the Linux lab, fetch the branch, switch to it, and use `git pull --ff-only` before repeating validation. `git switch -c BRANCH` creates a branch; `git add -- PATH` stages one path; `git diff --cached` reviews the staged version; `git commit -m MESSAGE` records it; `git push -u origin BRANCH` publishes it and sets upstream; `git fetch` downloads remote references; `git pull --ff-only` updates only when a fast-forward is possible. Confirm `origin` points to the personal fork. This teaches Git in the Bash workflow, not as a separate course; do not use SCP.

## 19. Connection to `poofuser.sh`

Lesson 15 builds on [Lesson 05](../05-conditional-statements/README.md), [Lesson 09](../09-exit-status-codes/README.md), [Lesson 11](../11-functions-variable-scope/README.md), [Lesson 13](../13-positional-parameters/README.md), and [Lesson 14](../14-case-statements/README.md). It prepares students for [Lesson 16](../16-optind-arithmetic-shift/README.md) and [Lesson 17](../17-for-and-while-loops/README.md), the Session 2 milestone `process_args.sh`, and final project `poofuser.sh`.

In the final project, `-d` will explicitly request account deletion, `-r` will request home-directory removal only together with `-d`, and `-a` will request home-directory archiving. This lesson only introduces option parsing and simulation. It does not provide the milestone or final project design; real account operations require privilege and account checks, protected-account safeguards, archive verification before modification, clear statuses, and dry-run validation.

## 20. Lesson summary

Use `getopts` to parse short options in a loop; use a colon after value-taking options, `OPTARG` for values, and `OPTIND` to understand parser position. Choose normal or silent error behavior intentionally, validate application rules yourself, and preserve input as data. Simulate administrative work until a later lesson designs and tests safe operations.

**Compatibility:** RHEL-compatible distributions provide Bash; verify the installed version and use the Linux lab for required validation. macOS commonly ships Bash 3.2, which supports the basic short-option features taught here. Windows Git Bash is useful for practice but does not replace Linux validation. Locale and Bash version can change default parser diagnostic wording. Keep scripts in Unix LF line endings and check that ShellCheck is installed.
