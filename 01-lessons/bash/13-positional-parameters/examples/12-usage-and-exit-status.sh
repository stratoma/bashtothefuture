#!/usr/bin/env bash
# Validate a fictional service report request and demonstrate usage/status handling.

print_usage() {
    printf 'Usage: %s SERVICE_NAME CONFIGURATION_PATH [REPORT_LABEL]\n' "$0" >&2
}

if [[ "$#" -lt 2 || "$#" -gt 3 ]]; then
    printf 'ERROR: expected two or three arguments; received %s.\n' "$#" >&2 || exit $?
    print_usage || exit $?
    exit 2
fi

validation_status=0
if [[ -z "$1" ]]; then
    printf '%s\n' 'ERROR: service name must not be empty.' >&2 || exit $?
    validation_status=1
fi
if [[ -z "$2" ]]; then
    printf '%s\n' 'ERROR: configuration path must not be empty.' >&2 || exit $?
    validation_status=1
fi
if [[ "$#" -eq 3 && -z "$3" ]]; then
    printf '%s\n' 'ERROR: report label must not be empty when supplied.' >&2 || exit $?
    validation_status=1
fi
if [[ "$validation_status" -ne 0 ]]; then
    exit "$validation_status"
fi

if [[ "$#" -eq 2 ]]; then
    report_label='preflight'
else
    report_label=$3
fi

printf '%s\n' 'Fictional service report: ready for review' || exit $?
printf 'Service: %s\n' "$1" || exit $?
printf 'Configuration path supplied: <%s>\n' "$2" || exit $?
printf 'Report label: %s\n' "$report_label" || exit $?
exit 0
