#!/usr/bin/env bash
# Contract tests for auth-service GET /v2/users/me/personal-info and /v2/users/me/preferences.
# Mirrors the pm.test assertions in postman/auth-service.postman_collection.json (curl + jq).
#
# Usage:
#   AUTH_TOKEN=<access token> scripts/test-auth-user-me.sh [base-url]
#   BASE_URL=http://localhost:8005 AUTH_TOKEN=... scripts/test-auth-user-me.sh
# Without AUTH_TOKEN only the 401 checks run (the 200 checks are reported as SKIP and fail the run).
set -uo pipefail

BASE_URL="${1:-${BASE_URL:-http://localhost:8005}}"
BASE_URL="${BASE_URL%/}"
AUTH_TOKEN="${AUTH_TOKEN:-}"

for bin in curl jq; do
  command -v "$bin" >/dev/null || { echo "FAIL missing dependency: $bin"; exit 2; }
done

pass=0
fail=0
tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT

# check <label> <filter> [value-path]: with a value path, the actual value is shown after the label.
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

# request <path> <mode: valid|none|invalid>; sets $http_status, body in $tmp
request() {
  local path="$1" mode="$2"
  local -a args=(-sS -o "$tmp" -w '%{http_code}' --max-time 15)
  case "$mode" in
    valid) args+=(-K -) ;;
    invalid) args+=(-H 'Authorization: Bearer invalid.token.value') ;;
  esac
  if [ "$mode" = valid ]; then
    # Header is passed via stdin config so the token never appears in the process list.
    http_status="$(printf 'header = "Authorization: Bearer %s"\n' "$AUTH_TOKEN" | curl "${args[@]}" "$BASE_URL$path")" || http_status=000
  else
    http_status="$(curl "${args[@]}" "$BASE_URL$path")" || http_status=000
  fi
  jq -e . "$tmp" >/dev/null 2>&1 || echo 'null' >"$tmp"
}

expect_status() {
  local label="$1" want="$2"
  if [ "$http_status" = "$want" ]; then
    echo "PASS $label: HTTP $want"; pass=$((pass + 1))
  else
    echo "FAIL $label: HTTP $http_status (expected $want)"; fail=$((fail + 1))
  fi
}

ok_envelope() {
  local label="$1" message="$2"
  check "$label: envelope" \
    ".success == true and .code == 200 and .status == \"OK\" and .message == \"$message\"
     and .errors == [] and (.data | type) == \"object\""
}

error_cases() {
  local path="$1" label="$2"
  request "$path" none
  expect_status "$label no token" 401
  check "$label no token: UNAUTHORIZED envelope" \
    '.success == false and .code == 401 and .status == "UNAUTHORIZED"
     and .message == "No token provided" and .data == null and (.errors | length) == 1'

  request "$path" invalid
  expect_status "$label invalid token" 401
  check "$label invalid token: INVALID_TOKEN envelope" \
    '.success == false and .code == 401 and .status == "INVALID_TOKEN"
     and .message == "Invalid or expired token" and .data == null and (.errors | length) == 1'
}

echo "Target: $BASE_URL"

PI=/v2/users/me/personal-info
PR=/v2/users/me/preferences

if [ -n "$AUTH_TOKEN" ]; then
  request "$PI" valid
  expect_status "GET $PI" 200
  ok_envelope "GET $PI" 'Personal information fetched successfully'
  check "GET $PI: firstName string" '(.data.firstName | type) == "string"' '.data.firstName'
  check "GET $PI: lastName string|null" '(.data.lastName | type) as $t | $t == "string" or $t == "null"' '.data.lastName'
  check "GET $PI: email string" '(.data.email | type) == "string"' '.data.email'
  check "GET $PI: gender enum|null" '.data | has("gender") and (.gender | IN(null, "Male", "Female", "Transgender"))' '.data.gender'

  request "$PR" valid
  expect_status "GET $PR" 200
  ok_envelope "GET $PR" 'User preferences fetched successfully'
  check "GET $PR: programLevel enum|null" '.data | has("programLevel") and (.programLevel | IN(null, "UG", "PG"))' '.data.programLevel'
  check "GET $PR: targetExams string[]" '(.data.targetExams | type) == "array" and all(.data.targetExams[]; type == "string")' '.data.targetExams'
  check "GET $PR: location object|null" \
    '.data | has("location") and (.location == null or (
       (.location | type) == "object" and (.location.city | type) == "string"
       and ((.location.state | type) as $t | $t == "string" or $t == "null")
       and ((.location.country | type) as $t | $t == "string" or $t == "null")))' '.data.location'
else
  echo "FAIL AUTH_TOKEN not set: skipped 200 checks for $PI and $PR"
  fail=$((fail + 1))
fi

error_cases "$PI" "GET $PI"
error_cases "$PR" "GET $PR"

echo "Summary: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
