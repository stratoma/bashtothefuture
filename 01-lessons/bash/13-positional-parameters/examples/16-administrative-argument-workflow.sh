#!/usr/bin/env bash
# Validate a fictional backup plan and print a read-only administrative report.

report_validation_error() {
    printf 'ERROR: %s\n' "$1" >&2 || return $?
}

print_usage() {
    printf 'Usage: %s SOURCE_PATH DESTINATION_PATH [DEPARTMENT]\n' "$0" >&2 || return $?
}

validate_backup_plan() {
    local validation_status=0

    if [[ "$#" -lt 2 || "$#" -gt 3 ]]; then
        report_validation_error 'expected a source, destination, and optional department.' || return $?
        print_usage || return $?
        return 2
    fi

    if [[ -z "$1" ]]; then
        report_validation_error 'backup source must not be empty.' || return $?
        validation_status=1
    fi
    if [[ -z "$2" ]]; then
        report_validation_error 'backup destination must not be empty.' || return $?
        validation_status=1
    fi
    if [[ "$#" -eq 3 && -z "$3" ]]; then
        report_validation_error 'department must not be empty when supplied.' || return $?
        validation_status=1
    fi

    return "$validation_status"
}

render_backup_plan() {
    local department=${3-Operations}

    printf '%s\n' 'Fictional backup plan: REVIEW ONLY' || return $?
    printf 'Source path: <%s>\n' "$1" || return $?
    printf 'Destination path: <%s>\n' "$2" || return $?
    printf 'Responsible department: <%s>\n' "$department" || return $?
    printf '%s\n' 'No files were read, copied, or changed.' || return $?
}

if validate_backup_plan "$@"; then
    if render_backup_plan "$@"; then
        exit 0
    else
        report_status=$?
        printf 'ERROR: report output failed with status %s.\n' "$report_status" >&2 || exit $?
        exit "$report_status"
    fi
else
    validation_status=$?
fi

exit "$validation_status"
