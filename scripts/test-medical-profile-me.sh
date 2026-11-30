#!/usr/bin/env bash
# Contract test for medical-service GET /profile/me (onboarding + auth-service personal-info + preferences).
# Logs in through the auth-service v2 OTP flow, then checks the merged response.
# The login only works when auth-service runs with NODE_ENV=development, because only then does
# POST /v2/auth/otp/request return the OTP in data.otp.
#
# Usage:
#   PHONE=<registered 10-digit number> scripts/test-medical-profile-me.sh
#   COUNTRY_CODE=+91 (default)
#   AUTH_URL=http://localhost:8005 (default)    MEDICAL_URL=http://localhost:8011 (default)
#   Through the gateway: AUTH_URL=http://localhost:9013/auth-service MEDICAL_URL=http://localhost:9013/medical
set -uo pipefail

AUTH_URL="${AUTH_URL:-http://localhost:8005}"
AUTH_URL="${AUTH_URL%/}"
MEDICAL_URL="${MEDICAL_URL:-http://localhost:8011}"
MEDICAL_URL="${MEDICAL_URL%/}"
COUNTRY_CODE="${COUNTRY_CODE:-+91}"
PHONE="${PHONE:-}"
PROFILE_PATH="/profile/me"

[ -n "$PHONE" ] || { echo "FAIL set PHONE to a registered user's phone number"; exit 2; }
for bin in curl jq; do
  command -v "$bin" >/dev/null || { echo "FAIL missing dependency: $bin"; exit 2; }
done

pass=0
fail=0
tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT

check() {
  local label="$1" filter="$2" value_path="${3:-}" shown=""
  if [ -n "$value_path" ]; then
    shown=" -> $(jq -c "$value_path" "$tmp" 2>/dev/null)"
  fi
  if jq -e "$filter" "$tmp" >/dev/null 2>&1; then
    echo "PASS $label$shown"; pass=$((pass + 1))
  else
    echo "FAIL $label$shown"; fail=$((fail + 1))
  fi
}

expect_status() {
  local label="$1" want="$2"
  if [ "$http_status" = "$want" ]; then
    echo "PASS $label: HTTP $want"; pass=$((pass + 1))
  else
    echo "FAIL $label: HTTP $http_status (expected $want)"; fail=$((fail + 1))
  fi
}

login_body() {
  jq -n --arg cc "$COUNTRY_CODE" --arg p "$PHONE" --arg otp "${1:-}" \
    'if $otp == "" then {countryCode: $cc, phoneNumber: $p}
     else {countryCode: $cc, phoneNumber: $p, otp: $otp} end'
}

# --- Login: request OTP, read it from the response, verify it ---
request_response="$(curl -sS --max-time 15 -X POST "$AUTH_URL/v2/auth/otp/request" \
  -H 'Content-Type: application/json' -d "$(login_body)")" \
  || { echo "FAIL OTP request: auth-service not reachable at $AUTH_URL"; exit 1; }

otp="$(jq -r '.data.otp // empty' <<<"$request_response" 2>/dev/null)"
if [ -z "$otp" ]; then
  echo "FAIL OTP request returned no OTP (is auth-service in development mode?)"
  jq -c '{code, status, message}' <<<"$request_response" 2>/dev/null
  exit 1
fi
echo "PASS OTP requested"

verify_response="$(curl -sS --max-time 15 -X POST "$AUTH_URL/v2/auth/otp/verify" \
  -H 'Content-Type: application/json' -d "$(login_body "$otp")")" \
  || { echo "FAIL OTP verify: request failed"; exit 1; }

AUTH_TOKEN="$(jq -r '.data.accessToken // empty' <<<"$verify_response" 2>/dev/null)"
if [ -z "$AUTH_TOKEN" ]; then
  echo "FAIL OTP verify returned no accessToken (is PHONE a registered user?)"
  jq -c '{code, status, message}' <<<"$verify_response" 2>/dev/null
  exit 1
fi
echo "PASS logged in, access token received"
echo

# request <mode: valid|none|invalid>; sets $http_status, body in $tmp
request() {
  local mode="$1"
  local -a args=(-sS -o "$tmp" -w '%{http_code}' --max-time 20)
  case "$mode" in
    valid) args+=(-K -) ;;
    invalid) args+=(-H 'Authorization: Bearer invalid.token.value') ;;
  esac
  if [ "$mode" = valid ]; then
    # Header goes through stdin config so the token never appears in the process list.
    http_status="$(printf 'header = "Authorization: Bearer %s"\n' "$AUTH_TOKEN" \
      | curl "${args[@]}" "$MEDICAL_URL$PROFILE_PATH")" || http_status=000
  else
    http_status="$(curl "${args[@]}" "$MEDICAL_URL$PROFILE_PATH")" || http_status=000
  fi
  jq -e . "$tmp" >/dev/null 2>&1 || echo 'null' >"$tmp"
}

