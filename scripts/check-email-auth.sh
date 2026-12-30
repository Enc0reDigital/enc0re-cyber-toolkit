#!/usr/bin/env bash
# check-email-auth.sh - Read-only DNS check of email authentication records.
#
# Looks up public SPF, DMARC, MX, CAA, and (optionally) DKIM records for a
# domain you supply. It only sends DNS queries. It never changes DNS or any
# local configuration, and it sends no telemetry.
#
# Part of the Enc0re Cyber Toolkit (MIT License).
# Enc0re Digital - 100% Disabled Combat Veteran-Owned / Veteran-Made
#
# Usage: ./check-email-auth.sh <domain> [dkim-selector ...]
# Example: ./check-email-auth.sh example.com selector1

set -u
set -o pipefail

VERSION="1.0.0"
WARNINGS=0

usage() {
  cat <<'EOF'
check-email-auth.sh - read-only SPF / DMARC / MX / CAA / DKIM DNS checker

Usage:
  check-email-auth.sh <domain> [dkim-selector ...]
  check-email-auth.sh --help
  check-email-auth.sh --version

Arguments:
  domain          Domain to check, e.g. example.com (no scheme, path, or port)
  dkim-selector   Optional DKIM selector(s) to look up at
                  <selector>._domainkey.<domain>

Requires: dig (Debian/Ubuntu: dnsutils or bind9-dnsutils; Fedora/RHEL: bind-utils)

The script only reads public DNS records. Only check domains you own or are
authorized to check.
EOF
}

info() { printf '  [INFO] %s\n' "$*"; }
ok()   { printf '  [ OK ] %s\n' "$*"; }
warn() { printf '  [WARN] %s\n' "$*"; WARNINGS=$((WARNINGS + 1)); }
note() { printf '  [NOTE] %s\n' "$*"; }

case "${1:-}" in
  -h|--help) usage; exit 0 ;;
  -V|--version) printf '%s\n' "$VERSION"; exit 0 ;;
  "") usage >&2; exit 2 ;;
esac

if ! command -v dig >/dev/null 2>&1; then
  printf 'Error: dig was not found. Install it first (Debian/Ubuntu: sudo apt install dnsutils; Fedora/RHEL: sudo dnf install bind-utils).\n' >&2
  exit 3
fi

DOMAIN="$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')"
DOMAIN="${DOMAIN%.}"
shift

