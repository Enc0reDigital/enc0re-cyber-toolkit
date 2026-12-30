# A+ Troubleshooting Lab: Core 1 (220-1201) and Core 2 (220-1202)

**100% Disabled Combat Veteran-Owned / Veteran-Made**
**Not affiliated with CompTIA.**

A practical troubleshooting lab for people preparing for **CompTIA A+ V15**, covering **Core 1 (220-1201)** hardware, networking, and mobile devices, and **Core 2 (220-1202)** operating systems, security, and operational procedures.

All data is **synthetic**. IP addresses use the RFC 5737 documentation ranges, and domains use `example.com`.

**Estimated time:** 45–60 minutes
**Method:** For each ticket, write down (1) the most likely cause, (2) the next troubleshooting step, and (3) the fix or prevention. Then compare with the answer key.

This lab follows the general troubleshooting approach: identify the problem, establish a theory of probable cause, test the theory, establish a plan of action and implement it, verify full functionality and apply preventive measures, and document findings.

---

## Part 1: Core 1 (220-1201) — Hardware, networking, and mobile devices

### Ticket 1: Desktop will not power on

A user reports that their desktop shows no lights, no fans, and no beep codes after a thunderstorm last night. The monitor is also dark.

- What should you check first?
- What likely caused the failure, and what preventive device should the user have?

### Ticket 2: Laptop battery and charging

A laptop runs for only 40 minutes on battery, down from 5 hours a year ago. It charges to 100% but the battery health report shows the full charge capacity is 45% of the design capacity.

- What is the most likely cause?
- What is the recommended fix?

### Ticket 3: No network, APIPA address

A workstation cannot reach the internet or internal servers. `ipconfig` shows:

```text
IPv4 Address. . . . . . . . . . . : 169.254.23.17
Subnet Mask . . . . . . . . . . . : 255.255.0.0
Default Gateway . . . . . . . . . :
```

Other workstations on the same switch work normally.

- What does the `169.254.x.x` address indicate?
- What are the most likely causes, and what should you check?

### Ticket 4: Wi-Fi works but names do not resolve

A laptop connects to Wi-Fi and can ping `192.0.2.1` (the default gateway) and `198.51.100.20` by IP address, but cannot open `www.example.com` by name.

- Which service is most likely failing?
- Which command can you use to test name resolution?

### Ticket 5: Printer prints garbled text

A shared laser printer suddenly prints pages of random symbols and partial characters after a driver update on the print server.

- What is the most likely cause?
- What should you do?

### Ticket 6: Phone overheats and swells

A user's smartphone becomes hot while charging, and the back cover is lifting away from the frame.

- What is the likely problem?
- What is the safe response?

---

## Part 2: Core 2 (220-1202) — Operating systems, security, and procedures

### Ticket 7: Slow computer and browser pop-ups

A Windows PC has become slow. The browser home page changed, and pop-up ads appear even when the browser is closed. Task Manager shows high CPU usage.

- What is the most likely cause?
- Outline the malware removal steps in order.

### Ticket 8: Ransomware note

A user opens an email attachment and then sees a message saying their files are encrypted and demanding payment. Files now have an unfamiliar extension.

- What are the first actions?
- What preparation would have limited the damage?

### Ticket 9: Boot failure after update

After an update, a Windows PC restarts repeatedly and shows a recovery screen. Safe Mode works.

- What is the likely cause?
- What recovery options should you try, in a sensible order?

### Ticket 10: Account lockouts

A user's domain account locks every morning shortly after they arrive. The user insists they type the correct password.

- What are common causes of repeated lockouts?
- How would you investigate?

### Ticket 11: Social engineering call

An employee receives a call from someone claiming to be from IT, asking them to read out the one-time code they just received by text "to verify their identity."

- What type of attack is this?
- What should the employee do?

### Ticket 12: Customer data on a decommissioned drive

A business is retiring old laptops that stored customer records. Staff plan to delete the files and donate the laptops.

- Why is deleting files not enough?
- What should be done before disposal or donation?

---

## Answer key

### Part 1

**Ticket 1:** Check the basics first: confirm the power cable is seated, the power supply switch is on, the wall outlet or surge protector works, and test with a known-good outlet or cable. No lights or fans suggests no power reaching the system, often a failed power supply. A thunderstorm suggests a **power surge**. Prevention: a **surge protector** or **UPS** (uninterruptible power supply).