# --- Error cases ---
request none
expect_status "no token" 401
check "no token: UNAUTHORIZED envelope" \
  '.success == false and .code == 401 and .status == "UNAUTHORIZED" and .data == null'

request invalid
expect_status "invalid token" 401
check "invalid token: error envelope" '.success == false and .code == 401 and .data == null' '.status'

# --- Happy path ---
request valid
expect_status "valid token" 200
check "envelope" \
  '.success == true and .code == 200 and .status == "OK"
   and .message == "Profile fetched successfully" and .errors == []'
check "data has personalInfo, preferences, onboarding" \
  '.data | has("personalInfo") and has("preferences") and has("onboarding")'

check "personalInfo shape" \
  '.data.personalInfo | (.firstName | type) == "string" and (.email | type) == "string"
   and (.lastName == null or (.lastName | type) == "string")
   and (.gender == null or (.gender | IN("Male", "Female", "Transgender")))' \
  '.data.personalInfo'

check "preferences shape" \
  '.data.preferences | (.programLevel == null or (.programLevel | IN("UG", "PG")))
   and (.targetExams | type) == "array"
   and (.location == null or ((.location.city | type) == "string"))' \
  '.data.preferences'

check "onboarding is null or a full row" \
  '.data.onboarding == null or (.data.onboarding
   | (.userId | type) == "string" and (.appearingNeetYear | type) == "number"
     and (.stateName | type) == "string" and (.categoryName | type) == "string"
     and (.stateCategoryIds | type) == "array" and (.stateCategoryNames | type) == "array"
     and (.isPwd | type) == "boolean")' \
  '.data.onboarding | if . == null then null else {stateName, categoryName, appearingNeetYear} end'

check "data has the plan-onboarding sections" \
  '.data | has("aboutStudent") and has("guardian") and has("address")
   and has("education") and has("neetDetails") and has("counselling")'

check "aboutStudent is null or valid" \
  '.data.aboutStudent == null or (.data.aboutStudent
   | (.dateOfBirth | test("^\\d{4}-\\d{2}-\\d{2}$")) and (.nationality | IN("INDIAN", "NRI", "OCI")))' \
  '.data.aboutStudent | if . == null then null else {nationality} end'

check "guardian is null or valid" \
  '.data.guardian == null or (.data.guardian
   | (.name | type) == "string" and (.countryCode | type) == "string"
     and (.phoneNumber | type) == "string" and (.email | type) == "string")' \
  '.data.guardian | if . == null then null else keys end'

check "address is null or valid (with stateName)" \
  '.data.address == null or (.data.address
   | (.houseNumber | type) == "string" and (.area | type) == "string"
     and (.stateId | type) == "string" and (.stateName | type) == "string"
     and (.city | type) == "string" and (.pincode | test("^\\d{6}$"))
     and (.landmark == null or (.landmark | type) == "string"))' \
  '.data.address | if . == null then null else {stateName, city} end'

check "education is null or valid" \
  '.data.education == null or (.data.education
   | (.qualification | type) == "string" and (.institutionName | type) == "string"
     and (.twelfthPassingYear == null or (.twelfthPassingYear | type) == "number")
     and (.twelfthBoard == null or (.twelfthBoard | type) == "string"))' \
  '.data.education | if . == null then null else {qualification, twelfthPassingYear} end'

check "neetDetails is null or valid" \
  '.data.neetDetails == null or (.data.neetDetails
   | (.candidateType | IN("FRESHER", "REPEATER"))
     and (.preparationMethod | IN("COACHING_INSTITUTE", "SELF_STUDY"))
     and (.allIndiaRank == null or (.allIndiaRank | type) == "number")
     and (.actualScore == null or (.actualScore | type) == "number"))' \
  '.data.neetDetails | if . == null then null else {candidateType, preparationMethod} end'

check "counselling is null or valid" \
  '.data.counselling == null or (.data.counselling
   | (.preferredCourses | type) == "array"
     and all(.preferredCourses[]; IN("MBBS", "BDS", "AYUSH"))
     and (.stateQuotaCategoryName == null or (.stateQuotaCategoryName | type) == "string")
     and (.universityZone == null or (.universityZone | type) == "string")
     and (.isPwd == null or (.isPwd | type) == "boolean"))' \
  '.data.counselling | if . == null then null else {preferredCourses, isPwd} end'

echo
echo "Result: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