# Validate the domain: labels of letters, digits, hyphens; at least one dot.
LABEL='[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?'
if [[ ! "$DOMAIN" =~ ^$LABEL(\.$LABEL)+$ ]] || [[ ${#DOMAIN} -gt 253 ]]; then
  printf 'Error: "%s" is not a valid domain name. Use a bare domain such as example.com.\n' "$DOMAIN" >&2
  exit 2
fi

SELECTORS=()
for sel in "$@"; do
  sel="$(printf '%s' "$sel" | tr '[:upper:]' '[:lower:]')"
  if [[ ! "$sel" =~ ^[a-z0-9]([a-z0-9._-]{0,61}[a-z0-9])?$ ]]; then
    printf 'Error: "%s" is not a valid DKIM selector.\n' "$sel" >&2
    exit 2
  fi
  SELECTORS+=("$sel")
done

# query TYPE NAME -> prints answer records, one per line. Read-only DNS lookup.
query() {
  dig +short +time=5 +tries=2 "$1" "$2" 2>/dev/null
}

# txt NAME -> prints TXT records with surrounding quotes removed and chunks joined.
txt() {
  query TXT "$1" | sed -e 's/" "//g' -e 's/^"//' -e 's/"$//'
}

printf 'Email authentication check for: %s\n' "$DOMAIN"
printf 'Read-only DNS lookups only. Nothing is modified.\n\n'

# ---------- MX ----------
printf 'MX records\n'
MX="$(query MX "$DOMAIN")"
if [[ -z "$MX" ]]; then
  note "No MX records found. The domain may not receive mail, or may fall back to its A/AAAA record."
elif printf '%s\n' "$MX" | grep -Eq '^0[[:space:]]+\.?$'; then
  ok "Null MX (0 .) published: the domain explicitly accepts no mail."
  printf '%s\n' "$MX" | sed 's/^/         /'
else
  ok "MX records found:"
  printf '%s\n' "$MX" | sed 's/^/         /'
fi
printf '\n'

# ---------- SPF ----------
printf 'SPF\n'
ALL_TXT="$(txt "$DOMAIN")"
SPF_RECORDS="$(printf '%s\n' "$ALL_TXT" | grep -iE '^v=spf1([[:space:]]|$)' || true)"
SPF_COUNT=0
if [[ -n "$SPF_RECORDS" ]]; then
  SPF_COUNT="$(printf '%s\n' "$SPF_RECORDS" | grep -c .)"
fi

if [[ "$SPF_COUNT" -eq 0 ]]; then
  warn "No SPF record found."
elif [[ "$SPF_COUNT" -gt 1 ]]; then
  warn "Found $SPF_COUNT SPF records. A domain must publish exactly one; multiple records cause permerror."
  printf '%s\n' "$SPF_RECORDS" | sed 's/^/         /'
else
  ok "One SPF record found:"
  printf '         %s\n' "$SPF_RECORDS"
  SPF_LOWER="$(printf '%s' "$SPF_RECORDS" | tr '[:upper:]' '[:lower:]')"

  if [[ "$SPF_LOWER" =~ (^|[[:space:]])\+all([[:space:]]|$) ]]; then
    warn "SPF ends with +all, which allows any server to send as this domain."
  elif [[ "$SPF_LOWER" =~ (^|[[:space:]])-all([[:space:]]|$) ]]; then
    ok "SPF ends with -all (fail for unlisted senders)."
  elif [[ "$SPF_LOWER" =~ (^|[[:space:]])~all([[:space:]]|$) ]]; then
    ok "SPF ends with ~all (softfail for unlisted senders)."
  elif [[ "$SPF_LOWER" =~ (^|[[:space:]])\?all([[:space:]]|$) ]]; then
    warn "SPF ends with ?all (neutral), which gives receivers no guidance."
  else
    note "SPF has no explicit all mechanism; unlisted senders default to neutral."
  fi

  if [[ "$SPF_LOWER" =~ (^|[[:space:]])\+?ptr([:/[:space:]]|$) ]]; then
    warn "SPF uses the ptr mechanism, which RFC 7208 advises against."
  fi

  # Count DNS-lookup mechanisms (top level only; nested includes are not expanded).
  LOOKUPS="$(printf '%s\n' "$SPF_LOWER" | tr ' ' '\n' | grep -cE '^\+?(include:|a([:/]|$)|mx([:/]|$)|ptr([:/]|$)|exists:|redirect=)' || true)"
  if [[ "$LOOKUPS" -gt 10 ]]; then
    warn "SPF has $LOOKUPS top-level DNS-lookup mechanisms; the limit is 10."
  elif [[ "$LOOKUPS" -ge 8 ]]; then
    note "SPF has $LOOKUPS top-level DNS-lookup mechanisms (limit 10, nested includes not counted)."
  else
    info "SPF has $LOOKUPS top-level DNS-lookup mechanisms (limit 10, nested includes not counted)."
  fi
fi
printf '\n'

# ---------- DMARC ----------
printf 'DMARC\n'
DMARC_TXT="$(txt "_dmarc.$DOMAIN")"
DMARC_RECORDS="$(printf '%s\n' "$DMARC_TXT" | grep -iE '^v=DMARC1([[:space:]]*;|$)' || true)"
DMARC_COUNT=0
if [[ -n "$DMARC_RECORDS" ]]; then
  DMARC_COUNT="$(printf '%s\n' "$DMARC_RECORDS" | grep -c .)"
fi

if [[ "$DMARC_COUNT" -eq 0 ]]; then
  warn "No DMARC record found at _dmarc.$DOMAIN."
elif [[ "$DMARC_COUNT" -gt 1 ]]; then
  warn "Found $DMARC_COUNT DMARC records. Publish exactly one."
  printf '%s\n' "$DMARC_RECORDS" | sed 's/^/         /'
else
  ok "DMARC record found:"
  printf '         %s\n' "$DMARC_RECORDS"
  DMARC_CLEAN="$(printf '%s' "$DMARC_RECORDS" | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]')"
  POLICY="$(printf '%s' "$DMARC_CLEAN" | tr ';' '\n' | sed -n 's/^p=//p' | head -n 1)"
  SUBPOLICY="$(printf '%s' "$DMARC_CLEAN" | tr ';' '\n' | sed -n 's/^sp=//p' | head -n 1)"
  PCT="$(printf '%s' "$DMARC_CLEAN" | tr ';' '\n' | sed -n 's/^pct=//p' | head -n 1)"

  case "$POLICY" in
    reject)     ok "Policy p=reject (failing mail is rejected)." ;;
    quarantine) ok "Policy p=quarantine (failing mail goes to spam/junk)." ;;
    none)       note "Policy p=none (monitoring only). Review reports, then plan to move to quarantine and reject." ;;
    "")         warn "DMARC record has no p= policy tag." ;;
    *)          warn "DMARC policy p=$POLICY is not a recognized value." ;;
  esac
  if [[ -n "$SUBPOLICY" ]]; then
    info "Subdomain policy sp=$SUBPOLICY."
  fi
  if [[ -n "$PCT" && "$PCT" != "100" ]]; then
    note "pct=$PCT: the policy applies to only part of failing mail."
  fi
  if [[ "$DMARC_CLEAN" == *"rua="* ]]; then
    ok "Aggregate report address (rua) is set."
  else
    note "No rua tag: you will not receive aggregate reports."
  fi
