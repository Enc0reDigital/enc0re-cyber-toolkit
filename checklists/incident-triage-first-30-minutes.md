# Incident Triage: The First 30 Minutes

A time-boxed checklist for the first half hour after a suspected security incident, such as a compromised account, ransomware, a suspicious login, or a defaced website. The goal is to **confirm what is happening, stop it spreading, and preserve evidence** without making things worse.

Keep this printed or saved offline. If email is compromised, you may not be able to reach it.

---

## Before an incident (prepare now)

- [ ] Name one incident lead and one backup who can make decisions.
- [ ] Keep an offline contact list: IT provider, cyber insurer, bank fraud line, legal counsel, and key vendors.
- [ ] Know where logs live (email admin audit logs, identity provider, firewall, endpoint protection) and who can access them.
- [ ] Know how to isolate a device from the network and how to disable an account quickly.
- [ ] Know where backups are and who can restore them.

## Minutes 0–5: Record and confirm

- [ ] **Write down the time** you learned about the incident and who reported it. Use one time zone consistently.
- [ ] **Start an incident log.** Record every observation and action with a timestamp.
- [ ] **Confirm it is real.** Check for corroborating signs: alerts from more than one tool, user reports, unexpected MFA prompts, unknown sign-ins, files renamed or encrypted, ransom notes.
- [ ] **Classify severity:**
  - *High:* active data theft, ransomware spreading, compromised admin or email account, business systems down.
  - *Medium:* single compromised user account, contained malware on one device.
  - *Low:* suspicious but unconfirmed activity.
- [ ] **Notify the incident lead.** For high severity, contact your IT provider and insurer early, following your policy's reporting requirements.

## Minutes 5–15: Contain

- [ ] **Isolate affected devices from the network** (disconnect the network cable or disable Wi-Fi). Do not power them off unless the incident lead decides to, because memory may hold evidence.
- [ ] **Disable or lock compromised accounts** and revoke active sessions and tokens.
- [ ] **Reset credentials** for compromised accounts from a known-clean device, and review MFA methods for anything an attacker added.
- [ ] **Check for persistence in email:** new forwarding rules, inbox rules that delete or hide mail, new delegates, and new connected apps.
- [ ] **Block known malicious indicators** (sender addresses, domains, IP addresses) at email, firewall, or DNS filtering if you can do so safely.
- [ ] **Do not tip off an attacker** through a compromised channel, and do not pay or negotiate with extortion demands without leadership, legal, and insurer involvement.

## Minutes 15–25: Preserve evidence

- [ ] **Save logs before they rotate:** email audit logs, sign-in logs, endpoint alerts, firewall logs.
- [ ] **Take screenshots** of ransom notes, suspicious messages, and alerts, including visible timestamps.
- [ ] **Keep suspicious emails** with full headers. Do not forward them in a way that strips headers; save them as files instead.
- [ ] **Record affected systems, accounts, and data** in the incident log.
- [ ] **Limit who handles evidence** and note who accessed what.

## Minutes 25–30: Scope and decide next steps

- [ ] **Determine scope:** Which users, devices, and systems are affected? Is anything internet-facing involved? Is sensitive or regulated data involved?
- [ ] **Decide on communications:** Who inside the business needs to know, and through which channel?
- [ ] **Identify obligations:** Check contractual, insurance, and legal or regulatory notification requirements with the appropriate advisers.
- [ ] **Plan eradication and recovery:** Remove the cause (malware, malicious rules, rogue accounts, unpatched vulnerability), restore from known-good backups, and monitor for recurrence.
- [ ] **Schedule a short review** after recovery to capture lessons learned and update this checklist.

---

## Quick reference by incident type

| Suspected incident | First containment actions |
|---|---|
| **Compromised email account** | Revoke sessions, reset password from a clean device, reset MFA, remove malicious forwarding and inbox rules, review connected apps, warn contacts through a separate channel |
| **Ransomware** | Isolate affected devices from the network, stop backup jobs that could overwrite clean copies, identify the entry point, do not reconnect until eradication is confirmed |
| **Lost or stolen device** | Remotely lock or wipe if managed, revoke the device's sessions and tokens, change passwords used on the device |
| **Suspicious admin activity** | Disable the admin account, review recent admin changes, check for new accounts or privilege changes, rotate secrets the account could access |
| **Website defacement or compromise** | Take the site offline or to a maintenance page if possible, preserve logs and a copy of the altered content, change hosting and admin credentials, check for the underlying vulnerability |

## After the first 30 minutes

- Eradicate the root cause, including patching any exploited vulnerability.
- Recover systems from known-good backups and verify they are clean.
- Monitor closely for signs the attacker returns.
- Hold a lessons-learned review and update controls, contacts, and this checklist.

---

## Next steps from Enc0re Digital

- Free: [Free Monthly Patch Day Checklist](https://digital.enc0re.org/b/ZNgu8)
- Free: [Free Small Business Security Self-Assessment](https://digital.enc0re.org/b/MbSiY)
- Full guide: [Small Business Network, Firewall & Endpoint Hardening Guide](https://digital.enc0re.org/b/V0qJE)

---

Enc0re Digital • 100% Disabled Combat Veteran-Owned • Veteran-Made • https://digital.enc0re.org • X: @Enc0reDigitalHQ • support@enc0re.org
