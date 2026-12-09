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

# Inspect standard local paths only. No sshd invocation, include expansion or key reads.
ssh_files() {
    local mode=$1 dir=/etc/ssh/sshd_config.d f ok=0 bad=0 denied=0 rc
    local -a paths=(/etc/ssh/sshd_config)
    if [[ -L /etc/ssh ]]; then printf 'Symlink SSH directory skipped\n' >&2; return 11; fi
    if [[ ! -d /etc/ssh ]]; then return 11; fi
    if [[ ! -r /etc/ssh || ! -x /etc/ssh ]]; then return 12; fi
    if [[ -L $dir ]]; then
        printf 'Symlink drop-in directory not traversed: %s\n' "$dir" >&2; bad=1
    elif [[ -d $dir ]]; then
        if [[ ! -r $dir || ! -x $dir ]]; then denied=1; bad=1
        else for f in "$dir"/*.conf; do [[ -e $f || -L $f ]] && paths+=("$f"); done; fi
    elif [[ -e $dir ]]; then bad=1; fi
    if [[ $mode == metadata ]]; then
        need stat || return $?
        if [[ -e $dir || -L $dir ]]; then
            if stat -c '%n | %F | mode=%a uid=%u gid=%g' -- "$dir"; then :; else bad=1; fi
        fi
    else need awk || return $?; fi
    for f in "${paths[@]}"; do
        if [[ ! -e $f && ! -L $f ]]; then printf 'Missing or not visible: %s\n' "$f" >&2; bad=1; continue; fi
        if [[ $mode == metadata ]]; then
            if stat -c '%n | %F | mode=%a uid=%u gid=%g' -- "$f"; then ((ok+=1)); else bad=1; fi
        else
            if [[ -L $f || ! -f $f ]]; then printf 'Skipped symlink/non-regular file: %s\n' "$f" >&2; bad=1; continue; fi
            if [[ ! -r $f ]]; then printf 'Unreadable: %s\n' "$f" >&2; denied=1; bad=1; continue; fi
            printf 'Source: %s\n' "$f"
            ssh_parse "$mode" "$f"; rc=$?
            if ((rc==0)); then ((ok+=1)); elif ((rc==10)); then ((ok+=1)); bad=1; else bad=1; fi
        fi
    done
    if ((bad)); then if ((ok)); then return 10; elif ((denied)); then return 12; else return 11; fi; fi
    if ((!ok)); then return 11; fi
}
# Extract simple selected literal settings, not a complete OpenSSH parser.
# Do not print arbitrary arguments (commands, paths, patterns or Match expressions).
ssh_parse() {
    awk -v mode="$1" '
    /^[[:space:]]*(#|$)/ {next}
    {s=$0; sub(/^[[:space:]]+/,"",s); k=s; sub(/[[:space:]=].*$/, "",k); k=tolower(k);
     if(k=="include" || k=="match") {print NR ": " k " (arguments omitted; scope unresolved)"; n++; next}
     sub(/^[^[:space:]=]+[[:space:]]*=?[[:space:]]*/,"",s); sub(/[[:space:]]+#.*/,"",s); sub(/[[:space:]]+$/,"",s);
     if(mode=="auth" && k~/^(permitrootlogin|passwordauthentication|pubkeyauthentication|kbdinteractiveauthentication|challengeresponseauthentication|usepam|permitemptypasswords|hostbasedauthentication|gssapiauthentication|kerberosauthentication|ignorerhosts|strictmodes|maxauthtries|authenticationmethods)$/) {
       if(k=="authenticationmethods") valid=(s~/^([[:alnum:]_:-]+)([ ,]+[[:alnum:]_:-]+)*$/); else if(k=="maxauthtries") valid=(s~/^[0-9]+$/); else valid=(s~/^(yes|no|prohibit-password|without-password|forced-commands-only|shosts-only)$/)
     } else if(mode=="session" && k~/^(allowagentforwarding|allowtcpforwarding|allowstreamlocalforwarding|disableforwarding|gatewayports|x11forwarding|permittty|permittunnel|permituserrc|permituserenvironment|maxsessions|maxstartups|logingracetime|clientaliveinterval|clientalivecountmax)$/) {
       valid=(s~/^(yes|no|all|local|remote|clientspecified|point-to-point|ethernet)$/ || s~/^[0-9]+(:[0-9]+)?(:[0-9]+)?$/ || s~/^[0-9]+[smhdwSMHDW]$/)
     } else if(mode=="crypto" && k~/^(ciphers|macs|kexalgorithms|hostkeyalgorithms|pubkeyacceptedalgorithms|pubkeyacceptedkeytypes|casignaturealgorithms|hostbasedacceptedalgorithms|requiredrsasize)$/) {
       valid=(s~/^[+^-]?[[:alnum:]_.*?@+-]+(,[[:alnum:]_.*?@+-]+)*$/)
     } else if(mode=="boundary" && k~/^(allowusers|denyusers|allowgroups|denygroups|authorizedkeysfile|authorizedkeyscommand|authorizedkeyscommanduser|authorizedprincipalsfile|authorizedprincipalscommand|authorizedprincipalscommanduser|trustedusercakeys|revokedkeys|forcecommand|chrootdirectory|permitopen|permitlisten|hostkey|hostcertificate)$/) {print NR ": " k " (arguments omitted)"; n++; next}
     else next;
     if(valid) print NR ": " k " " s; else {print NR ": " k " (value omitted or unparsed)"; bad=1}; n++
    } END {if(!n) print "No selected explicit directives found"; if(bad) exit 10}' "$2"
}
ssh_metadata() { ssh_files metadata; }
ssh_auth() { ssh_files auth; }
ssh_session() { ssh_files session; }
ssh_crypto() { ssh_files crypto; }
ssh_boundary() { ssh_files boundary; }
ssh_host_metadata() {
    need stat || return $?
    local f ok=0 bad=0
    if [[ -L /etc/ssh || ! -d /etc/ssh ]]; then return 11; fi
    if [[ ! -r /etc/ssh || ! -x /etc/ssh ]]; then return 12; fi
    for f in /etc/ssh/ssh_host_*_key /etc/ssh/ssh_host_*_key.pub; do
        [[ -e $f || -L $f ]] || continue
        if stat -c '%n | %F | mode=%a uid=%u gid=%g' -- "$f"; then ((ok+=1)); else bad=1; fi
    done
    if ((bad)); then if ((ok)); then return 10; else return 1; fi; fi
    if ((!ok)); then printf 'No conventional host key files visible\n' >&2; return 11; fi
}

ids=(LIN-SSH-001 LIN-SSH-002 LIN-SSH-003 LIN-SSH-004 LIN-SSH-005 LIN-SSH-006)
declare -A titles functions modes
titles[LIN-SSH-001]='SSH Server Configuration File Metadata'
functions[LIN-SSH-001]=ssh_metadata
modes[LIN-SSH-001]='Default'
titles[LIN-SSH-002]='SSH Authentication Configuration'
functions[LIN-SSH-002]=ssh_auth
modes[LIN-SSH-002]='Default'
titles[LIN-SSH-003]='SSH Forwarding & Session Restrictions'
functions[LIN-SSH-003]=ssh_session
modes[LIN-SSH-003]='Default'
titles[LIN-SSH-004]='SSH Cryptographic Configuration'
functions[LIN-SSH-004]=ssh_crypto
modes[LIN-SSH-004]='Default'
titles[LIN-SSH-005]='SSH Access & Trust Boundary Indicators'
functions[LIN-SSH-005]=ssh_boundary
modes[LIN-SSH-005]='Opt-in'
titles[LIN-SSH-006]='SSH Host Key File Metadata'
functions[LIN-SSH-006]=ssh_host_metadata
modes[LIN-SSH-006]='Opt-in'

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
