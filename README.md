# HelloMentor API documentation

OpenAPI (Swagger) specs and Postman collections for the HelloMentor backend services.
Generated from `HelloMentor/hm` (`origin/development`); `STATE.json` records the last synced commit.

| Folder | Contents |
| --- | --- |
| `openapi/<service>.yaml` | OpenAPI 3.0.3 spec, one per service |
| `postman/<service>.postman_collection.json` | Postman v2.1 collection, one per service |
| `postman/hm-local.postman_environment.json` | Local environment: services on their own ports (gateway 9013, auth 8005, medical 8011, resource 8012, notification 8010, payment 3002) |
| `postman/hm-dev.postman_environment.json` | Dev environment: through the gateway at `api.dev.hellomentor.in` |
| `CHANGELOG.md` | API changes per sync, each citing the source commit |

## Using it
- **Swagger UI:** `npx @redocly/cli preview-docs openapi/medical-service.yaml`, or import into editor.swagger.io.
- **Postman:** Import the collection and the environment, pick `HelloMentor Local` or `HelloMentor Dev`, then run auth-service → `login` (set the collection variable `phoneNumber` first). It saves `accessToken` to the environment, and every collection uses it. Each collection maps its own `baseUrl` to `authServiceUrl`, `medicalServiceUrl` or `resourceServiceUrl`, so do not set `baseUrl` in an environment (it would override both).

All responses use the envelope `{ success, code, status, message, data, errors }`.
Authenticated routes take `Authorization: Bearer <token>`.

## Test scripts

All need `curl` and `jq` and a running auth-service (default `http://localhost:8005`).

| Script | Use |
|---|---|
| `scripts/test-auth-user-me.sh` | `AUTH_TOKEN=<token> scripts/test-auth-user-me.sh [base-url]`. Contract checks for `GET /v2/users/me/personal-info` and `/preferences`. |
| `scripts/test-auth-user-me-with-login.sh` | `PHONE=<registered number> scripts/test-auth-user-me-with-login.sh [base-url]`. Logs in with OTP (development only, where the OTP request returns the OTP), then runs the checks above. `COUNTRY_CODE` defaults to `+91`. |
| `scripts/test-medical-profile-me.sh` | `PHONE=<registered number> scripts/test-medical-profile-me.sh` (logs in with OTP; `AUTH_URL` / `MEDICAL_URL` override the URLs). Contract checks for medical-service `GET /profile/me` (200 envelope, `personalInfo` / `preferences` / `onboarding`, error cases). Needs medical-service (default `http://localhost:8011`) and auth-service running; see the script header for usage. |
| `scripts/test-medical-profile-me-env-modes.sh` | `PHONE=<registered number> scripts/test-medical-profile-me-env-modes.sh`. Restarts medical-service via PM2 with `AUTH_SERVICE_URL` loaded and unset, and runs the `/profile/me` checks in each mode. No env file is edited. |
