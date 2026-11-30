#!/usr/bin/env bash
# Runs test-medical-profile-me.sh twice against a locally running medical-service (PM2):
#   1. env loaded:     AUTH_SERVICE_URL comes from the env files (apps/medical-service/.env, root .env)
#   2. env not loaded: AUTH_SERVICE_URL is forced empty, so medical-service falls back to
#                      https://api.dev.hellomentor.in/auth-service and logs a startup warning
# medical-service is restarted for each mode and left in "env loaded" mode at the end.
# No env file is edited.
#
# Usage:
#   PHONE=<registered 10-digit number> scripts/test-medical-profile-me-env-modes.sh
#   HM_DIR=~/Desktop/hm (default)
set -uo pipefail

HM_DIR="${HM_DIR:-$HOME/Desktop/hm}"
PHONE="${PHONE:-}"
MEDICAL_URL="http://localhost:8011"
OTP_COOLDOWN_SECONDS=65
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

[ -n "$PHONE" ] || { echo "FAIL set PHONE to a registered user's phone number"; exit 2; }

# start_medical <AUTH_SERVICE_URL value | "--unset">
start_medical() {
  local -a env_args=(-u AUTH_SERVICE_URL)
  [ "$1" = "--unset" ] || env_args+=("AUTH_SERVICE_URL=$1")
  (cd "$HM_DIR" && npx pm2 delete medical-service >/dev/null 2>&1
   env "${env_args[@]}" npx pm2 start ecosystem.config.js --only medical-service >/dev/null)
  for _ in $(seq 1 60); do
    curl -s -m 2 -o /dev/null "$MEDICAL_URL/profile/me" && return 0
    sleep 3
  done
  echo "FAIL medical-service did not come up on $MEDICAL_URL"; exit 1
}

show_auth_url_log() {
  (cd "$HM_DIR" && npx pm2 logs medical-service --nostream --lines 20 2>/dev/null) \
    | grep -m1 "AUTH_SERVICE_URL is not set" >/dev/null \
    && echo "INFO startup warning logged: using the public gateway fallback" \
    || echo "INFO no fallback warning: using AUTH_SERVICE_URL from env"
}

results=()

echo "=== Mode 1: env loaded ==="
start_medical --unset
show_auth_url_log
PHONE="$PHONE" "$SCRIPT_DIR/test-medical-profile-me.sh"; results+=("env loaded: exit $?")

echo
echo "Waiting ${OTP_COOLDOWN_SECONDS}s for the OTP request cooldown..."
sleep "$OTP_COOLDOWN_SECONDS"

echo "=== Mode 2: env not loaded (fallback) ==="
start_medical ""
show_auth_url_log
PHONE="$PHONE" "$SCRIPT_DIR/test-medical-profile-me.sh"; results+=("env not loaded: exit $?")

echo
echo "Restoring medical-service to env-loaded mode"
start_medical --unset

echo
printf '%s\n' "${results[@]}"
[[ "${results[*]}" != *"exit 1"* ]]
