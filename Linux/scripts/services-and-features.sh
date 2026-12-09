#!/bin/bash
# SPDX-License-Identifier: MIT
# Technical Security Review | Linux | Draft
# Bash 4+; local read-only collection. Review before running.
set -u
export LC_ALL=C

usage() {
    printf 'Usage: bash %s [--check-id ID]... | --list-checks | --help\n' "${0##*/}"
}

# Return codes used by check functions: 10 partial, 11 not_supported,
# 12 access_denied, 13 not_applicable. Other nonzero codes are errors.
need() {
    command -v "$1" >/dev/null 2>&1 || { printf 'Missing command: %s\n' "$1" >&2; return 11; }
}
readable_file() {
    local f=$1
    if [[ ! -e $f ]]; then printf 'File missing or not visible: %s\n' "$f" >&2; return 11; fi
    if [[ ! -f $f ]]; then printf 'Not a regular file: %s\n' "$f" >&2; return 11; fi
    if [[ ! -r $f ]]; then printf 'File not readable: %s\n' "$f" >&2; return 12; fi
}

# Fixed kernel interfaces; no mounting or probing of missing interfaces.
read_kernel() {
    readable_file "$1" || return $?
    cat -- "$1"
}
manager() {
    need systemctl || return $?
    local comm
    if [[ ! -d /run/systemd/system || ! -S /run/systemd/private ]]; then printf 'Local systemd manager not visible\n' >&2; return 11; fi
    read -r comm </proc/1/comm || return 11
    if [[ $comm != systemd ]]; then printf 'PID 1 is not systemd\n' >&2; return 11; fi
}
unit_files() {
    manager || return $?
    need awk || return $?
    local out
    out=$(systemctl --system --no-pager --no-legend --plain list-unit-files --type="$1") || return 1
    printf '%s\n' "$out" | awk 'NF>=2 {print $1, $2}'
}
installed() { unit_files service; }
sockets_timers() { unit_files socket,timer; }
loaded() {
    manager || return $?
    need awk || return $?
    local out
    out=$(systemctl --system --no-pager --no-legend --plain list-units --type=service --all) || return 1
    printf '%s\n' "$out" | awk 'NF>=4 {print $1, $2, $3, $4}'
}
schedule_metadata() {
    need stat || return $?
    local f count=0 bad=0
    for f in /etc/crontab /etc/anacrontab /etc/cron.d /etc/cron.hourly /etc/cron.daily /etc/cron.weekly /etc/cron.monthly; do
        if [[ -e $f || -L $f ]]; then
            ((count+=1)); stat -c '%n | %F | mode=%a uid=%u gid=%g' -- "$f" || bad=1
        fi
    done
    if ((bad)); then return 10; fi
    if ((!count)); then return 11; fi
    return 0
}

ids=(LIN-SVC-001 LIN-SVC-002 LIN-SVC-003 LIN-SVC-004)
declare -A titles functions modes
titles[LIN-SVC-001]='Installed System Service Units'
functions[LIN-SVC-001]=installed
modes[LIN-SVC-001]='Default'
titles[LIN-SVC-002]='Loaded System Service States'
functions[LIN-SVC-002]=loaded
modes[LIN-SVC-002]='Default'
titles[LIN-SVC-003]='Socket and Timer Unit Inventory'
functions[LIN-SVC-003]=sockets_timers
modes[LIN-SVC-003]='Default'
titles[LIN-SVC-004]='Scheduled Task Configuration Metadata'
functions[LIN-SVC-004]=schedule_metadata
modes[LIN-SVC-004]='Opt-in'

selected=()
selected_count=0
while (( $# )); do
    case $1 in
        --check-id)
            if (( $# < 2 )); then usage >&2; exit 2; fi
            id=$2
            if [[ ! $id =~ ^LIN-[A-Z]+-[0-9]{3}$ ]]; then printf 'Invalid check ID: %s\n' "$id" >&2; exit 2; fi
            found=0
            for known in "${ids[@]}"; do [[ $known == "$id" ]] && found=1; done
            if (( ! found )); then printf 'Unknown or manual-only check: %s\n' "$id" >&2; exit 2; fi
            duplicate=0
            for known in ${selected[@]+"${selected[@]}"}; do [[ $known == "$id" ]] && duplicate=1; done
            if (( ! duplicate )); then selected+=("$id"); ((selected_count+=1)); fi
            shift 2 ;;
        --list-checks)
            if (( $# != 1 || selected_count != 0 )); then usage >&2; exit 2; fi
            for id in "${ids[@]}"; do printf '%s\t%s\t%s\n' "$id" "${titles[$id]}" "${modes[$id]}"; done
            exit 0 ;;
        --help)
            if (( $# != 1 || selected_count != 0 )); then usage >&2; exit 2; fi
            usage; exit 0 ;;
        *) usage >&2; exit 2 ;;
    esac
done
if (( selected_count == 0 )); then selected=()
    for id in "${ids[@]}"; do
        if [[ ${modes[$id]} == Default ]]; then selected+=("$id"); fi
    done
fi
if [[ $(uname -s) != Linux ]]; then printf 'Linux is required.\n' >&2; exit 2; fi
failed=0
for id in "${selected[@]}"; do
    printf '\n=== %s | %s ===\n' "$id" "${titles[$id]}"
    printf 'CollectedAtUtc: %s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
    printf 'Evidence:\n'
    ( "${functions[$id]}" )
    rc=$?
    case $rc in
        0) status=collected ;;
        10) status=partial ;;
        11) status=not_supported ;;
        12) status=access_denied ;;
        13) status=not_applicable ;;
        *) status=error ;;
    esac
    printf 'CollectionStatus: %s\n=== END %s ===\n' "$status" "$id"
    if [[ $status != collected && $status != not_applicable ]]; then failed=1; fi
done
exit "$failed"
