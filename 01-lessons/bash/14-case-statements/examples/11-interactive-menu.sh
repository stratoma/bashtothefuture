#!/usr/bin/env bash
# Purpose: Read one fictional menu selection without looping on EOF.
printf '%s\n' '1) Review  2) Quit' 'Selection:' || exit 1
if IFS= read -r selection; then
    case "$selection" in
        1) printf '%s\n' 'Review selected (simulation).' || exit 1 ;;
        2) printf '%s\n' 'Quit selected.' || exit 1 ;;
        '') printf '%s\n' 'ERROR: selection is empty.' >&2 || exit 1; exit 1 ;;
        *) printf 'ERROR: invalid selection: %s\n' "$selection" >&2 || exit 1; exit 1 ;;
    esac
else
    printf '%s\n' 'ERROR: could not read a complete selection (EOF or input error).' >&2 || exit 1
    exit 1
fi
