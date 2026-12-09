# Needs review

Open questions where the code did not fully determine a request or response shape.

## resource-service (sync @ 0dda248)

- [ ] (sync @ ebf5db3) `GET /v2/resources/news-updates/{slug}` (`getNewsUpdateController`) and
  schema `NewsUpdateDetail` are documented from the hm working tree but are not on
  `origin/development` (029217fb added only the list route). Keep them until the route lands, or
  say if they should be removed.

- [ ] (sync @ f2b4f49) The upcoming-webinars routes are now in code, but they arrived inside
  f9725723, a commit labelled `medical-portal`. The changelog cites that commit. The esteem-parents
  routes are still not in hm at f2b4f49, so the item below stays open.

- [ ] Admin write routes (`POST /v2/resources/sources`, `/v2/resources`, `/v2/resources/communities`)
  are documented. They are guarded only by a shared `x-admin-key`, which the code calls temporary
  (apps/resource-service/src/middlewares/verify-admin-key.ts:17). They return 503 when the key is
  unset. If they are disabled in production or should stay internal, say so and I'll remove them.
- [ ] `openapi/resource-service.yaml` has uncommitted `/api/v5/webinar/esteem-parents/*` paths (5 ops,
  tag `webinars`), and the collection has a matching folder. These routes are **not** in hm at
  0dda248 (no esteem-parent router in apps/resource-service). They cause the remaining 5 lint errors
  (`security-defined`: no `security` set). I left them untouched. Add `security`, or remove them
  until the routes land.
- [ ] Postman items in the "Webinars · Esteem parents" folder have no `_postman_id`.
- [ ] `POST /v2/resources/communities`: `status` is not set by the code; it comes from the DB
  default (apps/resource-service/src/components/resources-hub/resources-hub.service.ts:186-197).
  The response documents the enum `active|full|expired|revoked` from resources-hub.type.ts:105.

## auth-service (sync @ 739e850): profile

- [ ] `GET /v2/users/me/personal-info` now runs `SELECT * FROM users` (75fab9f3, a commit labelled
  "leader-board phase1"; apps/auth-service/src/components/users/users.services.ts:225-235). The
  response is the raw row with snake_case keys (`first_name`, `phone_number`, `ai_quota`,
  `owner_id`, `prospect_id`, ...) instead of the typed `PersonalInfo` (`firstName`, `lastName`,
  `email`, `gender`). `PATCH /me/personal-info` returns the same row. Documented as-is (`UserRow`).
  This looks unintended: it breaks camelCase clients (medical-service `fetchPersonalInfo`,
  medical-portal) and exposes internal columns. Should the explicit column list be restored?
- [ ] `PATCH /v2/users/me/preferences`: `targetExams.*` has no `.optional()`, but express-validator
  only runs it when array items exist, so it is documented as optional with `targetExams`.

## medical-service (sync @ 70ed34f): book-session cancel / reschedule

- [ ] No migration in 46a43b0..70ed34f adds `booking_id`, `status` and `cancel_reason` to
  `book_sessions` (book-sessions.schema.ts:32-34). Until one runs, `get-sessions`, cancel,
  reschedule and the `createAppointment` insert will fail with 500.
- [ ] Reschedule saves the date part of Zoho's `start_time` (`10-Dec-2026`) straight into the
  `appointment_date` date column (book-session.service.ts, `rescheduleAppointment`, the
  `split(' ')` before the UPDATE). Postgres usually parses that format, but please confirm it does
  under the DB's `DateStyle`.
- [ ] `ZohoAppointmentReturnValue` (the `data` on cancel and reschedule) is a partial schema. Only
  `status`, `message`, `booking_id` and `start_time` are typed (book-session.type.ts:55-62).
- [ ] Cancelled sessions are still returned by `GET /sessions/get-sessions` (no status filter).
  Documented as-is.

## medical-service (sync @ 46a43b0): cutoff-allotments

