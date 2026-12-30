# Security+ SY0-801 Log Triage Lab

**100% Disabled Combat Veteran-Owned / Veteran-Made**
**Not affiliated with CompTIA.**

A hands-on log analysis exercise for people preparing for **CompTIA Security+ SY0-801**. You will review synthetic authentication, web, email, and firewall logs, identify suspicious activity, and recommend defensive responses.

All data in this lab is **synthetic**. IP addresses come from the documentation ranges defined in RFC 5737 (`192.0.2.0/24`, `198.51.100.0/24`, `203.0.113.0/24`), and domains use `example.com`, `example.net`, and `example.org`. Usernames and hosts are fictional.

**Estimated time:** 30–45 minutes
**What you need:** This file and a text editor or notebook. No tools required.

---

## Scenario

You are the security analyst on call for a small business, Northwind Example Co. Overnight, the help desk received two reports:

1. A finance user, `m.chen`, says they received several unexpected MFA push prompts around 02:00.
2. The web team noticed the public website was slow between 03:00 and 03:30.

Review the logs below and answer the questions. All times are UTC.

---

## Log A: VPN / identity provider sign-in log

```text
time      user       source_ip        result   mfa        location_note
01:42:10  j.patel    192.0.2.25       success  approved   office
01:55:03  m.chen     192.0.2.31       success  approved   office
02:01:44  m.chen     203.0.113.77     failed   denied     unusual
02:02:15  m.chen     203.0.113.77     failed   denied     unusual
02:02:51  m.chen     203.0.113.77     failed   denied     unusual
02:03:20  m.chen     203.0.113.77     failed   denied     unusual
02:03:58  m.chen     203.0.113.77     failed   denied     unusual
02:04:30  m.chen     203.0.113.77     success  approved   unusual
02:11:02  m.chen     203.0.113.77     success  n/a        unusual (session token reused)
```

## Log B: Email admin audit log

```text
time      actor    action                 detail
02:09:17  m.chen   LoginSuccess           from 203.0.113.77
02:14:40  m.chen   New-InboxRule          name="." move messages containing "invoice" or "payment" to RSS Feeds, mark as read
02:16:05  m.chen   Set-Mailbox            forwarding to ext-archive@example.net, keep copy
02:20:33  m.chen   Add-MailboxPermission  user "svc-backup-old" granted FullAccess
```

## Log C: Web server access log (public site)

```text
source_ip        time      request                                   status  bytes
198.51.100.10    03:02:11  GET /index.html                           200     5120
198.51.100.44    03:05:48  GET /products?id=12                       200     4310
198.51.100.44    03:05:52  GET /products?id=12'                      500     640
198.51.100.44    03:06:10  GET /products?id=12%20OR%201=1             200     9820
198.51.100.44    03:07:31  GET /products?id=12%20UNION%20SELECT...   200     15330
198.51.100.44    03:12:09  GET /../../../../etc/passwd               404     210
192.0.2.80       03:20:00  GET /about.html                           200     3010
```

## Log D: Firewall log (outbound)

```text
time      src_ip       dst_ip          dst_port  proto  action  bytes_out
02:30:12  192.0.2.31   198.51.100.200  443       tcp    allow   18200
02:45:00  192.0.2.60   203.0.113.150   443       tcp    allow   9400
02:50:00  192.0.2.60   203.0.113.150   443       tcp    allow   9100
02:55:00  192.0.2.60   203.0.113.150   443       tcp    allow   9300
03:00:00  192.0.2.60   203.0.113.150   443       tcp    allow   9250
03:05:00  192.0.2.60   203.0.113.150   443       tcp    allow   9150
03:10:00  192.0.2.60   203.0.113.150   443       tcp    allow   9350
03:31:44  192.0.2.31   198.51.100.210  443       tcp    allow   240000000
```

---

## Questions

