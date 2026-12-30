# Email Authentication Checklist: SPF, DKIM, and DMARC

Email authentication helps receiving servers tell whether mail claiming to come from your domain is legitimate. It reduces spoofing and improves deliverability. This checklist walks through setup in a safe order: inventory first, then authenticate, then monitor, then enforce.

Only change DNS for domains you own or administer. Record every existing value before you change it so you can roll back.

---

## Quick reference

| Record | Where it lives | What it does |
|---|---|---|
| **SPF** | TXT record on the domain, for example `example.com` | Lists the servers and services allowed to send mail for the domain |
| **DKIM** | TXT record at `<selector>._domainkey.example.com` | Publishes a public key so receivers can verify a cryptographic signature added by the sending service |
| **DMARC** | TXT record at `_dmarc.example.com` | Tells receivers what to do when SPF and DKIM fail *alignment* with the visible From domain, and where to send reports |
| **MX** | MX records on the domain | Lists the servers that receive mail for the domain |
| **CAA** | CAA records on the domain | Lists which certificate authorities may issue TLS certificates for the domain |

**Alignment** means the domain that passed SPF or DKIM matches the domain in the visible From address. DMARC passes if at least one of SPF or DKIM passes *and* is aligned.

---

## 1. Inventory

- [ ] **List every service that sends mail as your domain:** your email provider, website forms, invoicing or store platforms, newsletters, CRM, help desk, payroll, and monitoring tools.
  - Verify: Ask each team which tools send email. Check DMARC aggregate reports later to find senders you missed.
- [ ] **List every domain and subdomain you own**, including domains that should never send mail.
  - Verify: Export the domain list from your registrar.
- [ ] **Record current DNS values** for SPF, DKIM, DMARC, MX, and CAA.
  - Verify: Run `scripts/check-email-auth.sh example.com` (replace with your domain) and save the output.

## 2. SPF

- [ ] **Publish exactly one SPF record** per domain. Multiple SPF records cause a permanent error (`permerror`).
  - Verify: `dig +short TXT example.com` shows only one record starting with `v=spf1`.
- [ ] **Include every legitimate sender** using the `include:` mechanisms your providers document.
  - Verify: Each service in your inventory appears in the SPF record or sends with aligned DKIM.
- [ ] **Stay within the 10 DNS lookup limit.** Each `include`, `a`, `mx`, `ptr`, `exists`, and `redirect` counts toward it.
  - Verify: Count lookups, including nested includes. Remove unused senders rather than adding more.
- [ ] **End with `-all` (fail) or `~all` (softfail).** Avoid `+all`, which allows anyone to send.
  - Verify: The record ends in `-all` or `~all`. Many organizations use `~all` while DMARC is in monitoring and rely on DMARC policy for enforcement.
- [ ] **Do not use `ptr`.** It is slow and unreliable, and RFC 7208 advises against it.
  - Verify: The record does not contain `ptr`.

Example SPF record (illustrative only):

```text
example.com.  IN TXT  "v=spf1 include:_spf.example.net -all"
```

## 3. DKIM

- [ ] **Enable DKIM signing** in every service that sends mail as your domain.
  - Verify: The service shows DKIM as active or verified.
- [ ] **Publish the DKIM public key** at `<selector>._domainkey.example.com` as provided by each service. Some providers use CNAME records instead of TXT.
  - Verify: `dig +short TXT selector1._domainkey.example.com` returns a record containing `v=DKIM1` and a public key (`p=`).
- [ ] **Use a key of at least 2048 bits** where the provider supports it.
  - Verify: Check the key size in the provider's DKIM settings.
- [ ] **Plan key rotation**, for example yearly or when a provider or staff change warrants it.
  - Verify: Record the rotation date and the selectors in use.

## 4. DMARC

- [ ] **Publish a DMARC record starting at `p=none`** (monitoring) with an aggregate report address (`rua`).
  - Verify: `dig +short TXT _dmarc.example.com` returns one record starting with `v=DMARC1`.
- [ ] **Review aggregate reports** for several weeks. Identify legitimate senders that fail alignment and fix SPF or DKIM for them.
  - Verify: Every legitimate sender in your inventory passes DMARC through aligned SPF or aligned DKIM.
- [ ] **Move to `p=quarantine`**, optionally with `pct=` to apply it to a percentage of mail at first.
  - Verify: Reports show legitimate mail still passing after the change, and spoofed mail is being quarantined.
- [ ] **Move to `p=reject`** once reports are clean.
  - Verify: Reports show no legitimate source failing DMARC.
- [ ] **Protect domains that never send mail** with `v=spf1 -all`, no MX or a null MX (`0 .`), and DMARC `p=reject`.
  - Verify: Check each non-sending domain with the script.

Example DMARC records (illustrative only):

```text
_dmarc.example.com.  IN TXT  "v=DMARC1; p=none; rua=mailto:dmarc-reports@example.com"
_dmarc.example.com.  IN TXT  "v=DMARC1; p=quarantine; pct=25; rua=mailto:dmarc-reports@example.com"
_dmarc.example.com.  IN TXT  "v=DMARC1; p=reject; rua=mailto:dmarc-reports@example.com"
```

If the report address is on a different domain, that domain must publish an authorization record such as `example.com._report._dmarc.otherdomain.example`.

## 5. Supporting records

- [ ] **MX records** point only to your current mail provider.
  - Verify: `dig +short MX example.com` lists only expected hosts.
- [ ] **CAA records** restrict which certificate authorities can issue certificates for your domain.
  - Verify: `dig +short CAA example.com` lists only the certificate authorities you use.
- [ ] **MTA-STS and TLS reporting** (optional) help protect inbound mail transport.
  - Verify: `dig +short TXT _mta-sts.example.com` and `dig +short TXT _smtp._tls.example.com` return the records you published.
- [ ] **Turn on DNSSEC** at your registrar or DNS host if supported.
  - Verify: Your DNS provider shows DNSSEC as active.

## 6. Verify end to end

- [ ] Send a message from each legitimate sending service to an outside mailbox and open the message headers.
  - Verify: The headers show `spf=pass`, `dkim=pass`, and `dmarc=pass`.
- [ ] Re-run `scripts/check-email-auth.sh example.com selector1` after DNS changes have propagated (allow for the record TTL).
  - Verify: The script reports the expected SPF, DMARC, MX, CAA, and DKIM values with no warnings.

## Common mistakes

- Two SPF records on the same domain.
- SPF `include` chains that exceed 10 DNS lookups.
- Enabling DMARC `p=reject` before checking reports, which can block legitimate mail from services you forgot.
- DKIM enabled in the provider but the DNS record never published, or published under the wrong selector.
- Forgetting third-party senders such as invoicing, forms, or marketing tools.
- Leaving parked or unused domains without SPF and DMARC, which makes them easy to spoof.

---

## Next steps from Enc0re Digital

- Free: [Free Small Business Security Self-Assessment](https://digital.enc0re.org/b/MbSiY)
- Full guide: [Business: ISO 27001:2022 ISMS Starter Kit & Statement of Applicability Template](https://digital.enc0re.org/b/ho4rS)

---

Enc0re Digital • 100% Disabled Combat Veteran-Owned • Veteran-Made • https://digital.enc0re.org • X: @Enc0reDigitalHQ • support@enc0re.org
