#!/usr/bin/env bash
# pqc-check.sh - Read-only post-quantum TLS readiness check for HTTPS hosts.
#
# For each hostname, reports whether TLS 1.3 is supported, whether the hybrid
# post-quantum key exchange X25519MLKEM768 is negotiated, the default negotiated
# group, whether TLS 1.2 is still accepted, and the leaf certificate key type.
# It only opens ordinary TLS connections to port 443 (or a port you choose).
# It never changes anything, never calls sudo, writes no files, and sends no telemetry.
#
# Part of the Enc0re Cyber Toolkit (MIT License).
# Enc0re Digital - 100% Disabled Combat Veteran-Owned / Veteran-Made
#
# Usage: ./pqc-check.sh <hostname> [hostname ...]
# Example: ./pqc-check.sh example.com www.example.com

set -u
set -o pipefail

VERSION="1.0.0"
TIMEOUT_SECS=10
PORT=443
OPENSSL_BIN="${OPENSSL_BIN:-openssl}"

usage() {
  cat <<'EOF'
pqc-check.sh - read-only post-quantum TLS readiness check (hybrid key exchange)

Usage:
  pqc-check.sh [options] <hostname> [hostname ...]
  pqc-check.sh --help
  pqc-check.sh --version

Arguments:
  hostname        Host to check, e.g. example.com. No scheme, path, port, or
                  special characters. Give several hosts separated by spaces.

Options:
  -p, --port N    TCP port to connect to (default 443)
  -t, --timeout N Seconds to wait for each TLS connection (default 10)
  -h, --help      Show this help
      --version   Show the version

What it reports for each host:
  TLS 1.3                 supported or not
  Hybrid PQC (forced)     result of offering only X25519MLKEM768 over TLS 1.3
  Default group           key-exchange group negotiated with default settings
  TLS 1.2                 still accepted or not
  Leaf certificate key    type, size, and curve
  Result                  PASS if X25519MLKEM768 is negotiated, otherwise FAIL

Requires OpenSSL 3.5 or newer (adds ML-KEM support) and the "timeout" command.
Only check hosts you own or are authorized to check.

Exit codes:
  0  every host PASSed
  1  at least one host FAILed or could not be checked
  2  bad usage or invalid hostname
  3  missing requirement (OpenSSL missing or older than 3.5, or no "timeout")
EOF
}

die_usage() {
  echo "Error: $*" >&2
  echo "Run with --help for usage." >&2
  exit 2
}

