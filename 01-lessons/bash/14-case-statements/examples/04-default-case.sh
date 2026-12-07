#!/usr/bin/env bash
# Purpose: Reject unknown fictional actions with a default branch.
shopt -u nocasematch || { printf '%s\n' 'ERROR: could not disable nocasematch.' >&2; exit 1; }
action=${1-review}
case "$action" in
    review) printf '%s\n' 'Review selected.' || exit 1 ;;
    *) printf 'ERROR: unsupported action: %s\n' "$action" >&2 || exit 1; exit 1 ;;
esac
