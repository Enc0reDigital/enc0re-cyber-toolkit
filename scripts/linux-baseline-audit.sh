#!/usr/bin/env bash
# linux-baseline-audit.sh - Read-only Linux security posture audit.
#
# Reports on SSH server settings, firewall status, automatic security updates,
# listening ports, and world-writable files. It makes ZERO system
# modifications: no files are written, no services are started, stopped, or
# reconfigured, and no packages are installed. It sends no telemetry.
#
# Some checks show more detail when run with sudo (for example, process names
# for sockets owned by other users, or firewall rules). The script never calls
# sudo itself.
#
# Part of the Enc0re Cyber Toolkit (MIT License).
# Enc0re Digital - 100% Disabled Combat Veteran-Owned / Veteran-Made
#
# Usage: ./linux-baseline-audit.sh [--quick] [--help] [--version]
#   --quick   Skip the world-writable file scan.

set -u
set -o pipefail

VERSION="1.0.0"
QUICK=0
FINDINGS=0

usage() {
  cat <<'EOF'
linux-baseline-audit.sh - read-only Linux security posture audit

Usage:
  linux-baseline-audit.sh [--quick]
  linux-baseline-audit.sh --help
  linux-baseline-audit.sh --version

Options:
  --quick   Skip the world-writable file scan (faster on large systems)

Checks: SSH server configuration, firewall status, automatic security
updates, listening TCP/UDP ports, and world-writable files.

This script only reads and reports. It changes nothing. Run it with sudo if
you want full detail for firewall rules and socket owners.
EOF
}

section() { printf '\n== %s ==\n' "$*"; }
ok()      { printf '  [ OK ] %s\n' "$*"; }
info()    { printf '  [INFO] %s\n' "$*"; }
note()    { printf '  [NOTE] %s\n' "$*"; }
warn()    { printf '  [WARN] %s\n' "$*"; FINDINGS=$((FINDINGS + 1)); }

for arg in "$@"; do
  case "$arg" in
    -h|--help) usage; exit 0 ;;
    -V|--version) printf '%s\n' "$VERSION"; exit 0 ;;
    --quick) QUICK=1 ;;
    *) printf 'Error: unknown option "%s"\n' "$arg" >&2; usage >&2; exit 2 ;;
  esac
done

have() { command -v "$1" >/dev/null 2>&1; }

IS_ROOT=0
if [[ "$(id -u)" -eq 0 ]]; then IS_ROOT=1; fi

printf 'Linux baseline audit (read-only) - version %s\n' "$VERSION"
printf 'Date: %s\n' "$(date '+%Y-%m-%d %H:%M:%S %Z')"
if [[ -r /etc/os-release ]]; then
  # shellcheck disable=SC1091
  . /etc/os-release
  printf 'OS: %s\n' "${PRETTY_NAME:-unknown}"
fi
printf 'Kernel: %s\n' "$(uname -r)"
if [[ "$IS_ROOT" -eq 1 ]]; then
  printf 'Running as root: yes\n'
else
  printf 'Running as root: no (some details may be hidden; re-run with sudo for full detail)\n'
fi

# ---------------------------------------------------------------- SSH
section "SSH server configuration"

SSHD_BIN=""
for candidate in sshd /usr/sbin/sshd /usr/local/sbin/sshd; do
  if have "$candidate"; then SSHD_BIN="$(command -v "$candidate")"; break; fi
done

SSH_EFFECTIVE=""
SSH_SOURCE=""
if [[ -n "$SSHD_BIN" ]]; then
  # sshd -T prints the effective configuration and does not start the server.
  if SSH_EFFECTIVE="$("$SSHD_BIN" -T 2>/dev/null)" && [[ -n "$SSH_EFFECTIVE" ]]; then
    SSH_SOURCE="sshd -T (effective configuration)"
  fi
fi

if [[ -z "$SSH_SOURCE" && -r /etc/ssh/sshd_config ]]; then
  SSH_SOURCE="/etc/ssh/sshd_config and /etc/ssh/sshd_config.d/*.conf (file contents; defaults apply where unset)"
fi