- [ ] Response shapes for all three routes come from the TS types in cutoff-allotments.type.ts.
  At runtime the service checks only a few keys before passing the upstream payload through
  (cutoff-allotments.service.ts:16-25): `years` and `states` for filter-options, `data` and
  `pagination` for list, `id` for allotment records. Other fields are not checked, so the
  documented schemas are only as reliable as the upstream source.
- [ ] Plan gating reads `subscriptionPlans` from the JWT user (subscription-plan.utils.ts:36).
  A token with no recognised plan counts as `free`. Does auth-service put `subscriptionPlans` in
  the access token? If not, every user is treated as free and gets 403 when they send filters.
- [ ] `POST /cutoff-allotments/list` requires both `degreeTypeId` (uuid[]) and `degreeType`
  (`UG`/`PG`[]) (cutoff-allotments.validations.ts:46, :80). Is the overlap intended?
  `rankRange`/`feeRange` values allow a minimum of `-2` (validations.ts:39). What does a negative
  value mean? It looks like an upstream sentinel.

## medical-service (sync @ 833e179): leaderboard

- [ ] The `leaderboard` module (mounted at `/leaderboard` after `verifyAccessToken`, app.ts:171)
  was never documented. The baseline and later syncs missed it. Only the new
  `GET /leaderboard/events` is in the spec now. The other routes in leaderboard.routes.ts (get
  leaderboard, preferences, friend requests send/respond, remove friend, notifications list/read)
  need a module baseline. Should I run one?
- [ ] `GET /leaderboard/events` needs a bearer header. Browser `EventSource` can't send one, so
  clients must use a fetch-based SSE reader. Check how `useLeaderboardEvents.ts` in medical-portal
  authenticates, and check that the gateway/ALB doesn't buffer the stream.
- [ ] `LeaderboardSseEvent` is only described in the text, not referenced by the
  `text/event-stream` schema, so lint warns `no-unused-components`.

## medical-service (sync @ 7361f64): book-session

- [ ] (sync @ abd7c70) `GET /sessions/get-sessions` is now filtered by `user_id` (596ea4d), so the
  "returns every student's booking" item is resolved. Rows saved before 596ea4d have
  `user_id = NULL` (`userId: uuid('user_id')` is nullable, book-sessions.schema.ts:19) and no
  migration in the range backfills them, so they are no longer returned to anyone. Is a backfill
  planned? Also, the `user_id` column and index need a migration; I found none between 7361f64 and
  abd7c70.
- [ ] `POST /sessions/zoho-book-session` sends **no response** (the request hangs) when Leads answers 200
  with no rows and Accounts doesn't answer 204 (book-session.service.ts:303, :349;
  book-session.controller.ts:52). The code says this copies the old flow. Documented as a caveat.
- [ ] Partial schemas, because the code passes Zoho responses through untyped:
  `POST /sessions/createAppointment` `data` is the raw Zoho Bookings response
  (book-session.service.ts:450-454), and `GET /sessions/fetchAvailableSlots` `data.availableSlots` is
  Zoho's `returnvalue` (book-session.service.ts:373-377, typed `unknown`). `selected_date` format is
  not validated; it goes straight to Zoho.

## medical-service (sync @ dfb9199)

- [ ] `POST /speedlabs/session`: errors raised by the auth-service client (`fetchPersonalInfo`,
  `fetchUserPreferences` in apps/medical-service/src/components/profile/auth-service.client.ts) are not
  listed individually; only 500 is documented for them. Also, speedlabs.controller.ts:13 has a leftover
  `console.log('user', user)` that logs the JWT user payload.

## medical-service (baseline @ 81aac72)

