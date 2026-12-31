# Enc0re Cyber Toolkit: Free Cybersecurity Checklists, Hardening Scripts & CompTIA Security+ SY0-801 Study Labs

**Free, open-source cybersecurity checklists, read-only audit scripts, and CompTIA study labs from Enc0re Digital.**

**100% Disabled Combat Veteran-Owned • Veteran-Made**

[About Enc0re Digital](https://enc0redigital.github.io/enc0re-cyber-toolkit/)

This toolkit is built for small businesses, IT generalists, SOC analyst beginners, and people studying for CompTIA certifications. Every item is meant to be useful on its own: practical steps, a way to verify each step, and no paid service required. The scripts only read and report. They never change your system or DNS.

## Featured Guides & Study Packs

Start with the free Security+ checklist, then go deeper with the full-length guides.

| Guide | Price | Link |
|---|---|---|
| **FREE** CompTIA Security+ SY0-801 Domain & PBQ Quick Checklist (1-Page Printable) | Free | [Get the free SY0-801 checklist](https://digital.enc0re.org/b/2VOAm?utm_source=github&utm_medium=readme) |
| CompTIA Security+ SY0-801 Study Guide (all five exam domains, 6-week study schedule) | $14.00 | [View the SY0-801 Study Guide](https://digital.enc0re.org/b/VWs7T?utm_source=github&utm_medium=readme) |
| CompTIA Security+ (SY0-801) Practice Exam Pack (24 original questions + 3 PBQ scenarios) | $12.00 | [View the SY0-801 Practice Exam Pack](https://digital.enc0re.org/b/YNvmc?utm_source=github&utm_medium=readme) |
| ISO 27001:2022 ISMS Starter Kit & Statement of Applicability Template (PDF, Word, Excel) | $49.00 | [View the ISO 27001 Starter Kit](https://digital.enc0re.org/b/ho4rS?utm_source=github&utm_medium=readme) |

*Not affiliated with CompTIA. Practice questions are original study material, not exam dumps.*

Also free for business owners: [Free Small Business Security Self-Assessment](https://digital.enc0re.org/b/MbSiY?utm_source=github&utm_medium=readme)

---

## Table of contents

- [Featured Guides & Study Packs](#featured-guides--study-packs)
- [Checklists](#checklists)
- [Hardening scripts](#hardening-scripts)
- [CompTIA study labs](#comptia-study-labs)
- [Free & full-length guides from Enc0re Digital](#free--full-length-guides-from-enc0re-digital)
- [Go deeper](#go-deeper)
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

All scripts are **read-only**. They print a report to your terminal, change nothing, and send no telemetry. See [scripts/README.md](scripts/README.md) for usage.

| Script | What it does |
|---|---|
| [`check-email-auth.sh`](scripts/check-email-auth.sh) | Looks up public SPF, DMARC, MX, CAA, and optional DKIM records for a domain you supply, using `dig` |
| [`linux-baseline-audit.sh`](scripts/linux-baseline-audit.sh) | Reports SSH settings, firewall status, automatic updates, listening ports, and world-writable files on a Linux host |
| [`pqc-check.sh`](scripts/pqc-check.sh) ([guide](scripts/pqc-check.md)) | Checks whether HTTPS hosts negotiate hybrid post-quantum key exchange (X25519MLKEM768) over TLS 1.3 |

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
| FREE CompTIA Security+ SY0-801 Domain & PBQ Quick Checklist (1-Page Printable) | [digital.enc0re.org/b/2VOAm](https://digital.enc0re.org/b/2VOAm?utm_source=github&utm_medium=readme) |
| Free Monthly Patch Day Checklist | [digital.enc0re.org/b/ZNgu8](https://digital.enc0re.org/b/ZNgu8?utm_source=github&utm_medium=readme) |
| Free "Top 10 Settings to Change Today" Checklist | [digital.enc0re.org/b/U5xKu](https://digital.enc0re.org/b/U5xKu?utm_source=github&utm_medium=readme) |
| Free Small Business Security Self-Assessment | [digital.enc0re.org/b/MbSiY](https://digital.enc0re.org/b/MbSiY?utm_source=github&utm_medium=readme) |
| Free MCP & AI Tool Permissions Safety Card | [digital.enc0re.org/b/N2d8W](https://digital.enc0re.org/b/N2d8W?utm_source=github&utm_medium=readme) |

### Full-length guides

| Guide | Link |
|---|---|
| CompTIA Security+ SY0-801 Study Guide | [digital.enc0re.org/b/VWs7T](https://digital.enc0re.org/b/VWs7T?utm_source=github&utm_medium=readme) |
| CompTIA Security+ (SY0-801) Practice Exam Pack | [digital.enc0re.org/b/YNvmc](https://digital.enc0re.org/b/YNvmc?utm_source=github&utm_medium=readme) |
| CompTIA A+ V15 (220-1201 & 220-1202) Complete Core 1 & Core 2 Study Pack | [digital.enc0re.org/b/ymE21](https://digital.enc0re.org/b/ymE21?utm_source=github&utm_medium=readme) |
| Small Business Network, Firewall & Endpoint Hardening Guide | [digital.enc0re.org/b/V0qJE](https://digital.enc0re.org/b/V0qJE?utm_source=github&utm_medium=readme) |
| Business: MCP, Tool-Use & Autonomous AI Agent Guardrails Kit (Team License) | [digital.enc0re.org/b/4UmfX](https://digital.enc0re.org/b/4UmfX?utm_source=github&utm_medium=readme) |
| Business: ISO 27001:2022 ISMS Starter Kit & Statement of Applicability Template | [digital.enc0re.org/b/ho4rS](https://digital.enc0re.org/b/ho4rS?utm_source=github&utm_medium=readme) |

## Go deeper

These free tools cover the basics. When you want the full walkthrough, these paid guides from Enc0re Digital go further. **100% Disabled Combat Veteran-Owned • Veteran-Made.**

- [CompTIA Security+ SY0-801 Study Guide](https://digital.enc0re.org/b/VWs7T?utm_source=github&utm_medium=readme&utm_campaign=toolkit), $14. All five exam domains with a 6-week study plan. *Not affiliated with CompTIA.*
- [CompTIA Security+ (SY0-801) Practice Exam Pack](https://digital.enc0re.org/b/YNvmc?utm_source=github&utm_medium=readme&utm_campaign=toolkit), $12. 24 original questions plus 3 PBQ scenarios with explanations. *Not affiliated with CompTIA.*
- [ISO 27001:2022 ISMS Starter Kit & Statement of Applicability Template](https://digital.enc0re.org/b/ho4rS?utm_source=github&utm_medium=readme&utm_campaign=toolkit), $49. Plain-English ISMS starter docs in PDF, Word and Excel.
- [Bank & Crypto Security Bundle](https://digital.enc0re.org/b/OHtze?utm_source=github&utm_medium=readme&utm_campaign=toolkit), $45. 12 personal financial security guides for banking, cards, wallets and scams.

FIRST25: 25% off [CompTIA Security+ SY0-801 Study Guide](https://digital.enc0re.org/b/VWs7T?utm_source=github&utm_medium=readme&utm_campaign=first25) and [CompTIA Security+ (SY0-801) Practice Exam Pack](https://digital.enc0re.org/b/YNvmc?utm_source=github&utm_medium=readme&utm_campaign=first25) until Jan 1, 1:30 AM CT

CompTIA and Security+ are trademarks of CompTIA, Inc. Enc0re Digital is not affiliated with or endorsed by CompTIA.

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
