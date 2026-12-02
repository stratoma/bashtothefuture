#!/usr/bin/env bash
# Distinguish missing, explicitly empty, and populated positional parameters.

display_parameter() {
    local name=$1
    local state=$2
    local value=${3-}

    if [[ "$state" == missing ]]; then
        printf 'Argument %s: (not supplied)\n' "$name" || return $?
    elif [[ "$state" == empty ]]; then
        printf 'Argument %s: (explicitly empty)\n' "$name" || return $?
    else
        printf 'Argument %s: <%s>\n' "$name" "$value" || return $?
    fi
}

printf 'Invocation name (%s): <%s>\n' "\$0" "$0" || exit $?
printf 'Argument count (%s): %s\n' "\$#" "$#" || exit $?

if [[ "$#" -ge 1 ]]; then
    if [[ -z "$1" ]]; then
        display_parameter "\$1" empty || exit $?
    else
        display_parameter "\$1" populated "$1" || exit $?
    fi
else
    display_parameter "\$1" missing || exit $?
fi

if [[ "$#" -ge 2 ]]; then
    if [[ -z "$2" ]]; then
        display_parameter "\$2" empty || exit $?
    else
        display_parameter "\$2" populated "$2" || exit $?
    fi
else
    display_parameter "\$2" missing || exit $?
fi

if [[ "$#" -ge 3 ]]; then
    if [[ -z "$3" ]]; then
        display_parameter "\$3" empty || exit $?
    else
        display_parameter "\$3" populated "$3" || exit $?
    fi
else
    display_parameter "\$3" missing || exit $?
fi

exit 0
