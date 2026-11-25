#!/usr/bin/env bash
# Logs in through the v2 OTP flow and runs test-auth-user-me.sh with the issued access token.
# Only works when auth-service runs with NODE_ENV=development, because only then does
# POST /v2/auth/otp/request return the OTP in data.otp.
#
# Usage:
#   PHONE=<registered 10-digit number> scripts/test-auth-user-me-with-login.sh [base-url]
#   COUNTRY_CODE=+91 (default) BASE_URL=http://localhost:8005 (default)
set -uo pipefail

BASE_URL="${1:-${BASE_URL:-http://localhost:8005}}"
BASE_URL="${BASE_URL%/}"
COUNTRY_CODE="${COUNTRY_CODE:-+91}"
PHONE="${PHONE:-}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

[ -n "$PHONE" ] || { echo "FAIL set PHONE to a registered user's phone number"; exit 2; }
for bin in curl jq; do
  command -v "$bin" >/dev/null || { echo "FAIL missing dependency: $bin"; exit 2; }
done

login_body() {
  jq -n --arg cc "$COUNTRY_CODE" --arg p "$PHONE" --arg otp "${1:-}" \
    'if $otp == "" then {countryCode: $cc, phoneNumber: $p}
     else {countryCode: $cc, phoneNumber: $p, otp: $otp} end'
}

request_response="$(curl -sS -X POST "$BASE_URL/v2/auth/otp/request" \
  -H 'Content-Type: application/json' -d "$(login_body)")" \
  || { echo "FAIL OTP request: auth-service not reachable at $BASE_URL"; exit 1; }

otp="$(jq -r '.data.otp // empty' <<<"$request_response")"
if [ -z "$otp" ]; then
  echo "FAIL OTP request returned no OTP (is auth-service in development mode?)"
  jq -c '{code, status, message}' <<<"$request_response" 2>/dev/null
  exit 1
fi
echo "PASS OTP requested"

verify_response="$(curl -sS -X POST "$BASE_URL/v2/auth/otp/verify" \
  -H 'Content-Type: application/json' -d "$(login_body "$otp")")" \
  || { echo "FAIL OTP verify: request failed"; exit 1; }

access_token="$(jq -r '.data.accessToken // empty' <<<"$verify_response")"
if [ -z "$access_token" ]; then
  echo "FAIL OTP verify returned no accessToken (is PHONE a registered user?)"
  jq -c '{code, status, message}' <<<"$verify_response" 2>/dev/null
  exit 1
fi
echo "PASS logged in, access token received"
echo

AUTH_TOKEN="$access_token" exec "$SCRIPT_DIR/test-auth-user-me.sh" "$BASE_URL"
