# Enc0re Cyber Toolkit

**Free, open-source cybersecurity checklists, read-only audit scripts, and CompTIA study labs from Enc0re Digital.**

**100% Disabled Combat Veteran-Owned • Veteran-Made**

This toolkit is built for small businesses, IT generalists, and people studying for CompTIA certifications. Every item is meant to be useful on its own: practical steps, a way to verify each step, and no paid service required. The scripts only read and report. They never change your system or DNS.

> Start here for free:
> - Business owners: [Free Small Business Security Self-Assessment](https://digital.enc0re.org/b/MbSiY)
> - CompTIA learners: [FREE CompTIA Security+ SY0-801 Domain & PBQ Quick Checklist (1-Page Printable)](https://digital.enc0re.org/b/2VOAm)

---

## Table of contents

- [Checklists](#checklists)
- [Hardening scripts](#hardening-scripts)
- [CompTIA study labs](#comptia-study-labs)
- [Free & full-length guides from Enc0re Digital](#free--full-length-guides-from-enc0re-digital)
- [Safety and privacy](#safety-and-privacy)
- [Reporting a security issue](#reporting-a-security-issue)
- [License](#license)
- [Contact](#contact)

## Checklists

| Checklist | What it covers |
|---|---|
| [Small Business Baseline Hardening](checklists/small-business-baseline-hardening.md) | Accounts and MFA, endpoints, network and firewall, backups, patching, logging, and people, with a verification step for each item |
| [Email Authentication: SPF, DKIM, DMARC](checklists/email-auth-spf-dkim-dmarc-checklist.md) | Inventory senders, publish and verify SPF, DKIM, and DMARC, move safely from monitoring to enforcement, and add MTA-STS and CAA |
| [Incident Triage: The First 30 Minutes](checklists/incident-triage-first-30-minutes.md) | A time-boxed response checklist: confirm, contain, preserve evidence, scope, eradicate, recover, and review |

## Hardening scripts

Both scripts are **read-only**. They print a report to your terminal, change nothing, and send no telemetry. See [scripts/README.md](scripts/README.md) for usage.

| Script | What it does |
|---|---|
| [`check-email-auth.sh`](scripts/check-email-auth.sh) | Looks up public SPF, DMARC, MX, CAA, and optional DKIM records for a domain you supply, using `dig` |
| [`linux-baseline-audit.sh`](scripts/linux-baseline-audit.sh) | Reports SSH settings, firewall status, automatic updates, listening ports, and world-writable files on a Linux host |

## CompTIA study labs

Hands-on practice labs with scenario data, questions, and answer keys. All log data is synthetic and uses documentation-only IP ranges. See [comptia-labs/README.md](comptia-labs/README.md).

| Lab | Exam |
|---|---|
| [Security+ Log Triage Lab](comptia-labs/sy0-801-log-triage-lab.md) | CompTIA Security+ SY0-801 |
| [A+ Troubleshooting Lab](comptia-labs/aplus-220-1201-1202-troubleshooting-lab.md) | CompTIA A+ V15 Core 1 (220-1201) and Core 2 (220-1202) |

*Not affiliated with CompTIA. CompTIA and Security+ are trademarks of CompTIA, Inc. Exam codes are referenced only to describe the subject matter.*

## Free & full-length guides from Enc0re Digital

All guides are on the Enc0re Digital store: **https://digital.enc0re.org**

### Free

| Guide | Link |
|---|---|
| FREE CompTIA Security+ SY0-801 Domain & PBQ Quick Checklist (1-Page Printable) | https://digital.enc0re.org/b/2VOAm |
| Free Monthly Patch Day Checklist | https://digital.enc0re.org/b/ZNgu8 |
| Free "Top 10 Settings to Change Today" Checklist | https://digital.enc0re.org/b/U5xKu |
| Free Small Business Security Self-Assessment | https://digital.enc0re.org/b/MbSiY |
| Free MCP & AI Tool Permissions Safety Card | https://digital.enc0re.org/b/N2d8W |

### Full-length guides

| Guide | Link |
|---|---|
| CompTIA Security+ SY0-801 Study Guide | https://digital.enc0re.org/b/VWs7T |
| CompTIA Security+ (SY0-801) Practice Exam Pack | https://digital.enc0re.org/b/YNvmc |
| CompTIA A+ V15 (220-1201 & 220-1202) Complete Core 1 & Core 2 Study Pack | https://digital.enc0re.org/b/ymE21 |
| Small Business Network, Firewall & Endpoint Hardening Guide | https://digital.enc0re.org/b/V0qJE |
| Business: MCP, Tool-Use & Autonomous AI Agent Guardrails Kit (Team License) | https://digital.enc0re.org/b/4UmfX |
| Business: ISO 27001:2022 ISMS Starter Kit & Statement of Applicability Template | https://digital.enc0re.org/b/ho4rS |

## Safety and privacy

- Scripts are read-only and make no system or DNS changes. Read any script before you run it.
- Never commit `.env` files, private keys, or credentials. The included `.gitignore` blocks the common ones.
- Lab IP addresses come from the documentation ranges in RFC 5737 (`192.0.2.0/24`, `198.51.100.0/24`, `203.0.113.0/24`) and lab domains use `example.com`.

## Reporting a security issue

Please report suspected vulnerabilities privately to **support@enc0re.org**. See [SECURITY.md](SECURITY.md).

## License

MIT License. See [LICENSE](LICENSE).

## Contact

- Support: **support@enc0re.org**
- X: **@Enc0reDigitalHQ**
- Store: **https://digital.enc0re.org**

---

*Not affiliated with CompTIA.*

Enc0re Digital • 100% Disabled Combat Veteran-Owned • Veteran-Made • https://digital.enc0re.org • X: @Enc0reDigitalHQ • support@enc0re.org
