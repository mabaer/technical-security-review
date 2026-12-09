# Network Security

Draft. Target: common Linux distributions; Bash 4+ for optional collection. Automated commands are local and numeric, scoped to the current network namespace. No active probes, DNS lookups, firewall changes or automatic elevation. A socket or route does not establish reachability; treat network metadata as sensitive. Run script invocations from the repository root.

## LIN-NET-001 — Network Interface Inventory

Retrieve interface names, link state and link-layer metadata.

```bash
ip -o link show
```

**Notes:** Requires iproute2. Current network namespace only; link addresses may be sensitive.

**References:** [Documentation](https://man7.org/linux/man-pages/man8/ip-link.8.html)

## LIN-NET-002 — Local IP Address Configuration

Retrieve configured IPv4 and IPv6 addresses.

```bash
ip -o address show
```

**Notes:** Current network namespace only. Treat addresses as internal infrastructure data.

**References:** [Documentation](https://man7.org/linux/man-pages/man8/ip-address.8.html)

## LIN-NET-003 — Routing Table Inventory

Retrieve IPv4 and IPv6 routes across visible routing tables.

```bash
ip -4 route show table all
ip -6 route show table all
```

**Notes:** Opt-in. Reveals topology; does not perform route probes or resolve names. Review policy rules separately.

**References:** [Documentation](https://man7.org/linux/man-pages/man8/ip-route.8.html)

## LIN-NET-004 — TCP Listening Sockets

Retrieve local listening TCP sockets without name resolution.

```bash
ss -lnt
```

**Notes:** Current network namespace; no process arguments or process ownership collected. Listening does not imply external reachability.

**References:** [Documentation](https://man7.org/linux/man-pages/man8/ss.8.html)

## LIN-NET-005 — UDP Listening/Unconnected Sockets

Retrieve visible unconnected UDP sockets.

```bash
ss -lnu
```

**Notes:** Current network namespace; connected UDP sockets are excluded. No DNS or service-name resolution. Bound sockets are not proof of reachability.

**References:** [Documentation](https://man7.org/linux/man-pages/man8/ss.8.html)

## LIN-NET-006 — Established TCP Connections

Retrieve a snapshot of established TCP connections.

```bash
ss -nt state established
```

**Notes:** Opt-in. Peer addresses and ports are sensitive. Does not open connections or retrieve payloads.

**References:** [Documentation](https://man7.org/linux/man-pages/man8/ss.8.html)

## LIN-NET-007 — Network Kernel Security Settings

Retrieve selected live network kernel settings.

```bash
bash Linux/scripts/network-security.sh --check-id LIN-NET-007
```

**Notes:** Reads a fixed list of /proc/sys/net paths. Missing settings are reported explicitly. all/default settings do not necessarily represent each interface; IPv6 or optional features may be unavailable. Review persistent sysctl configuration separately.

**References:** [Documentation](https://docs.kernel.org/networking/ip-sysctl.html)

## LIN-NET-008 — nftables Runtime Ruleset

Inspect the active nftables ruleset, including chains, policies, sets and hooks.

```bash
nft -nn list ruleset
```

**Notes:** Manual only. Requires nftables and appropriate privileges; potentially large and sensitive output. Review only the authorized namespace. No rule changes.

**References:** [Documentation](https://www.netfilter.org/projects/nftables/manpage.html)

## LIN-NET-009 — iptables Runtime Rules

Review existing IPv4 and IPv6 iptables rules using the installed backend.

```bash
iptables-save
ip6tables-save
```

**Notes:** Manual only. Requires appropriate privileges. Confirm the legacy or nft backend and whether module initialization is acceptable before execution; do not load modules solely for assessment. No restore or rule changes.

**References:** [Documentation](https://man7.org/linux/man-pages/man8/iptables-save.8.html)

## LIN-NET-010 — Firewalld Configuration

Compare active zones and runtime rules with permanent configuration.

```bash
firewall-cmd --state
firewall-cmd --get-active-zones
firewall-cmd --list-all-zones
firewall-cmd --permanent --list-all-zones
```

**Notes:** Manual only. Use only if firewalld is already running. Review policies and direct rules separately where applicable. Do not start or reload the daemon.

**References:** [Documentation](https://firewalld.org/documentation/man-pages/firewall-cmd.html)

## LIN-NET-011 — UFW Status & Rules

Review UFW status and configured rules.

```bash
ufw status verbose
ufw show added
```

**Notes:** Manual only. Requires UFW and appropriate privileges. Status is not a complete view of all netfilter rules. Do not enable, reload or modify UFW.

**References:** [Documentation](https://manpages.ubuntu.com/manpages/noble/man8/ufw.8.html)

## LIN-NET-012 — Policy Routing Rules

Inspect rules that select routing tables for IPv4 and IPv6.

```bash
ip -4 rule show
ip -6 rule show
```

**Notes:** Manual only. Consider rules alongside route tables and namespace boundaries. No traffic is generated.

**References:** [Documentation](https://man7.org/linux/man-pages/man8/ip-rule.8.html)
