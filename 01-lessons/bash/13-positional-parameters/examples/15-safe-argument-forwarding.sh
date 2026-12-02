#!/usr/bin/env bash
# Forward supplied data through functions without changing argument boundaries.

display_received_arguments() {
    printf 'Receiver argument count: %s\n' "$#" || return $?
    if [[ "$#" -eq 0 ]]; then
        printf '%s\n' 'Receiver got no arguments.' || return $?
    else
        printf 'Received literally: <%s>\n' "$@" || return $?
    fi
}

forward_arguments() {
    display_received_arguments "$@"
}

if forward_arguments "$@"; then
    exit 0
else
    forwarding_status=$?
fi

printf 'ERROR: forwarding failed with status %s.\n' "$forwarding_status" >&2 || exit $?
exit "$forwarding_status"