HOSTS=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --version) echo "pqc-check.sh $VERSION"; exit 0 ;;
    -p|--port)
      [[ $# -ge 2 ]] || die_usage "$1 needs a value"
      PORT="$2"; shift 2 ;;
    -t|--timeout)
      [[ $# -ge 2 ]] || die_usage "$1 needs a value"
      TIMEOUT_SECS="$2"; shift 2 ;;
    --) shift; while [[ $# -gt 0 ]]; do HOSTS+=("$1"); shift; done ;;
    -*) die_usage "unknown option: $1" ;;
    *) HOSTS+=("$1"); shift ;;
  esac
done

[[ ${#HOSTS[@]} -gt 0 ]] || die_usage "give at least one hostname"
if ! [[ "$PORT" =~ ^[0-9]{1,5}$ ]] || (( PORT < 1 || PORT > 65535 )); then die_usage "invalid port: $PORT"; fi
if ! [[ "$TIMEOUT_SECS" =~ ^[0-9]{1,4}$ ]] || (( TIMEOUT_SECS < 1 )); then die_usage "invalid timeout: $TIMEOUT_SECS"; fi

# Hostname validation: letters, digits, hyphens and dots only; labels 1-63 chars,
# no leading/trailing hyphen; total length up to 253. Rejects URLs, ports,
# paths, userinfo, wildcards, IPv6 literals and any other special character.
valid_hostname() {
  local h="$1" label
  [[ ${#h} -le 253 ]] || return 1
  [[ "$h" =~ ^[A-Za-z0-9.-]+$ ]] || return 1
  [[ "$h" != .* && "$h" != *. && "$h" != *..* ]] || return 1
  local IFS=.
  for label in $h; do
    [[ ${#label} -le 63 ]] || return 1
    [[ "$label" =~ ^[A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?$ ]] || return 1
  done
  return 0
}

for h in "${HOSTS[@]}"; do
  valid_hostname "$h" || die_usage "invalid hostname '$h' (use a bare hostname such as example.com, not a URL)"
done

command -v "$OPENSSL_BIN" >/dev/null 2>&1 || { echo "Error: openssl not found. Install OpenSSL 3.5 or newer." >&2; exit 3; }
command -v timeout >/dev/null 2>&1 || { echo "Error: the 'timeout' command (GNU coreutils) is required." >&2; exit 3; }

OSSL_VERSION_LINE="$("$OPENSSL_BIN" version 2>/dev/null || true)"
OSSL_VER="$(awk '{print $2}' <<<"$OSSL_VERSION_LINE")"
OSSL_MAJOR="${OSSL_VER%%.*}"
OSSL_REST="${OSSL_VER#*.}"
OSSL_MINOR="${OSSL_REST%%.*}"
if [[ "$OSSL_VERSION_LINE" != OpenSSL* ]] || ! [[ "$OSSL_MAJOR" =~ ^[0-9]+$ && "$OSSL_MINOR" =~ ^[0-9]+$ ]]; then
  echo "Error: could not read an OpenSSL version from '$OSSL_VERSION_LINE'. This script needs OpenSSL 3.5 or newer (LibreSSL and other variants are not supported)." >&2
  exit 3
fi
if (( OSSL_MAJOR < 3 || (OSSL_MAJOR == 3 && OSSL_MINOR < 5) )); then
  echo "Error: $OSSL_VERSION_LINE is too old. This script needs OpenSSL 3.5 or newer, which adds the ML-KEM post-quantum groups such as X25519MLKEM768." >&2
  exit 3
fi
if ! "$OPENSSL_BIN" list -tls-groups 2>/dev/null | tr ':' '\n' | grep -qx 'X25519MLKEM768'; then
  echo "Error: this OpenSSL build does not offer the X25519MLKEM768 group. Install OpenSSL 3.5 or newer with ML-KEM support." >&2
  exit 3
fi

# Run s_client with a timeout; stdin closed so it does not wait for input.
s_client() {
  local host="$1"; shift
  timeout "$TIMEOUT_SECS" "$OPENSSL_BIN" s_client -connect "${host}:${PORT}" -servername "$host" "$@" </dev/null 2>&1
}

FAILURES=0

check_host() {
  local host="$1"
  local out13 outhy out12 outdef group_forced proto13 proto12
  local tls13="no" hybrid="no" tls12="unknown" default_group="unknown"
  local key_desc="unknown" key_note="" reachable="yes"

  echo "== $host:$PORT"

  # 1) TLS 1.3 with default groups
  out13="$(s_client "$host" -tls1_3 -brief)"
  proto13="$(sed -n 's/^Protocol version: //p' <<<"$out13" | head -n1)"
  if [[ "$proto13" == "TLSv1.3" ]]; then
    tls13="yes"
    default_group="$(sed -n -e 's/^Negotiated TLS1.3 group: //p' -e 's/^Peer Temp Key: \([^,]*\).*/\1/p' <<<"$out13" | grep -v '^<NULL>$' | head -n1)"
    [[ -n "$default_group" ]] || default_group="unknown"
  elif grep -qiE 'connect(ion)? (refused|timed out)|unable to load|Name or service not known|Temporary failure|getaddrinfo|errno=' <<<"$out13" && ! grep -q 'CONNECTED' <<<"$out13"; then
    reachable="no"
  fi

  if [[ "$reachable" == "no" ]]; then
    echo "   Could not connect (DNS failure, refused, or timed out)."
    echo "   Result: ERROR (host not checked)"
    FAILURES=$((FAILURES + 1))
    return
  fi

  # If TLS 1.3 failed, see whether the host answers at all (any TLS version).
  if [[ "$tls13" == "no" ]]; then
    outdef="$(s_client "$host" -brief)"
    if ! grep -qE 'Protocol version|CONNECTION ESTABLISHED' <<<"$outdef"; then
      echo "   Could not establish a TLS connection."
      echo "   Result: ERROR (host not checked)"
      FAILURES=$((FAILURES + 1))
      return
    fi
  fi

  # 2) Force hybrid PQC group only
  outhy="$(s_client "$host" -tls1_3 -groups X25519MLKEM768)"
  group_forced="$(sed -n 's/^Negotiated TLS1.3 group: //p' <<<"$outhy" | head -n1)"
  if [[ "$group_forced" == "X25519MLKEM768" ]] && grep -q 'Protocol *: TLSv1.3\|New, TLSv1.3' <<<"$outhy"; then
    hybrid="yes"
  fi

  # 3) TLS 1.2
  out12="$(s_client "$host" -tls1_2 -brief)"
  proto12="$(sed -n 's/^Protocol version: //p' <<<"$out12" | head -n1)"
  if [[ "$proto12" == "TLSv1.2" ]]; then tls12="yes"; else tls12="no"; fi

  # 4) Leaf certificate key
  local cert keytext alg bits curve
  cert="$(s_client "$host" | sed -n '/-----BEGIN CERTIFICATE-----/,/-----END CERTIFICATE-----/p')"
  if [[ -n "$cert" ]]; then
    keytext="$("$OPENSSL_BIN" x509 -noout -text <<<"$cert" 2>/dev/null)"
    alg="$(sed -n 's/^ *Public Key Algorithm: //p' <<<"$keytext" | head -n1)"
    bits="$(sed -n 's/^ *Public-Key: (\([0-9]*\) bit).*/\1/p' <<<"$keytext" | head -n1)"
    curve="$(sed -n 's/^ *NIST CURVE: //p' <<<"$keytext" | head -n1)"
    [[ -n "$curve" ]] || curve="$(sed -n 's/^ *ASN1 OID: //p' <<<"$keytext" | head -n1)"
    case "$alg" in
      rsaEncryption|rsassaPss)
        key_desc="RSA ${bits:-?}"; key_note="classical (fine for now, plan migration)" ;;
      id-ecPublicKey)
        key_desc="ECDSA ${curve:-unknown curve} (${bits:-?}-bit)"
        case "$curve" in
          P-256|prime256v1) key_note="classical P-256 (fine for now, plan migration)" ;;
          P-384|secp384r1|P-521|secp521r1) key_note="classical ${curve} (interim option; plan migration to PQC signatures)" ;;
          *) key_note="classical (fine for now, plan migration)" ;;
        esac ;;
      ED25519)
        key_desc="Ed25519"; key_note="classical Ed25519 (fine for now, plan migration)" ;;
      ED448)
        key_desc="Ed448"; key_note="classical (interim option; plan migration to PQC signatures)" ;;
      "") key_desc="unknown" ;;
      *) key_desc="${alg}${bits:+ ${bits}-bit}"; key_note="review manually" ;;
    esac
  fi

  echo "   TLS 1.3:                 $tls13"
  if [[ "$hybrid" == "yes" ]]; then
    echo "   Hybrid PQC (forced):     yes, X25519MLKEM768 negotiated"
  else
    echo "   Hybrid PQC (forced):     no, server did not negotiate X25519MLKEM768"
  fi
  if [[ "$tls13" == "yes" ]]; then
    local dg_note=""
    case "$default_group" in
      *MLKEM*) dg_note=" (hybrid post-quantum)" ;;
      unknown) dg_note="" ;;
      *) dg_note=" (classical)" ;;
    esac
    echo "   Default group:           ${default_group}${dg_note}"
  else
    echo "   Default group:           n/a (TLS 1.3 not supported)"
  fi
  echo "   TLS 1.2 still accepted:  $tls12"
  echo "   Leaf certificate key:    ${key_desc}${key_note:+ - ${key_note}}"
  if [[ "$hybrid" == "yes" ]]; then
    echo "   Result: PASS (hybrid post-quantum key exchange supported)"
  else
    echo "   Result: FAIL (hybrid post-quantum key exchange not supported)"
    FAILURES=$((FAILURES + 1))
  fi
}

echo "pqc-check.sh $VERSION - read-only post-quantum TLS check ($OSSL_VERSION_LINE)"
for h in "${HOSTS[@]}"; do
  check_host "$h"
done
echo
echo "PASS means the server negotiates the hybrid post-quantum key exchange X25519MLKEM768."
echo "It does not check certificate signatures, which are still classical on the public web today."
echo "Classical keys are not an emergency: plan migration to NIST PQC standards (ML-KEM, ML-DSA, SLH-DSA)."

[[ $FAILURES -eq 0 ]] && exit 0
exit 1
