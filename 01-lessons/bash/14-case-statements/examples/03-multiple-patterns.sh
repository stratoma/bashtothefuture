#!/usr/bin/env bash
# Purpose: Group alternative fictional request patterns.
shopt -u nocasematch || { printf '%s\n' 'ERROR: could not disable nocasematch.' >&2; exit 1; }
request=${1-status}
case "$request" in
    status|report) printf '%s\n' 'Read-only review selected.' || exit 1 ;;
    lock|unlock) printf '%s\n' 'Account change simulation selected.' || exit 1 ;;
    *) printf '%s\n' 'ERROR: unsupported request.' >&2 || exit 1; exit 1 ;;
esac