### Not documented, please confirm
- [ ] `POST /predict-rank-score/upload` (apps/medical-service/src/components/predictor-rank-score/predictor-rank-score.routes.ts:24): left out as rank/score data loader (Excel seed upload), unauthenticated.
- [ ] `DELETE /predict-rank-score` (apps/medical-service/src/components/predictor-rank-score/predictor-rank-score.routes.ts:50): left out as rank/score data deletion by year, unauthenticated.
- [ ] `GET /images` (apps/medical-service/src/components/images/images.routes.ts:10): left out as debug "route is working" probe.
- [ ] `GET /resources/seeders` (apps/medical-service/src/components/resources/resources.routes.ts:10): left out as seed data endpoint.
- [ ] `DELETE /plan-onboarding/test/{userId}` (apps/medical-service/src/components/plan-onboarding/plan-onboarding.router.ts:46): left out as test reset endpoint.
- [ ] `POST /college-seat-predictor/test` (apps/medical-service/src/components/college-seat-predictor/college-seat-predictor.router.ts:24): left out as test endpoint.
- [ ] `POST /predict-rank-score/upload` and `DELETE /predict-rank-score` are mounted before `verifyAccessToken` and `authorizeRankPredictor` is commented out, so anyone can upload or delete rank data. Is that intended? (apps/medical-service/src/app.ts, predictor-rank-score.routes.ts)

