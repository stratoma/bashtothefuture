#!/usr/bin/env bash
# Purpose: Show that option arguments may be empty or look like options.
shopt -u nocasematch || { printf '%s\n' 'ERROR: could not disable nocasematch.' >&2; exit 1; }
while getopts ':u:v' option; do
    case "$option" in
        u) printf 'Username value: <%s>\n' "$OPTARG" || exit 1 ;;
        v) printf '%s\n' 'Verbose flag selected.' || exit 1 ;;
        :) printf 'ERROR: option -%s requires an argument.\n' "$OPTARG" >&2 || exit 1; exit 2 ;;
        \?) printf 'ERROR: unsupported option: -%s\n' "$OPTARG" >&2 || exit 1; exit 2 ;;
    esac
done
printf 'OPTIND: %s\n' "$OPTIND" || exit 1