1. In Log A, what attack pattern is shown against `m.chen` between 02:01 and 02:04, and what is the common name for repeatedly approving or flooding a user with MFA prompts until they accept?
2. Which source IP address is associated with the suspicious sign-ins to `m.chen`'s account?
3. In Log B, what is the purpose of the inbox rule and the forwarding setting created at 02:14 and 02:16?
4. In Log B, why is granting `FullAccess` to `svc-backup-old` a concern, and what persistence technique does it represent?
5. In Log C, which vulnerability class is indicated by the requests from `198.51.100.44` containing quotes, `OR 1=1`, and `UNION SELECT`? What does the request for `/../../../../etc/passwd` attempt?
6. In Log D, the connections from `192.0.2.60` to `203.0.113.150` occur every five minutes with similar sizes. What does this regular pattern suggest, and what is the term for traffic an implant uses to contact its controller?
7. In Log D, what does the 240,000,000-byte outbound transfer from `192.0.2.31` at 03:31 suggest, and what should you check next?
8. List the **first three containment actions** you would take for the compromised `m.chen` account.
9. Which control would most reduce the chance that repeated MFA prompts succeed, for example replacing simple push approval with a phishing-resistant method?
10. After containment, which log sources would you preserve to support the investigation?

---

## Answer key

1. **Password guessing or credential stuffing followed by MFA fatigue (push bombing).** The attacker tried the password or MFA several times, and the user eventually approved a prompt they did not initiate. The repeated prompts are the MFA fatigue pattern.
2. **`203.0.113.77`.** It is marked "unusual," appears only on the failed attempts and the later suspicious successes, and differs from `m.chen`'s normal office address `192.0.2.31`.
3. **Hiding and stealing mail.** The inbox rule moves invoice and payment messages to a folder and marks them read so the user does not notice, which is common in business email compromise and payment fraud. Forwarding to `ext-archive@example.net` sends copies of mail to an external address controlled by the attacker.
4. It gives another account ongoing access to the mailbox. If `svc-backup-old` is unused or attacker-controlled, it is a **persistence** mechanism that survives a password reset on `m.chen`. Check who owns that account and when it was created.
5. **SQL injection** (the quote causes a server error, and `OR 1=1` and `UNION SELECT` try to alter the query and extract data). The `../../../../etc/passwd` request is a **directory (path) traversal** attempt to read files outside the web root.
6. The regular interval suggests an automated process, possibly **beaconing** by malware. Traffic used by an implant to contact its controller is **command-and-control (C2)** traffic. Investigate host `192.0.2.60`.
7. It suggests possible **data exfiltration**: a very large outbound transfer from a finance user's workstation. Check what was transferred, to which service `198.51.100.210` belongs, whether it matches the suspicious session, and endpoint logs on `192.0.2.31`.
8. Any three of:
   - Disable or lock the `m.chen` account and **revoke active sessions and tokens**.
   - Reset the password from a known-clean device and reset MFA methods, removing any the attacker added.
   - Remove the malicious inbox rule and external forwarding, and remove the `FullAccess` permission for `svc-backup-old`.
   - Block `203.0.113.77` where appropriate and preserve the logs.
   - Notify the user and finance team to watch for payment fraud.
9. **Phishing-resistant MFA**, such as FIDO2/passkeys or security keys. Number matching and limiting push prompts also reduce MFA fatigue, but phishing-resistant methods provide the strongest protection.
10. Identity provider and VPN sign-in logs, email admin audit logs, mailbox rule and permission history, web server access logs, firewall and proxy logs, endpoint detection logs, and DNS logs. Preserve them before retention periods expire.

---

## Review checklist

- [ ] I can explain the difference between credential stuffing, password spraying, and brute force.
- [ ] I can describe MFA fatigue and name a phishing-resistant alternative.
- [ ] I can identify indicators of business email compromise in mailbox audit logs.
- [ ] I can recognize SQL injection and directory traversal attempts in web logs.
- [ ] I can explain beaconing and data exfiltration indicators in firewall logs.
- [ ] I can list containment steps for a compromised account.

---

## Next steps from Enc0re Digital

- Free: [FREE CompTIA Security+ SY0-801 Domain & PBQ Quick Checklist (1-Page Printable)](https://digital.enc0re.org/b/2VOAm)
- Full guide: [CompTIA Security+ SY0-801 Study Guide](https://digital.enc0re.org/b/VWs7T)
- Practice: [CompTIA Security+ (SY0-801) Practice Exam Pack](https://digital.enc0re.org/b/YNvmc)

---

*Not affiliated with CompTIA. CompTIA and Security+ are trademarks of CompTIA, Inc.*

Enc0re Digital • 100% Disabled Combat Veteran-Owned • Veteran-Made • https://digital.enc0re.org • X: @Enc0reDigitalHQ • support@enc0re.org
