# Small Business Baseline Hardening Checklist

A practical starting point for a small business with no dedicated security team. Work top to bottom. Each item has a **verify** step so you can confirm it is actually done, not just planned.

Tick the box when the verify step passes. Record the date and who checked it.

---

## 1. Accounts and identity

- [ ] **Turn on multi-factor authentication (MFA) for every email, admin, banking, and cloud account.** Prefer an authenticator app or security key over SMS where the service allows it.
  - Verify: In each service's admin or security page, confirm MFA is *enforced*, not just available. Sign in once and confirm a second factor is requested.
- [ ] **Give every person their own account.** No shared logins.
  - Verify: List all accounts. Each active account maps to one named person. Disable accounts for people who have left.
- [ ] **Separate admin accounts from daily-use accounts.** Admins should not browse the web or read email from an admin account.
  - Verify: Count admin or global administrator accounts. Aim for two (one primary, one break-glass backup) and confirm neither is used for daily work.
- [ ] **Use a password manager** and unique passwords for every service.
  - Verify: Spot-check that no password is reused across business services. Check whether the password manager flags reused or weak passwords.
- [ ] **Remove unused accounts, apps, and third-party integrations** that can read email, files, or calendars.
  - Verify: Review the connected-apps or OAuth permissions list in your email and cloud admin console. Remove anything you do not recognize or no longer use.

## 2. Endpoints (laptops, desktops, phones)

- [ ] **Turn on automatic updates** for the operating system, browsers, and business applications.
  - Verify: Check update settings on a sample of devices. Confirm the last successful update date is recent.
- [ ] **Turn on full-disk encryption** (BitLocker on Windows, FileVault on macOS, LUKS on Linux) and device encryption on phones.
  - Verify: Check the encryption status in system settings on each device. Store recovery keys somewhere safe and separate from the device.
- [ ] **Turn on the built-in firewall and endpoint protection** (for example Microsoft Defender or the platform equivalent).
  - Verify: Confirm the firewall is on for all network profiles and real-time protection is enabled.
- [ ] **Require a screen lock** after a short idle time, and a PIN, password, or biometric to unlock.
  - Verify: Leave a device idle and confirm it locks.
- [ ] **Remove local administrator rights** from daily-use accounts where practical.
  - Verify: Try installing software as a standard user. It should prompt for admin credentials.

## 3. Network and firewall

- [ ] **Change default passwords** on routers, firewalls, Wi-Fi access points, printers, and cameras.
  - Verify: Try the vendor default credentials on each device. They should fail.
- [ ] **Update router and firewall firmware**, and turn on automatic updates if supported.
  - Verify: Compare the installed firmware version with the vendor's latest release.
- [ ] **Use WPA2-AES or WPA3 for Wi-Fi**, and put guest or IoT devices on a separate network.
  - Verify: Check the wireless security mode in the router settings. From the guest network, confirm you cannot reach business computers or printers.
- [ ] **Turn off remote administration** of the router or firewall from the internet unless it is required and protected.
  - Verify: From outside your network, confirm the admin page is not reachable. Review port-forwarding rules and remove any that are not needed.
- [ ] **Use a VPN or zero-trust access** for remote access to internal systems instead of exposing Remote Desktop (RDP) or similar services directly.
  - Verify: Check that RDP (TCP 3389) and similar management ports are not open to the internet.

## 4. Backups

- [ ] **Follow the 3-2-1 rule:** 3 copies of important data, on 2 different types of storage, with 1 copy offsite or offline.
  - Verify: List where each copy lives.
- [ ] **Keep at least one backup that ransomware cannot encrypt**, such as an offline, immutable, or versioned copy.
  - Verify: Confirm the backup account or storage cannot be deleted or overwritten with normal user credentials.
- [ ] **Test a restore** at least quarterly.
  - Verify: Restore a sample file or system to a separate location and open it. Record the date and result.

## 5. Patching and known exploited vulnerabilities

- [ ] **Patch internet-facing systems quickly**, especially VPNs, firewalls, email gateways, and remote-access tools.
  - Verify: Check the CISA Known Exploited Vulnerabilities (KEV) catalog at https://www.cisa.gov/known-exploited-vulnerabilities-catalog and confirm none of your internet-facing products are listed with an overdue fix.
- [ ] **Keep an inventory** of hardware, software, and cloud services.
  - Verify: The inventory lists product, version, owner, and whether it is internet-facing.
- [ ] **Retire unsupported software and operating systems** or isolate them from the network.
  - Verify: No device in the inventory runs an operating system past its vendor end-of-support date without a documented isolation plan.

## 6. Email and domain

- [ ] **Publish SPF, DKIM, and DMARC** for every domain you send mail from.
  - Verify: Use the [email authentication checklist](email-auth-spf-dkim-dmarc-checklist.md) or run `scripts/check-email-auth.sh yourdomain.example`.
- [ ] **Turn on external-sender warnings** and phishing protection in your email platform if available.
  - Verify: Send a test message from an outside account and confirm the warning appears.

## 7. Logging and monitoring

- [ ] **Turn on audit logging** for email, cloud admin, and identity services, and keep logs long enough to investigate (at least 90 days where the plan allows).
  - Verify: Open the audit log and confirm recent sign-ins and admin changes are recorded.
- [ ] **Turn on alerts** for new admin accounts, MFA changes, mail-forwarding rules, and impossible-travel or unusual sign-ins.
  - Verify: Confirm alert recipients are current and that a test alert is delivered.

## 8. People and process

- [ ] **Train staff to spot phishing** and to report suspicious messages without fear of blame.
  - Verify: Everyone knows how to report a suspicious message and who to contact.
- [ ] **Verify payment or bank-detail change requests** by calling a known phone number, never one from the request itself.
  - Verify: The rule is written down and shared with anyone who handles payments.
- [ ] **Write a one-page incident contact list:** who decides, who to call (IT provider, insurer, bank), and where backups are.
  - Verify: The list is stored somewhere reachable if email is unavailable. See [Incident Triage: The First 30 Minutes](incident-triage-first-30-minutes.md).
- [ ] **Have an offboarding checklist:** disable accounts, revoke sessions and app tokens, collect devices, and change shared secrets the person knew.
  - Verify: Walk through it for the most recent departure and confirm every step was done.

---

## Next steps from Enc0re Digital

- Free: [Free Small Business Security Self-Assessment](https://digital.enc0re.org/b/MbSiY)
- Free: [Free "Top 10 Settings to Change Today" Checklist](https://digital.enc0re.org/b/U5xKu)
- Full guide: [Small Business Network, Firewall & Endpoint Hardening Guide](https://digital.enc0re.org/b/V0qJE)

---

Enc0re Digital • 100% Disabled Combat Veteran-Owned • Veteran-Made • https://digital.enc0re.org • X: @Enc0reDigitalHQ • support@enc0re.org
