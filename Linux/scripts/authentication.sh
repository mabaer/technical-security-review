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

# Read only standard local files; never invoke PAM or NSS lookups.
nss_sources() {
    readable_file /etc/nsswitch.conf || return $?
    need awk || return $?
    awk '/^[[:space:]]*(passwd|group|shadow|initgroups|netgroup)[[:space:]]*:/ {sub(/#.*/, ""); print NR ": " $0; n++} END {if(!n) print "No selected explicit source entries found"}' /etc/nsswitch.conf
}
# Metadata only; do not dereference symlink entries.
metadata() {
    need stat || return $?
    local f ok=0 bad=0
    for f in "$@"; do
        if [[ -e $f || -L $f ]]; then
            if stat -c '%n | %F | mode=%a uid=%u gid=%g' -- "$f"; then ((ok+=1)); else bad=1; fi
        fi
    done
    if ((bad)); then if ((ok)); then return 10; else return 1; fi; fi
    if ((!ok)); then printf 'No standard files visible\n' >&2; return 11; fi
}
pam_inventory() {
    local dir=/etc/pam.d f
    local -a paths=(/etc/pam.conf "$dir")
    if [[ -L $dir ]]; then metadata "${paths[@]}"; printf 'Symlink directory not enumerated\n' >&2; return 10; fi
    if [[ -d $dir ]]; then
        if [[ ! -r $dir || ! -x $dir ]]; then metadata "${paths[@]}"; printf 'Directory not readable/searchable\n' >&2; return 10; fi
        for f in "$dir"/*; do [[ -e $f || -L $f ]] && paths+=("$f"); done
    fi
    metadata "${paths[@]}"
}
# Lexical inventory, not a PAM interpreter. Do not output module arguments.
pam_parse() {
    awk '
    /^[[:space:]]*(#|$)/ {next}
    {s=$0; sub(/^[[:space:]]+/,"",s); sub(/[[:space:]]+#.*/,"",s);
     if(s~/^@include([[:space:]]|$)/) {print NR ": INCLUDE_DIRECTIVE"; next}
     if(s~/\\[[:space:]]*$/) {print NR ": CONTINUATION_NOT_PARSED"; bad=1; skip=1; next}
     if(skip) {skip=0; next}
     t=s; sub(/[[:space:]].*$/, "",t); sub(/^-/,"",t);
     if(t!~/^(auth|account|password|session)$/) {print NR ": UNPARSED_ENTRY"; bad=1; next}
     sub(/^[^[:space:]]+[[:space:]]+/,"",s);
     if(s~/^\[/) {if(!match(s,/^\[[^]]+\][[:space:]]+/)) {print NR ": UNPARSED_CONTROL"; bad=1; next}; c="extended"; s=substr(s,RLENGTH+1)}
     else {c=s; sub(/[[:space:]].*$/, "",c); sub(/^[^[:space:]]+[[:space:]]+/,"",s)}
     if(c~/^(include|substack)$/) {print NR ": " t " " c " (target omitted)"; next}
     if(c!~/^(required|requisite|sufficient|optional|extended)$/) {print NR ": UNPARSED_CONTROL"; bad=1; next}
     m=s; sub(/[[:space:]].*$/, "",m); sub(/^.*\//,"",m);
     if(m!~/^[[:alnum:]_.+-]+\.so$/) {print NR ": " t " " c " MODULE_UNPARSED"; bad=1; next}
     print NR ": " t " " c " " m
    } END {if(bad) exit 10}' "$1"
}
pam_stack() {
    need awk || return $?
    local dir=/etc/pam.d f ok=0 bad=0 denied=0 rc
    if [[ -L $dir ]]; then printf 'Symlink directory skipped\n' >&2; return 11; fi
    if [[ ! -d $dir ]]; then printf 'Standard PAM directory missing or not visible\n' >&2; return 11; fi
    if [[ ! -r $dir || ! -x $dir ]]; then return 12; fi
    for f in "$dir"/*; do
        [[ -e $f || -L $f ]] || continue
        if [[ -L $f || ! -f $f ]]; then printf 'Skipped non-regular or symlink: %s\n' "$f" >&2; bad=1; continue; fi
        if [[ ! -r $f ]]; then printf 'Unreadable: %s\n' "$f" >&2; denied=1; bad=1; continue; fi
        printf 'Source: %s\n' "$f"
        pam_parse "$f"; rc=$?
        if ((rc==0)); then ((ok+=1)); elif ((rc==10)); then ((ok+=1)); bad=1; else bad=1; fi
    done
    if ((bad)); then if ((ok)); then return 10; elif ((denied)); then return 12; else return 10; fi; fi
    if ((!ok)); then return 11; fi
}
restriction_metadata() {
    metadata /etc/security/access.conf /etc/security/access.d /etc/security/time.conf /etc/nologin /run/nologin /etc/securetty
}

ids=(LIN-AUTH-001 LIN-AUTH-002 LIN-AUTH-003 LIN-AUTH-004)
declare -A titles functions modes
titles[LIN-AUTH-001]='NSS Identity Source Configuration'
functions[LIN-AUTH-001]=nss_sources
modes[LIN-AUTH-001]='Default'
titles[LIN-AUTH-002]='PAM Configuration File Inventory'
functions[LIN-AUTH-002]=pam_inventory
modes[LIN-AUTH-002]='Default'
titles[LIN-AUTH-003]='PAM Module & Control Flow Inventory'
functions[LIN-AUTH-003]=pam_stack
modes[LIN-AUTH-003]='Opt-in'
titles[LIN-AUTH-004]='Authentication Restriction File Metadata'
functions[LIN-AUTH-004]=restriction_metadata
modes[LIN-AUTH-004]='Default'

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
