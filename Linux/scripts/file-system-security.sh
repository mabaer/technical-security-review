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
mount_flags() {
    need awk || return $?
    readable_file /proc/self/mountinfo || return $?
    awk '
    $5 ~ /^(\/|\/boot|\/boot\/efi|\/home|\/tmp|\/var|\/var\/tmp|\/var\/log|\/var\/log\/audit|\/dev\/shm|\/proc|\/sys)$/ {
        flags=""; n=split($6,a,","); for(i=1;i<=n;i++) if(a[i] ~ /^(ro|rw|nosuid|nodev|noexec)$/) flags=flags (flags==""?"":",") a[i];
        print "target=" $5, "mount_id=" $1, "flags=" flags; seen++
    } END {if(!seen) print "No selected exact mountpoint entries observed"}' /proc/self/mountinfo
}
fstab_flags() {
    need awk || return $?
    if [[ -L /etc/fstab ]]; then printf 'Symlinked fstab not read\n' >&2; return 11; fi
    readable_file /etc/fstab || return $?
    awk '
    /^[[:space:]]*#/ || NF<4 {next}
    $2 ~ /^(\/|\/boot|\/boot\/efi|\/home|\/tmp|\/var|\/var\/tmp|\/var\/log|\/var\/log\/audit|\/dev\/shm|\/proc|\/sys)$/ {
        flags=""; n=split($4,a,","); for(i=1;i<=n;i++) if(a[i] ~ /^(defaults|ro|rw|nosuid|suid|nodev|dev|noexec|exec|noauto|auto|user|users|nouser)$/) flags=flags (flags==""?"":",") a[i];
        print "line=" FNR, "target=" $2, "selected_flags=" flags; seen++
    } END {if(!seen) print "No selected exact target entries observed"}' /etc/fstab
}
metadata() {
    need stat || return $?
    local f count=0 bad=0
    for f in "$@"; do
        if [[ -e $f || -L $f ]]; then
            ((count+=1)); stat -c '%n | %F | mode=%a uid=%u gid=%g' -- "$f" || bad=1
        else printf 'Not visible: %s\n' "$f"; fi
    done
    if ((bad)); then return 10; fi
    if ((!count)); then return 11; fi
    return 0
}
critical_metadata() { metadata /etc/passwd /etc/group /etc/shadow /etc/gshadow /etc/sudoers /etc/ssh/sshd_config /etc/fstab; }
temp_metadata() { metadata /tmp /var/tmp /dev/shm; }

ids=(LIN-FS-001 LIN-FS-002 LIN-FS-003 LIN-FS-004)
declare -A titles functions modes
titles[LIN-FS-001]='Live Mount Security Flags'
functions[LIN-FS-001]=mount_flags
modes[LIN-FS-001]='Default'
titles[LIN-FS-002]='Configured Mount Security Flags'
functions[LIN-FS-002]=fstab_flags
modes[LIN-FS-002]='Default'
titles[LIN-FS-003]='Security-Relevant File Metadata'
functions[LIN-FS-003]=critical_metadata
modes[LIN-FS-003]='Default'
titles[LIN-FS-004]='Temporary Directory Metadata'
functions[LIN-FS-004]=temp_metadata
modes[LIN-FS-004]='Opt-in'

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
