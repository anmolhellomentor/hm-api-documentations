# Needs review

Open questions where the code did not fully determine a request or response shape.

## medical-service (baseline @ 81aac72)

### Postman IDs
- [ ] `DELETE /study-plan/schedules/:scheduleId` (postman/medical-service.postman_collection.json) got
  `_postman_id` = UUIDv5(collection `_postman_id`, "DELETE /study-plan/schedules/:scheduleId"). I couldn't
  reproduce the scheme behind the existing IDs. If a generator script exists, regenerate with it, or
  confirm this scheme for future routes.

### Pre-release
- [ ] `GET /profile/me` is documented from 98fe238 on `feat/users-me-get`, pending merge to development.
  When the next sync sees it on origin/development, confirm the merged code still matches and update
  the CHANGELOG range if the hash changes (squash/rebase). `_postman_id` uses the same UUIDv5 scheme as above.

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