fi
printf '\n'

# ---------- CAA ----------
printf 'CAA records\n'
CAA="$(query CAA "$DOMAIN")"
if [[ -z "$CAA" ]]; then
  note "No CAA records found on $DOMAIN. Any publicly trusted certificate authority may issue certificates (a parent domain's CAA may still apply)."
else
  ok "CAA records found:"
  printf '%s\n' "$CAA" | sed 's/^/         /'
fi
printf '\n'

# ---------- DKIM (optional) ----------
if [[ "${#SELECTORS[@]}" -gt 0 ]]; then
  printf 'DKIM\n'
  for sel in "${SELECTORS[@]}"; do
    NAME="$sel._domainkey.$DOMAIN"
    DKIM_TXT="$(txt "$NAME")"
    DKIM_CNAME="$(query CNAME "$NAME")"
    if [[ -n "$DKIM_TXT" ]]; then
      if printf '%s\n' "$DKIM_TXT" | grep -qE '(^|;[[:space:]]*)p=[[:space:]]*(;|$)'; then
        warn "Selector $sel: DKIM record exists but the public key (p=) is empty, which means the key is revoked."
      else
        ok "Selector $sel: DKIM record found at $NAME."
      fi
      printf '%s\n' "$DKIM_TXT" | cut -c1-120 | sed 's/^/         /'
    elif [[ -n "$DKIM_CNAME" ]]; then
      ok "Selector $sel: CNAME found at $NAME -> $DKIM_CNAME"
      TARGET_TXT="$(txt "${DKIM_CNAME%.}")"
      if [[ -n "$TARGET_TXT" ]]; then
        printf '%s\n' "$TARGET_TXT" | cut -c1-120 | sed 's/^/         /'
      else
        warn "Selector $sel: CNAME target has no TXT record."
      fi
    else
      warn "Selector $sel: no DKIM record found at $NAME."
    fi
  done
  printf '\n'
else
  printf 'DKIM\n'
  note "No selector supplied. DKIM selectors cannot be discovered reliably from DNS; pass one or more selectors to check them."
  printf '\n'
fi

printf 'Done. Warnings: %d\n' "$WARNINGS"
exit 0
