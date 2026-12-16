#!/usr/bin/env bash
# Restricted monitoring entrypoint for Icinga on Uberspace 7 and 8 hosts.
#
# Usable as SSH forced command (authorized_keys command="..."): arguments are
# then taken from SSH_ORIGINAL_COMMAND, otherwise from the command line. Only
# whitelisted checks run, and all arguments are validated.
#
# Usage: icinga-check.sh quota [-w WARN_PCT] [-c CRIT_PCT]

set -uo pipefail

unknown() {
  echo "UNKNOWN - $*"
  exit 3
}

check_quota() {
  local warn=90 crit=95 opt line used quota pct out
  OPTIND=1
  while getopts "w:c:" opt; do
    case "$opt" in
      w) warn=$OPTARG ;;
      c) crit=$OPTARG ;;
      *) unknown "Usage: quota [-w WARN_PCT] [-c CRIT_PCT]" ;;
    esac
  done
  [[ "$warn" =~ ^[0-9]+$ && "$crit" =~ ^[0-9]+$ ]] || unknown "Thresholds must be integers"

  # Only query the primary group: on Uberspace 8 users are also in the "asteroids" group.
  # -w: raw 1K blocks without line wrapping, -l: local filesystems only (no RPC hangs).
  # quota's exit code signals "over quota", so we rely on parsing instead.
  line=$(quota -gwl "$(id -gn)" 2>&1 | tail -n 1)
  read -r _ used quota _ <<< "$line"
  used=${used%\*}  # quota appends "*" when the soft limit is exceeded
  [[ "$used" =~ ^[0-9]+$ && "$quota" =~ ^[0-9]+$ && "$quota" -gt 0 ]] \
    || unknown "Cannot parse quota output: $line"

  pct=$(( used * 100 / quota ))
  out="${pct}% used ($(( used / 1024 ))M of $(( quota / 1024 ))M)|used=${pct}%;${warn};${crit};0"

  if (( pct >= crit )); then
    echo "QUOTA CRITICAL - $out"; exit 2
  elif (( pct >= warn )); then
    echo "QUOTA WARNING - $out"; exit 1
  fi
  echo "QUOTA OK - $out"
}

if [[ -n "${SSH_ORIGINAL_COMMAND:-}" ]]; then
  read -ra ARGS <<< "$SSH_ORIGINAL_COMMAND"
  # Accept the script path as first word, so callers work with and without forced command
  [[ "${ARGS[0]:-}" == *icinga-check.sh ]] && ARGS=("${ARGS[@]:1}")
else
  ARGS=("$@")
fi

case "${ARGS[0]:-}" in
  quota) check_quota "${ARGS[@]:1}" ;;
  *) unknown "Unknown check '${ARGS[0]:-}'. Available: quota" ;;
esac
