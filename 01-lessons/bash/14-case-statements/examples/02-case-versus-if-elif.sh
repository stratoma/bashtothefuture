#!/usr/bin/env bash
# Purpose: Compare equality tests with a case selection.
shopt -u nocasematch || { printf '%s\n' 'ERROR: could not disable nocasematch.' >&2; exit 1; }
request=${1-report}
if [[ "$request" == report ]]; then
    description='report'
elif [[ "$request" == lock ]]; then
    description='lock'
else
    printf '%s\n' 'ERROR: unsupported request.' >&2 || exit 1
    exit 1
fi
case "$request" in
    report|lock) printf 'Both selectors accepted: %s\n' "$description" || exit 1 ;;
    *) printf '%s\n' 'ERROR: selectors disagree.' >&2 || exit 1; exit 1 ;;
esac