if [[ -z "$SSHD_BIN" && ! -e /etc/ssh/sshd_config ]]; then
  info "No SSH server detected."
elif [[ -z "$SSH_SOURCE" ]]; then
  note "SSH configuration is not readable by this user. Re-run with sudo."
else
  info "Source: $SSH_SOURCE"

  # ssh_get KEY -> prints the effective or configured value (lower case), or empty.
  ssh_get() {
    local key="$1" val=""
    if [[ -n "$SSH_EFFECTIVE" ]]; then
      val="$(printf '%s\n' "$SSH_EFFECTIVE" | awk -v k="$(printf '%s' "$key" | tr '[:upper:]' '[:lower:]')" 'tolower($1) == k { $1=""; sub(/^ /, ""); print; exit }')"
    else
      # Later Include files can override; take the first uncommented occurrence,
      # which is how OpenSSH resolves most keywords (first obtained value wins).
      local files=()
      [[ -r /etc/ssh/sshd_config ]] && files+=(/etc/ssh/sshd_config)
      local f
      for f in /etc/ssh/sshd_config.d/*.conf; do
        [[ -r "$f" ]] && files+=("$f")
      done
      if [[ "${#files[@]}" -gt 0 ]]; then
        val="$(grep -hiE "^[[:space:]]*$key[[:space:]]+" "${files[@]}" 2>/dev/null | head -n 1 | awk '{ $1=""; sub(/^ /, ""); print }')"
      fi
    fi
    printf '%s' "$val" | tr '[:upper:]' '[:lower:]'
  }

  V="$(ssh_get PermitRootLogin)"
  case "$V" in
    no) ok "PermitRootLogin no" ;;
    prohibit-password|without-password) note "PermitRootLogin $V (root may log in with keys only). Consider 'no'." ;;
    yes) warn "PermitRootLogin yes: root can log in with a password." ;;
    "") note "PermitRootLogin not set explicitly (OpenSSH default is prohibit-password)." ;;
    *) info "PermitRootLogin $V" ;;
  esac

  V="$(ssh_get PasswordAuthentication)"
  case "$V" in
    no) ok "PasswordAuthentication no (key-based login only)" ;;
    yes) warn "PasswordAuthentication yes: passwords are accepted over SSH. Prefer keys plus MFA where possible." ;;
    "") note "PasswordAuthentication not set explicitly (OpenSSH default is yes)." ;;
  esac

  V="$(ssh_get KbdInteractiveAuthentication)"
  [[ -z "$V" ]] && V="$(ssh_get ChallengeResponseAuthentication)"
  case "$V" in
    yes) info "Keyboard-interactive authentication is enabled (often used for MFA such as PAM one-time codes)." ;;
    no) info "Keyboard-interactive authentication is disabled." ;;
  esac

  V="$(ssh_get PermitEmptyPasswords)"
  case "$V" in
    yes) warn "PermitEmptyPasswords yes: accounts with empty passwords can log in." ;;
    no|"") ok "PermitEmptyPasswords no (default)" ;;
  esac

  V="$(ssh_get PubkeyAuthentication)"
  case "$V" in
    no) warn "PubkeyAuthentication no: SSH keys are disabled." ;;
    yes|"") ok "PubkeyAuthentication yes (default)" ;;
  esac

  V="$(ssh_get X11Forwarding)"
  case "$V" in
    yes) note "X11Forwarding yes. Disable it unless needed." ;;
    no|"") ok "X11Forwarding no (default)" ;;
  esac

  V="$(ssh_get MaxAuthTries)"
  if [[ "$V" =~ ^[0-9]+$ ]]; then
    if [[ "$V" -le 4 ]]; then ok "MaxAuthTries $V"; else note "MaxAuthTries $V (consider 4 or fewer)."; fi
  fi

  V="$(ssh_get AllowTcpForwarding)"
  [[ -n "$V" ]] && info "AllowTcpForwarding $V"

  V="$(ssh_get Port)"
  [[ -n "$V" ]] && info "SSH port(s): $V"
fi

# ---------------------------------------------------------------- Firewall
section "Firewall status"
FW_FOUND=0

if have ufw; then
  FW_FOUND=1
  if [[ -r /etc/ufw/ufw.conf ]]; then
    if grep -qiE '^[[:space:]]*ENABLED=yes' /etc/ufw/ufw.conf; then
      ok "ufw is enabled (per /etc/ufw/ufw.conf)."
    else
      warn "ufw is installed but disabled (per /etc/ufw/ufw.conf)."
    fi
  fi
  UFW_STATUS="$(ufw status verbose 2>/dev/null || true)"
  if [[ -n "$UFW_STATUS" ]]; then
    printf '%s\n' "$UFW_STATUS" | sed 's/^/         /'
  else
    info "Detailed ufw status requires root (sudo ufw status verbose)."
  fi
fi

if have firewall-cmd; then
  FW_FOUND=1
  FWSTATE="$(firewall-cmd --state 2>/dev/null || true)"
  if [[ "$FWSTATE" == "running" ]]; then
    ok "firewalld is running. Default zone: $(firewall-cmd --get-default-zone 2>/dev/null || echo unknown)"
  elif [[ -n "$FWSTATE" ]]; then
    warn "firewalld state: $FWSTATE"
  else
    info "firewalld is installed but its state could not be read (it may not be running)."
  fi
fi

if have nft; then
  NFT_RULESET="$(nft list ruleset 2>/dev/null || true)"
  if [[ -n "$NFT_RULESET" ]]; then
    FW_FOUND=1
    TABLES="$(printf '%s\n' "$NFT_RULESET" | grep -cE '^table ' || true)"
    ok "nftables ruleset is readable and defines $TABLES table(s)."
  elif [[ "$IS_ROOT" -eq 0 ]]; then
    info "nftables ruleset requires root to read."
  fi
fi

if have systemctl; then
  for svc in nftables iptables netfilter-persistent; do
    if systemctl is-active --quiet "$svc" 2>/dev/null; then
      FW_FOUND=1
      info "$svc service is active."
    fi
  done
fi

if [[ "$FW_FOUND" -eq 0 ]]; then
  note "No host firewall (ufw, firewalld, or readable nftables ruleset) was detected. Confirm how this host is protected."
fi

# ---------------------------------------------------------------- Updates
section "Automatic security updates"
UPD_FOUND=0

if [[ -e /etc/debian_version ]] || have apt-get; then
  UPD_FOUND=1
  if dpkg-query -W -f='${Status}' unattended-upgrades 2>/dev/null | grep -q 'install ok installed'; then
    ok "unattended-upgrades package is installed."
  else
    warn "unattended-upgrades package is not installed."
  fi
  AUTO_FILES=()
  for f in /etc/apt/apt.conf.d/20auto-upgrades /etc/apt/apt.conf.d/50unattended-upgrades; do
    [[ -r "$f" ]] && AUTO_FILES+=("$f")
  done
  if [[ "${#AUTO_FILES[@]}" -gt 0 ]]; then
    UUL="$(grep -hE '^[[:space:]]*APT::Periodic::Unattended-Upgrade' "${AUTO_FILES[@]}" 2>/dev/null | tail -n 1 || true)"
    LISTS="$(grep -hE '^[[:space:]]*APT::Periodic::Update-Package-Lists' "${AUTO_FILES[@]}" 2>/dev/null | tail -n 1 || true)"
    if printf '%s' "$UUL" | grep -qE '"1"'; then
      ok "APT::Periodic::Unattended-Upgrade is enabled."
    else
      warn "APT::Periodic::Unattended-Upgrade is not enabled."
    fi
    if printf '%s' "$LISTS" | grep -qE '"1"'; then
      ok "APT::Periodic::Update-Package-Lists is enabled."
    else
      note "APT::Periodic::Update-Package-Lists is not enabled."
    fi
  else
    note "No readable APT periodic configuration found."
  fi
  if have systemctl && systemctl is-enabled --quiet unattended-upgrades 2>/dev/null; then
    info "unattended-upgrades service is enabled."
  fi
  if [[ -r /var/lib/apt/periodic/upgrade-stamp ]]; then
    info "Last unattended upgrade stamp: $(date -r /var/lib/apt/periodic/upgrade-stamp '+%Y-%m-%d %H:%M' 2>/dev/null || echo unknown)"
  fi
fi

if have dnf; then
  UPD_FOUND=1
  if rpm -q dnf-automatic >/dev/null 2>&1; then
    ok "dnf-automatic is installed."
    if have systemctl; then
      if systemctl is-enabled --quiet dnf-automatic.timer 2>/dev/null || systemctl is-enabled --quiet dnf-automatic-install.timer 2>/dev/null; then
        ok "A dnf-automatic timer is enabled."
      else
        warn "No dnf-automatic timer is enabled."
      fi
    fi
  else
    note "dnf-automatic is not installed. Check whether another update mechanism is used."
  fi
fi

if [[ "$UPD_FOUND" -eq 0 ]]; then
  note "Could not identify the package manager's automatic update mechanism on this system."
fi

if [[ -f /var/run/reboot-required ]]; then
  warn "A reboot is required to finish installing updates (/var/run/reboot-required exists)."
fi

# ---------------------------------------------------------------- Ports
section "Listening ports"
if have ss; then
  LISTEN="$(ss -H -lntu 2>/dev/null || ss -lntu 2>/dev/null | tail -n +2 || true)"
  if [[ -z "$LISTEN" ]]; then
    info "No listening TCP/UDP sockets reported."
  else
    COUNT="$(printf '%s\n' "$LISTEN" | grep -c . || true)"
    info "$COUNT listening TCP/UDP socket(s):"
    if have ss; then
      ss -lntup 2>/dev/null | sed 's/^/         /' || true
    fi
    EXPOSED="$(printf '%s\n' "$LISTEN" | awk '{ print $5 }' | grep -E '^(0\.0\.0\.0|\*|\[::\]):' | sort -u || true)"
    if [[ -n "$EXPOSED" ]]; then
      note "Sockets bound to all interfaces (reachable from the network unless firewalled):"
      printf '%s\n' "$EXPOSED" | sed 's/^/         /'
    else
      ok "No sockets are bound to all interfaces."
    fi
  fi
elif have netstat; then
  netstat -lntu 2>/dev/null | sed 's/^/         /' || true
else
  note "Neither ss nor netstat is available; skipping listening port check."
fi

# ---------------------------------------------------------------- World-writable
section "World-writable files"
if [[ "$QUICK" -eq 1 ]]; then
  info "Skipped (--quick)."
elif have find; then
  SCAN_DIRS=()
  for d in /etc /usr /var /opt /srv /home /root; do
    [[ -d "$d" && -r "$d" ]] && SCAN_DIRS+=("$d")
  done
  if [[ "${#SCAN_DIRS[@]}" -eq 0 ]]; then
    note "No readable directories to scan."
  else
    info "Scanning: ${SCAN_DIRS[*]} (local filesystems only; sticky world-writable directories are normal and excluded)"
    WW_FILES="$(find "${SCAN_DIRS[@]}" -xdev -type f -perm -0002 2>/dev/null | head -n 50 || true)"
    WW_DIRS="$(find "${SCAN_DIRS[@]}" -xdev -type d -perm -0002 ! -perm -1000 2>/dev/null | head -n 50 || true)"
    if [[ -n "$WW_FILES" ]]; then
      warn "World-writable files found (showing up to 50):"
      printf '%s\n' "$WW_FILES" | sed 's/^/         /'
    else
      ok "No world-writable files found in the scanned directories."
    fi
    if [[ -n "$WW_DIRS" ]]; then
      warn "World-writable directories without the sticky bit (showing up to 50):"
      printf '%s\n' "$WW_DIRS" | sed 's/^/         /'
    else
      ok "No world-writable directories without the sticky bit found."
    fi
  fi
else
  note "find is not available; skipping world-writable scan."
fi

section "Summary"
printf '  Items flagged [WARN]: %d\n' "$FINDINGS"
printf '  This report is informational. Review each warning in context before changing anything.\n'
printf '  No changes were made to this system.\n'
exit 0
