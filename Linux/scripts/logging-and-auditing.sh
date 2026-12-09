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

# Fixed standard paths only; no event files, rule payloads or destination values.
# Metadata is numeric and does not dereference final symlink entries.
metadata_inventory() {
    need stat || return $?
    local f dir ok=0 bad=0 denied=0
    local -a files=()
    while (($#)); do
        case $1 in
            --dir)
                dir=$2; shift 2
                [[ -e $dir || -L $dir ]] || continue
                files+=("$dir")
                if [[ -L $dir ]]; then printf 'Symlink directory not enumerated: %s\n' "$dir" >&2; bad=1; continue; fi
                if [[ ! -d $dir ]]; then bad=1; continue; fi
                if [[ ! -r $dir || ! -x $dir ]]; then denied=1; bad=1; continue; fi
                for f in "$dir"/*; do [[ -e $f || -L $f ]] && files+=("$f"); done ;;
            *) files+=("$1"); shift ;;
        esac
    done
    for f in ${files[@]+"${files[@]}"}; do
        [[ -e $f || -L $f ]] || continue
        if stat -c '%n | %F | mode=%a uid=%u gid=%g' -- "$f"; then ((ok+=1)); else bad=1; fi
    done
    if ((bad)); then if ((ok)); then return 10; elif ((denied)); then return 12; else return 1; fi; fi
    if ((!ok)); then printf 'No standard paths visible\n' >&2; return 11; fi
    return 0
}
audit_metadata() { metadata_inventory /etc/audit/audit.rules --dir /etc/audit/rules.d; }
syslog_metadata() { metadata_inventory /etc/rsyslog.conf --dir /etc/rsyslog.d /etc/syslog-ng/syslog-ng.conf --dir /etc/syslog-ng/conf.d; }
plugin_metadata() { metadata_inventory --dir /etc/audit/plugins.d --dir /etc/audisp/plugins.d; }
# Only emit known scalar forms; omit arbitrary strings, paths and arguments.
audit_config() {
    need awk || return $?
    local f=/etc/audit/auditd.conf
    if [[ -L $f ]]; then printf 'Symlink not followed: %s\n' "$f" >&2; return 10; fi
    readable_file "$f" || return $?
    printf 'Source: %s\n' "$f"
    awk '
    /^[[:space:]]*(#|$)/ {next}
    {p=index($0,"="); if(!p) next; k=tolower(substr($0,1,p-1)); gsub(/[[:space:]]/,"",k);
     if(k!~/^(local_events|write_logs|log_format|flush|freq|max_log_file|num_logs|max_log_file_action|space_left|space_left_action|admin_space_left|admin_space_left_action|disk_full_action|disk_error_action|q_depth|overflow_action|max_restarts|priority_boost|end_of_event_timeout)$/) next;
     v=substr($0,p+1); sub(/[[:space:]]*#.*/,"",v); gsub(/^[[:space:]]+|[[:space:]]+$/,"",v);
     if(v~/^([0-9]+%?|yes|no|raw|enriched|none|incremental|incremental_async|data|sync|ignore|syslog|rotate|keep_logs|suspend|single|halt|email|exec)$/ || tolower(v)~/^(yes|no|raw|enriched|none|incremental|incremental_async|data|sync|ignore|syslog|rotate|keep_logs|suspend|single|halt|email|exec)$/) print NR ": " k " = " v;
     else {print NR ": " k " = [value omitted; manual review]"; bad=1}; n++}
     END {if(!n) print "No selected explicit settings found"; if(bad) exit 10}' "$f"
}
audit_status() { need auditctl || return $?; auditctl -s; }
# Read selected keys only in [Journal]; report file-level evidence, not precedence.
journal_parse() {
    awk '
    /^[[:space:]]*(#|;|$)/ {next}
    /^[[:space:]]*\[/ {s=$0; gsub(/^[[:space:]]+|[[:space:]]+$/,"",s); journal=(s=="[Journal]"); next}
    journal {p=index($0,"="); if(!p) next; k=substr($0,1,p-1); gsub(/[[:space:]]/,"",k);
     if(k!~/^(Storage|Compress|Seal|SplitMode|SyncIntervalSec|RateLimitIntervalSec|RateLimitBurst|SystemMaxUse|SystemKeepFree|SystemMaxFileSize|SystemMaxFiles|RuntimeMaxUse|RuntimeKeepFree|RuntimeMaxFileSize|RuntimeMaxFiles|MaxFileSec|MaxRetentionSec|ForwardToSyslog|ForwardToKMsg|ForwardToConsole|ForwardToWall|MaxLevelStore|MaxLevelSyslog|MaxLevelKMsg|MaxLevelConsole|MaxLevelWall)$/) next;
     v=substr($0,p+1); gsub(/^[[:space:]]+|[[:space:]]+$/,"",v);
     if(v~/^([0-9]+([KMGTPEmshdw]|ms|us|min|month|year|infinity)?|yes|no|true|false|on|off|persistent|volatile|auto|none|uid|emerg|alert|crit|err|warning|notice|info|debug|infinity|)$/) print NR ": " k " = " v;
     else {print NR ": " k " = [value omitted; manual review]"; bad=1}; n++}
     END {if(!n) print "No selected explicit settings found"; if(bad) exit 10}' "$1"
}
journal_config() {
    need awk || return $?
    local dir f ok=0 bad=0 denied=0 rc
    local -a files=()
    for dir in /usr/lib/systemd /usr/local/lib/systemd /run/systemd /etc/systemd; do
        f=$dir/journald.conf; [[ -e $f || -L $f ]] && files+=("$f")
        dir=$dir/journald.conf.d
        [[ -e $dir || -L $dir ]] || continue
        if [[ -L $dir || ! -d $dir ]]; then printf 'Drop-in directory not enumerated: %s\n' "$dir" >&2; bad=1; continue; fi
        if [[ ! -r $dir || ! -x $dir ]]; then denied=1; bad=1; continue; fi
        for f in "$dir"/*.conf; do [[ -e $f || -L $f ]] && files+=("$f"); done
    done
    for f in ${files[@]+"${files[@]}"}; do
        if [[ -L $f || ! -f $f ]]; then printf 'Skipped symlink or non-regular file: %s\n' "$f" >&2; bad=1; continue; fi
        if [[ ! -r $f ]]; then printf 'Unreadable: %s\n' "$f" >&2; bad=1; denied=1; continue; fi
        printf 'Source: %s\n' "$f"
        journal_parse "$f"; rc=$?
        if ((rc==0)); then ((ok+=1)); elif ((rc==10)); then ((ok+=1)); bad=1; else bad=1; fi
    done
    if ((bad)); then if ((ok)); then return 10; elif ((denied)); then return 12; else return 10; fi; fi
    if ((!ok)); then printf 'No standard journald configuration files visible\n' >&2; return 11; fi
    return 0
}
logging_services() {
    need systemctl || return $?
    if [[ ! -d /run/systemd/system ]]; then printf 'No local systemd system manager detected\n' >&2; return 11; fi
    local unit ok=0 bad=0
    for unit in systemd-journald.service auditd.service rsyslog.service syslog-ng.service systemd-journal-upload.service systemd-journal-remote.service azuremonitoragent.service; do
        printf 'Unit: %s\n' "$unit"
        if systemctl --system --no-pager show "$unit" --property=Id,LoadState,ActiveState,SubState,UnitFileState; then ((ok+=1)); else bad=1; fi
    done
    if ((bad)); then if ((ok)); then return 10; else return 1; fi; fi
    return 0
}

ids=(LIN-LOG-001 LIN-LOG-002 LIN-LOG-003 LIN-LOG-005 LIN-LOG-007 LIN-LOG-008 LIN-LOG-011)
declare -A titles functions modes
titles[LIN-LOG-001]='Auditd Configuration & Retention'
functions[LIN-LOG-001]=audit_config
modes[LIN-LOG-001]='Default'
titles[LIN-LOG-002]='Kernel Audit Runtime Status'
functions[LIN-LOG-002]=audit_status
modes[LIN-LOG-002]='Default'
titles[LIN-LOG-003]='Persistent Audit Rule File Metadata'
functions[LIN-LOG-003]=audit_metadata
modes[LIN-LOG-003]='Default'
titles[LIN-LOG-005]='Journald Storage & Retention Configuration'
functions[LIN-LOG-005]=journal_config
modes[LIN-LOG-005]='Default'
titles[LIN-LOG-007]='Logging Service Status'
functions[LIN-LOG-007]=logging_services
modes[LIN-LOG-007]='Default'
titles[LIN-LOG-008]='Syslog Configuration File Metadata'
functions[LIN-LOG-008]=syslog_metadata
modes[LIN-LOG-008]='Opt-in'
titles[LIN-LOG-011]='Audit Plugin Configuration Metadata'
functions[LIN-LOG-011]=plugin_metadata
modes[LIN-LOG-011]='Opt-in'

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
