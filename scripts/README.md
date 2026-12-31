# Scripts

Three **read-only** diagnostic scripts. They print a report to your terminal, make no changes to your system or DNS, require no paid service, and send no telemetry. Read any script before you run it.

| Script | Purpose | Requires |
|---|---|---|
| [`check-email-auth.sh`](check-email-auth.sh) | Checks public SPF, DMARC, MX, and CAA records for a domain, plus DKIM if you supply a selector | `bash`, `dig` |
| [`linux-baseline-audit.sh`](linux-baseline-audit.sh) | Audits SSH settings, firewall status, automatic updates, listening ports, and world-writable files on a Linux host | `bash`; optional `ss`, `ufw`, `firewall-cmd`, `nft`, `systemctl` |
| [`pqc-check.sh`](pqc-check.sh) ([guide](pqc-check.md)) | Checks whether HTTPS hosts negotiate hybrid post-quantum key exchange (X25519MLKEM768) over TLS 1.3 | `bash`, OpenSSL 3.5+, `timeout` |

## Setup

```bash
chmod +x check-email-auth.sh linux-baseline-audit.sh pqc-check.sh
```

Install `dig` if needed:

- Debian/Ubuntu: `sudo apt install dnsutils`
- Fedora/RHEL: `sudo dnf install bind-utils`

## check-email-auth.sh

```bash
./check-email-auth.sh example.com
./check-email-auth.sh example.com selector1 selector2
```

What it reports:

- **MX:** the mail servers for the domain, or a null MX if the domain accepts no mail.
- **SPF:** whether exactly one SPF record exists, how it ends (`-all`, `~all`, `?all`, or `+all`), whether it uses `ptr`, and how many top-level DNS-lookup mechanisms it has (the limit is 10; nested includes are not expanded).
- **DMARC:** whether a record exists at `_dmarc.<domain>`, the policy (`p=none`, `quarantine`, or `reject`), any subdomain policy or `pct`, and whether aggregate reporting (`rua`) is set.
- **CAA:** which certificate authorities are allowed to issue certificates.
- **DKIM:** for each selector you pass, whether a TXT or CNAME record exists at `<selector>._domainkey.<domain>`, and whether the key is revoked.

Options: `--help`, `--version`.

Exit codes: `0` completed, `2` bad usage or invalid domain, `3` `dig` not installed.

Only check domains you own or are authorized to check. DNS lookups are normal, public queries, but results reflect public DNS only and are not a full email security assessment.

## linux-baseline-audit.sh

```bash
./linux-baseline-audit.sh
./linux-baseline-audit.sh --quick      # skip the world-writable scan
sudo ./linux-baseline-audit.sh         # optional: more detail on firewall rules and socket owners
```

What it reports:

- **SSH:** `PermitRootLogin`, `PasswordAuthentication`, keyboard-interactive authentication, `PermitEmptyPasswords`, `PubkeyAuthentication`, `X11Forwarding`, `MaxAuthTries`, and the SSH port. It uses `sshd -T` (which prints the effective configuration without starting the server) when permitted, otherwise it reads `/etc/ssh/sshd_config` and `/etc/ssh/sshd_config.d/*.conf`.
- **Firewall:** `ufw`, `firewalld`, `nftables`, and related services.
- **Automatic updates:** `unattended-upgrades` on Debian/Ubuntu and `dnf-automatic` on Fedora/RHEL, plus a pending reboot notice.
- **Listening ports:** TCP/UDP listeners, highlighting sockets bound to all interfaces.
- **World-writable files:** files and directories under common system paths that any user can write, excluding sticky directories such as `/tmp`.

The script never calls `sudo`, never writes files, and never starts, stops, or reconfigures services. Output can include local paths and listening services, so review it before sharing.

Options: `--quick`, `--help`, `--version`.

## Verify the scripts

```bash
bash -n check-email-auth.sh
bash -n linux-baseline-audit.sh
```

---

## Next steps from Enc0re Digital

- Free: [Free "Top 10 Settings to Change Today" Checklist](https://digital.enc0re.org/b/U5xKu)
- Free: [Free Small Business Security Self-Assessment](https://digital.enc0re.org/b/MbSiY)
- Full guide: [Small Business Network, Firewall & Endpoint Hardening Guide](https://digital.enc0re.org/b/V0qJE)

---

Enc0re Digital • 100% Disabled Combat Veteran-Owned • Veteran-Made • https://digital.enc0re.org • X: @Enc0reDigitalHQ • support@enc0re.org
