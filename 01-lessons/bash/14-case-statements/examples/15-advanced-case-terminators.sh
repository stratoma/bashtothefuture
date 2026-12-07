#!/usr/bin/env bash
# Purpose: Demonstrate optional Bash 4.0+ case terminators in a child.
if (( BASH_VERSINFO[0] < 4 )); then
    printf '%s\n' 'ERROR: this optional demonstration requires Bash 4.0 or newer.' >&2 || exit 1
    exit 1
fi
# Keep newer syntax in a quoted heredoc: older Bash parses only this parent.
if "$BASH" <<'ADVANCED_CASE'
case report in
    report) printf '%s\n' 'Matched report; execute next branch.' || exit 1 ;&
    lock) printf '%s\n' 'Next body ran without testing lock.' || exit 1 ;;
esac
case report in
    report) printf '%s\n' 'Matched report; test remaining patterns.' || exit 1 ;;&
    lock) printf '%s\n' 'Unexpected lock match.' || exit 1 ;;
    r*) printf '%s\n' 'Later r* pattern matched.' || exit 1 ;;
esac
ADVANCED_CASE
then
    :
else
    printf '%s\n' 'ERROR: advanced demonstration failed.' >&2 || exit 1
    exit 1
fi