### Partial response or request schemas
- [ ] `GET /questions` (apps/medical-service/src/components/questions/questions.controllers.ts:48): Response `data` contains untyped (`any`) values (`questions`); schema is partial.
- [ ] `GET /questions/search` (apps/medical-service/src/components/questions/questions.controllers.ts:192): Response `data` contains untyped (`any`) values (`question`); schema is partial.
- [ ] `GET /questions/{id}` (apps/medical-service/src/components/questions/questions.controllers.ts:82): Response `data` contains untyped (`any`) values (`question`); schema is partial.
- [ ] `PUT /mock-tests/{id}` (apps/medical-service/src/components/mock-tests/mock-tests.controllers.ts:186): Body fields read without a validator: `totalQuestions`, `durationMinutes`; types taken from the controller and may be loose.
- [ ] `GET /mock-tests-live/history` (apps/medical-service/src/components/mock-test-engine/mock-test-engine.controllers.ts:249): Response `data` contains untyped (`any`) values (`result`); schema is partial.
- [ ] `GET /mock-tests-live/mock-test-tracker` (apps/medical-service/src/components/mock-test-engine/mock-test-engine.controllers.ts:416): Response `data` contains untyped (`any`) values (`result`); schema is partial.
- [ ] `GET /mock-tests-live/attempts/details/{attemptId}` (apps/medical-service/src/components/mock-test-engine/mock-test-engine.controllers.ts:281): Response `data` contains untyped (`any`) values (`result`); schema is partial.
- [ ] `GET /mock-tests-live/attempts/review/{attemptId}` (apps/medical-service/src/components/mock-test-engine/mock-test-engine.controllers.ts:310): Response `data` contains untyped (`any`) values (`result`); schema is partial.
- [ ] `GET /mock-tests-live/analysis` (apps/medical-service/src/components/mock-test-engine/mock-test-engine.controllers.ts:345): Response `data` contains untyped (`any`) values (`result`); schema is partial.
- [ ] `GET /mock-tests-live/mark-analysis` (apps/medical-service/src/components/mock-test-engine/mock-test-engine.controllers.ts:488): Response `data` contains untyped (`any`) values (`data`); schema is partial.
- [ ] `GET /mock-tests-live/{id}` (apps/medical-service/src/components/mock-test-engine/mock-test-engine.controllers.ts:82): Response `data` contains untyped (`any`) values (`mockTest`); schema is partial.
- [ ] `PATCH /mock-tests-live/attempts/{attemptId}/questions/{questionId}` (apps/medical-service/src/components/mock-test-engine/mock-test-engine.controllers.ts:143): Body fields read without a validator: `isMarkedForReview`, `timeTakenSeconds`; types taken from the controller and may be loose.
- [ ] `GET /chapter-progress` (apps/medical-service/src/components/user-chapter-progress/user-chapter-progress.controller.ts:22): Response `data` contains untyped (`any`) values (`data`); schema is partial. The shape is built by a raw SQL `json_build_object` in `user-chapter-progress.service.ts:~100-140`. As of ce0be88, each chapter also includes `completedAt` and `lastStudiedAt` (the latest topic `completed_at`/`last_revised_at`). A TS type for this result would let the full schema be documented.
- [ ] `POST /chapter-progress/{chapterId}` (apps/medical-service/src/components/user-chapter-progress/user-chapter-progress.controller.ts:65): Body fields read without a validator: `revisionCount`, `completedStages`, `isFavorite`; types taken from the controller and may be loose.
- [ ] `GET /topic-progress` (apps/medical-service/src/components/user-topic-progress/user-topic-progress.controller.ts:23): Response `data` contains untyped (`any`) values (`data`); schema is partial.
- [ ] `PATCH /topic-progress` (apps/medical-service/src/components/user-topic-progress/user-topic-progress.controller.ts:94): Body fields read without a validator: `topics`; types taken from the controller and may be loose.
- [ ] `POST /chapter-notes/{chapterId}/notes` (apps/medical-service/src/components/chapter-notes/notes.controller.ts:11): Body fields read without a validator: `note`; types taken from the controller and may be loose.
- [ ] `PATCH /chapter-notes/notes/{noteId}` (apps/medical-service/src/components/chapter-notes/notes.controller.ts:62): Body fields read without a validator: `note`; types taken from the controller and may be loose.
- [ ] `POST /flashcard/start` (apps/medical-service/src/components/flashcard-practice/flash-card.controllers.ts:28): Response `data` contains untyped (`any`) values (`result`); schema is partial.
- [ ] `GET /study-plan/sessions` (apps/medical-service/src/components/study-plan/study-plan.validations.ts:193): `query.from` uses a custom validator with no message; rule not documented.
- [ ] `GET /v2-study-plan` (apps/medical-service/src/components/v2-study-plan/v2-studyplan.controller.ts:76): Response `data` contains untyped (`any`) values (`result`); schema is partial.
- [ ] `GET /v2-study-plan/history` (apps/medical-service/src/components/v2-study-plan/v2-studyplan.controller.ts:124): Response `data` contains untyped (`any`) values (`result`); schema is partial.
- [ ] `POST /v2-study-plan` (apps/medical-service/src/components/v2-study-plan/v2-studyplan.controller.ts:24): Response `data` contains untyped (`any`) values (`result`); schema is partial.
- [ ] `PATCH /v2-study-plan` (apps/medical-service/src/components/v2-study-plan/v2-studyplan.controller.ts:49): Response `data` contains untyped (`any`) values (`result`); schema is partial.
- [ ] `POST /resources` (apps/medical-service/src/components/resources/resources.controllers.ts:6): Body fields read without a validator: `title`, `image`, `category`, `link`, `classIds`; types taken from the controller and may be loose.
- [ ] `GET /resources` (apps/medical-service/src/components/resources/resources.controllers.ts:50): Response `data` contains untyped (`any`) values (`result`); schema is partial.
- [ ] `GET /resources/{id}` (apps/medical-service/src/components/resources/resources.controllers.ts:74): Response `data` contains untyped (`any`) values (`result`); schema is partial.
- [ ] `GET /plan-onboarding` (apps/medical-service/src/components/plan-onboarding/plan-onboarding.controller.ts:31): Response `data` contains untyped (`any`) values (`result`); schema is partial.
- [ ] `POST /plan-onboarding/steps/{stepKey}` (apps/medical-service/src/components/plan-onboarding/plan-onboarding.controller.ts:63): Response `data` contains untyped (`any`) values (`result`); schema is partial.
- [ ] `PATCH /plan-onboarding/about-student` (apps/medical-service/src/components/plan-onboarding/plan-onboarding.controller.ts:89): Response `data` contains untyped (`any`) values (`result`); schema is partial.
- [ ] `PATCH /plan-onboarding/guardian` (apps/medical-service/src/components/plan-onboarding/plan-onboarding.controller.ts:89): Response `data` contains untyped (`any`) values (`result`); schema is partial.
- [ ] `PATCH /plan-onboarding/address` (apps/medical-service/src/components/plan-onboarding/plan-onboarding.controller.ts:89): Response `data` contains untyped (`any`) values (`result`); schema is partial.
- [ ] `PATCH /plan-onboarding/education` (apps/medical-service/src/components/plan-onboarding/plan-onboarding.controller.ts:89): Response `data` contains untyped (`any`) values (`result`); schema is partial.
- [ ] `PATCH /plan-onboarding/neet-details` (apps/medical-service/src/components/plan-onboarding/plan-onboarding.controller.ts:89): Response `data` contains untyped (`any`) values (`result`); schema is partial.
- [ ] `PATCH /plan-onboarding/counselling` (apps/medical-service/src/components/plan-onboarding/plan-onboarding.controller.ts:89): Response `data` contains untyped (`any`) values (`result`); schema is partial.
- [ ] `POST /support-tickets/feedback` (apps/medical-service/src/components/support-tickets/support-tickets.validations.ts:55): `body.improvementReason` uses a custom validator with no message; rule not documented.
- [ ] `GET /categories/state` (apps/medical-service/src/components/categories/categories.controllers.ts:18): Response `data` contains untyped (`any`) values (`result`); schema is partial.
- [ ] `GET /categories/state-degree` (apps/medical-service/src/components/categories/categories.controllers.ts:69): Response `data` contains untyped (`any`) values (`result`); schema is partial.
- [ ] `GET /categories/all-india` (apps/medical-service/src/components/categories/categories.controllers.ts:41): Response `data` contains untyped (`any`) values (`result`); schema is partial.
- [ ] `GET /reservation-types` (apps/medical-service/src/components/reservations/reservations.controllers.ts:11): Response `data` contains untyped (`any`) values (`result`); schema is partial.
- [ ] `POST /refer-and-earn/invite` (apps/medical-service/src/components/refer_and_earn/refer_and_earn.controllers.ts:60): Response `data` contains untyped (`any`) values (`data`); schema is partial.

