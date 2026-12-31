# pqc-check.sh: Post-Quantum TLS Readiness Check

`pqc-check.sh` is a **read-only** check that shows whether a website negotiates hybrid post-quantum key exchange (X25519MLKEM768) over TLS 1.3. It prints a report to your terminal, changes nothing on the server or on your computer, never calls `sudo`, writes no files, and sends no telemetry. Read the script before you run it.

Background: on December 30, 2026, ODNI, ONCD, NSA, CISA and NIST released the [USG Follow-Up Joint Statement on Post Quantum Cryptography](https://www.cisa.gov/news-events/news/usg-follow-joint-statement-post-quantum-cryptography), which advises accelerated migration from certain classical public-key algorithms to NIST's post-quantum standards. Hybrid key exchange protects today's TLS traffic against "harvest now, decrypt later" collection. NIST's current algorithm timelines are at [csrc.nist.gov/projects/crypto-transitions](https://csrc.nist.gov/projects/crypto-transitions).

## Requirements

- `bash`
- **OpenSSL 3.5 or newer** (adds ML-KEM support, including X25519MLKEM768). Check with `openssl version`. If yours is older, the script stops with a clear message and exit code 3.
- `timeout` (GNU coreutils; included on most Linux systems)

## Usage

```bash
chmod +x pqc-check.sh
./pqc-check.sh example.com
./pqc-check.sh example.com www.example.com enc0re.org     # several hosts
./pqc-check.sh --timeout 15 --port 443 example.com
./pqc-check.sh --help
```

Give bare hostnames only. URLs (`https://example.com`), paths, ports in the hostname, and special characters are rejected.

Options: `-p, --port N` (default 443), `-t, --timeout N` seconds per connection (default 10), `-h, --help`, `--version`.

Exit codes: `0` every host passed, `1` at least one host failed or could not be checked, `2` bad usage or invalid hostname, `3` missing requirement (OpenSSL missing or older than 3.5, or no `timeout`).

Only check hosts you own or are authorized to check. Each host gets a few ordinary TLS connections on port 443.

## Sample output

Real output from a test run on December 30, 2026 with OpenSSL 3.5.10:

```text
pqc-check.sh 1.0.0 - read-only post-quantum TLS check (OpenSSL 3.5.10 1 Dec 2026 (Library: OpenSSL 3.5.10 1 Dec 2026))
== enc0re.org:443
   TLS 1.3:                 yes
   Hybrid PQC (forced):     yes, X25519MLKEM768 negotiated
   Default group:           X25519MLKEM768 (hybrid post-quantum)
   TLS 1.2 still accepted:  yes
   Leaf certificate key:    ECDSA P-256 (256-bit) - classical P-256 (fine for now, plan migration)
   Result: PASS (hybrid post-quantum key exchange supported)
== enc0redigital.github.io:443
   TLS 1.3:                 yes
   Hybrid PQC (forced):     yes, X25519MLKEM768 negotiated
   Default group:           X25519MLKEM768 (hybrid post-quantum)
   TLS 1.2 still accepted:  yes
   Leaf certificate key:    RSA 2048 - classical (fine for now, plan migration)
   Result: PASS (hybrid post-quantum key exchange supported)

PASS means the server negotiates the hybrid post-quantum key exchange X25519MLKEM768.
It does not check certificate signatures, which are still classical on the public web today.
Classical keys are not an emergency: plan migration to NIST PQC standards (ML-KEM, ML-DSA, SLH-DSA).
```

A host that does not support the hybrid group shows `Hybrid PQC (forced): no, server did not negotiate X25519MLKEM768` and `Result: FAIL (hybrid post-quantum key exchange not supported)`.

## What the results mean

| Line | Meaning |
|---|---|
| **TLS 1.3** | Whether the host completes a TLS 1.3 handshake. TLS 1.3 is where post-quantum key exchange is deployed. |
| **Hybrid PQC (forced)** | The script offers **only** X25519MLKEM768. "yes" means the server negotiated it. This decides PASS or FAIL. |
| **Default group** | The key-exchange group chosen when the client offers its normal list. "X25519MLKEM768 (hybrid post-quantum)" means post-quantum protection is used by default, not just supported. |
| **TLS 1.2 still accepted** | Whether the host still allows TLS 1.2. Common today; worth knowing for your inventory. |
| **Leaf certificate key** | The server certificate's key type, size and curve. RSA, P-256 and Ed25519 are marked "classical (fine for now, plan migration)". |
| **Result** | PASS = hybrid post-quantum key exchange supported. FAIL = not supported. ERROR = the host could not be checked. |

Notes:

- PASS covers **key exchange** only. Public certificate authorities do not yet issue post-quantum certificates, so classical certificate keys are expected today.
- Classical keys such as P-256, Ed25519 and RSA are not an emergency. NIST lists curves smaller than 384 bits, including P-256 and Ed25519, as deprecated now and disallowed after December 31, 2027, and RSA as deprecated after December 31, 2028 ([NIST](https://csrc.nist.gov/projects/crypto-transitions)). Plan migration; don't panic-replace working systems.
- If your site is hosted by a provider or CDN, post-quantum support depends on that provider's TLS settings.

## No terminal? Use Chrome DevTools

1. Open the site in Google Chrome.
2. Open DevTools (F12, or Ctrl+Shift+I / Cmd+Option+I on Mac).
3. Open the **Security** tab (use the » menu if it is hidden).
4. Look at the connection details for the key exchange. A hybrid post-quantum key exchange is shown with a name that includes MLKEM, such as X25519MLKEM768.

## Verify the script

```bash
bash -n pqc-check.sh
shellcheck pqc-check.sh
```

---

## Next steps from Enc0re Digital

- Bank & Crypto Security Bundle: [digital.enc0re.org/b/OHtze](https://digital.enc0re.org/b/OHtze?utm_source=github&utm_medium=readme&utm_campaign=nsa-pqc)
- Store: [digital.enc0re.org](https://digital.enc0re.org/?utm_source=github&utm_medium=readme&utm_campaign=nsa-pqc)

---

Enc0re Digital • 100% Disabled Combat Veteran-Owned • Veteran-Made • https://digital.enc0re.org • X: @Enc0reDigitalHQ • support@enc0re.org
