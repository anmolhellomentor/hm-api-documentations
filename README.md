# HelloMentor API documentation

OpenAPI (Swagger) specs and Postman collections for the HelloMentor backend services.
Generated from `HelloMentor/hm` (`origin/development`); `STATE.json` records the last synced commit.

| Folder | Contents |
| --- | --- |
| `openapi/<service>.yaml` | OpenAPI 3.0.3 spec, one per service |
| `postman/<service>.postman_collection.json` | Postman v2.1 collection, one per service |
| `postman/hm.postman_environment.json` | Environment: set `baseUrl` and `accessToken` |
| `CHANGELOG.md` | API changes per sync, each citing the source commit |

## Using it
- **Swagger UI:** `npx @redocly/cli preview-docs openapi/medical-service.yaml`, or import into editor.swagger.io.
- **Postman:** Import the collection and the environment, then fill in `baseUrl` and `accessToken`.

All responses use the envelope `{ success, code, status, message, data, errors }`.
Authenticated routes take `Authorization: Bearer <token>`.

## Test scripts

Both need `curl` and `jq` and a running auth-service (default `http://localhost:8005`).

| Script | Use |
|---|---|
| `scripts/test-auth-user-me.sh` | `AUTH_TOKEN=<token> scripts/test-auth-user-me.sh [base-url]`. Contract checks for `GET /v2/users/me/personal-info` and `/preferences`. |
| `scripts/test-auth-user-me-with-login.sh` | `PHONE=<registered number> scripts/test-auth-user-me-with-login.sh [base-url]`. Logs in with OTP (development only, where the OTP request returns the OTP), then runs the checks above. `COUNTRY_CODE` defaults to `+91`. |