**Ticket 2:** The battery is **worn out (degraded)**. A full charge capacity far below design capacity indicates battery aging. Fix: replace the battery with a compatible part, following the manufacturer's procedure and safety guidance for lithium-ion batteries.

**Ticket 3:** `169.254.x.x` is an **APIPA** (Automatic Private IP Addressing) address, assigned when a client cannot reach a DHCP server. Likely causes for one workstation while others work: a bad or unplugged network cable, a faulty NIC, a disabled or wrong switch port, or a VLAN/port configuration issue. Check link lights, reseat or replace the cable, try another port, and confirm the NIC is enabled. Then run `ipconfig /release` and `ipconfig /renew`.

**Ticket 4:** **DNS** name resolution is most likely failing, since connectivity by IP works. Test with `nslookup www.example.com` (or `Resolve-DnsName` in PowerShell; `dig` on Linux/macOS). Check the DNS server settings with `ipconfig /all`, and consider flushing the DNS cache with `ipconfig /flushdns`.

**Ticket 5:** Most likely an incorrect or corrupted **printer driver**, or the wrong printer language/driver type after the update. Roll back or reinstall the correct driver, clear the print queue, and print a test page.

**Ticket 6:** A **swollen lithium-ion battery**. Stop using and charging the device. Do not puncture or press the battery. Power it off if safe, keep it away from heat and flammable material, and follow proper battery handling and disposal procedures or have it serviced by a qualified technician.

### Part 2

**Ticket 7:** Likely **malware**, such as adware, a browser hijacker, or a potentially unwanted program. Malware removal best practices, in order:
1. Investigate and verify malware symptoms.
2. Quarantine the infected system.
3. Disable System Restore in Windows (Home).
4. Remediate the infected systems: update anti-malware software, scan and removal techniques (for example Safe Mode or a pre-installation environment).
5. Schedule scans and run updates.
6. Enable System Restore and create a restore point in Windows (Home).
7. Educate the end user.

**Ticket 8:** First actions: **disconnect the PC from the network** (unplug the cable or turn off Wi-Fi) to limit spread, report it to IT or security, and do not pay without organizational and legal guidance. Preserve information about the message and attachment. Recovery typically involves removing the malware and restoring files from known-good backups. Preparation: tested **offline or immutable backups**, email filtering, patching, least privilege, and user awareness training.

**Ticket 9:** Likely a bad update, driver, or corrupted system files. Sensible order: boot into **Safe Mode** (already works), uninstall the recent update or roll back the driver, use **Startup Repair**, use **System Restore** to a restore point before the update, run system file checks such as `sfc /scannow`, and as a later option reset or reinstall Windows after backing up data.

**Ticket 10:** Common causes: a **saved or cached old password** on a phone, mapped drive, scheduled task, service, or another device still using old credentials; a stuck key such as Caps Lock; or a mistyped password. Investigate by checking account lockout events in the security log or domain controller logs to find the source device, then update or remove saved credentials on that device.

**Ticket 11:** **Social engineering**, specifically **vishing** (voice phishing) combined with an attempt to steal an MFA code. The employee should not share the code, end the call, and report it to IT or security. Legitimate IT staff should not need a user's one-time code.

**Ticket 12:** Deleting files or formatting usually leaves recoverable data. Before disposal or donation, **sanitize** the drives using a suitable method (secure wipe, cryptographic erase on self-encrypting drives, or physical destruction for highly sensitive data), remove or sign out of accounts, and document the disposal. Follow company policy and any regulatory requirements.

---

## Review checklist

- [ ] I can apply the troubleshooting methodology in order.
- [ ] I can explain APIPA and diagnose DHCP problems.
- [ ] I can distinguish DNS problems from general connectivity problems.
- [ ] I can describe safe handling of swollen lithium-ion batteries.
- [ ] I can list the malware removal steps in order.
- [ ] I can explain drive sanitization before disposal.
- [ ] I can recognize social engineering attempts such as vishing.

---

## Next steps from Enc0re Digital

- Free: [Free "Top 10 Settings to Change Today" Checklist](https://digital.enc0re.org/b/U5xKu)
- Full guide: [CompTIA A+ V15 (220-1201 & 220-1202) Complete Core 1 & Core 2 Study Pack](https://digital.enc0re.org/b/ymE21)

---

*Not affiliated with CompTIA. CompTIA and A+ are trademarks of CompTIA, Inc.*

Enc0re Digital • 100% Disabled Combat Veteran-Owned • Veteran-Made • https://digital.enc0re.org • X: @Enc0reDigitalHQ • support@enc0re.org