### Behaviour worth a look
- [ ] Several create handlers send HTTP 200 with `code: 201` in the body (e.g. `POST /chapters`, `POST /my-schedules/add-new-event`). The spec documents the real HTTP status and notes the mismatch on each operation.
- [ ] `/colleges-seats`, `/categories/*` and `/reservation-types` responses do not use the standard envelope; their actual bodies are documented as-is.
- [ ] `/v2-study-plan` is mounted twice in app.ts (harmless, documented once).

## auth-service (sync @ 739e850): auth, otp, location

- [ ] OTP max attempts: `isOtpValid` throws `MAX_ATTEMPT_REACHED`
  (apps/auth-service/src/components/otp/otp-service.ts:182) but both controllers check
  `OTP_MAX_ATTEMPTS_EXCEEDED` (otp-controller.ts:366, :451). So the documented 403 never fires:
  `/verify` returns HTTP 200 `{ success: false, code: 500 }`, `/raw-verify` returns 500.
- [ ] `/v2/auth/otp/request` and `/verify` fallback errors use `res.json(...)` without a status,
  so HTTP is 200 with `code: 500` in the body. Success bodies also deviate from the envelope
  (`errors: null`; `/verify` login success has no `status`/`message`/`errors`).
- [ ] `/v2/auth/refresh`: a bad refresh JWT gives 401 `INVALID_REGISTRATION_TOKEN` (shared
  `verifyJWTToken`, helpers/jwt-helpers.ts:31), and reused/expired/invalid token families throw
  plain `Error`s (services/token-service-v2.ts:173-203) which the error handler turns into 500.
  Documented as-is.
- [ ] `user` object in register/refresh/verify responses is documented as a free-form object;
  exact columns come from auth-helper.ts (`registerUser` returning(), `findUserByPhoneNumber`,
  `findUserWithDetailsByPhoneNumber`). Confirm whether to pin a schema.
- [ ] Register: `INVALID_DOMAIN` / `INVALID_DEGREE_TYPE` / `INVALID_PLAN` are 401 in
  components/auth/auth.errors.ts; probably meant to be 400. `image` is validated but unused.
- [ ] OTP request message typo "OTP sent successfullyd" (otp-controller.ts) is documented verbatim.
- [ ] `medium` query on `/v2/auth/otp/request` is not validated; documented enum `sms|whatsapp`.
