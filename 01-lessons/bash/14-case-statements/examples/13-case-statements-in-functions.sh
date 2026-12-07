#!/usr/bin/env bash
# Purpose: Return selection results from a reusable fictional classifier.
shopt -u nocasematch || { printf '%s\n' 'ERROR: could not disable nocasematch.' >&2; exit 1; }
classify_request() {
    case "$1" in
        report|review) printf 'Review category: %s\n' "$1" || return 1 ;;
        *) printf '%s\n' 'ERROR: unsupported request.' >&2 || return 1; return 1 ;;
    esac
}
classify_request "${1-report}" || exit 1
