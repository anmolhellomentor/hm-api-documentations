# Changelog

Each entry cites the HelloMentor/hm commit that changed the API.

## 2026-12-03 · planned · a707a68 (feat/resources-hub-backend)
### resource-service
New spec `openapi/resource-service.yaml` and collection `postman/resource-service.postman_collection.json`.
All routes are **planned, not in code yet** (`x-status: planned`), from the Resources Hub backend plan §12
and the v1 schema (a707a68 feat: resources-hub resource-service add v1 tables for hub data).
Admin auth for POST routes is TBD.
- Added (planned) `POST /v2/resources/sources` (A1)
- Added (planned) `POST /v2/resources` (A2)
- Added (planned) `POST /v2/resources/communities` (A3)
- Added (planned) `POST /v2/resources/{id}/save` (A4)
- Added (planned) `GET /v2/resources/home` (B1)
- Added (planned) `GET /v2/resources` (B2)
- Added (planned) `GET /v2/resources/saved` (B3)
- Added (planned) `GET /v2/resources/communities` (B4)
- Added (planned) `DELETE /v2/resources/{id}/save` (C1)

## 2026-11-30 · 7c03602..644f454
- No API changes. The only commit in range that touches tracked paths changes frontend UI only
  (f2d00c0 fix(v2-ui-kit): align radio dropdown menu with design system).

## 2026-11-30 · 7c03602..98fe238 (feat/users-me-get, pre-merge)
### medical-service
Source is 98fe238 on `feat/users-me-get`, not yet on origin/development. `STATE.json` is not advanced;
the next sync will pick the route up once it is merged.
- Added `GET /profile/me` (98fe238 feat: profile medical-service add merged profile endpoint): merges
  auth-service personal info and preferences with the onboarding record and the plan-onboarding
  sections `aboutStudent`, `guardian`, `address`, `education`, `neetDetails`, `counselling` (each null
  until that step is saved). Errors 401 `UNAUTHORIZED`/`INVALID_TOKEN`, 404 `USER_NOT_FOUND`, 502
  `AUTH_SERVICE_UNAVAILABLE`, 500. New schemas `MergedProfile`, `OnboardFormDetails`,
  `ProfileAboutStudent`, `ProfileGuardian`, `ProfileAddress`, `ProfileEducation`, `ProfileNeetDetails`,
  `ProfileCounselling`.
- Added Postman request `profile` → `GET /profile/me` with contract tests
- Added `scripts/test-medical-profile-me.sh` and `scripts/test-medical-profile-me-env-modes.sh`

## 2026-11-27 · c4a8a3d..7c03602
### medical-service
- Added `DELETE /study-plan/schedules/{scheduleId}` (fe35765 feat: added delete function to study plan)

## 2026-11-25 · 22346e8..c4a8a3d
### auth-service
The two routes documented pre-release (entry below) are now on origin/development. The spec was
re-checked against the committed code with no shape changes. Version and source now point to the commit.
- Added `GET /v2/users/me/personal-info` (fa7782f feat: users auth-service add get personal-info
  and preferences endpoints)
- Added `GET /v2/users/me/preferences` (fa7782f feat: users auth-service add get personal-info
  and preferences endpoints)

## 2026-11-25 · 4c6600c..uncommitted (pre-release)
### auth-service
New partial spec `openapi/auth-service.yaml` and collection `postman/auth-service.postman_collection.json`
(only these routes; no auth-service baseline yet). Source is uncommitted work in
`apps/auth-service/src/components/users/users.routes.ts` on top of 4c6600c; replace the hash on commit.
- Added `GET /v2/users/me/personal-info` (uncommitted, on top of 4c6600c)
- Added `GET /v2/users/me/preferences` (uncommitted, on top of 4c6600c)
- Added Postman test scripts (200 contract, 401 UNAUTHORIZED, 401 INVALID_TOKEN) and
  `scripts/test-auth-user-me.sh` (curl + jq runner with the same checks)
- Added `scripts/test-auth-user-me-with-login.sh`: logs in via `POST /v2/auth/otp/request` +
  `/v2/auth/otp/verify` (dev returns the OTP) and runs the checks with the issued token

## 2026-11-24 · 25e8872..22346e8
### medical-service
- Changed `GET /chapter-progress`: each chapter in `data` now also returns `completedAt` and
  `lastStudiedAt` (ce0be88 feat: chapter modal and chapters tab filter update). No spec diff,
  because `data` items are still modelled as untyped objects (see NEEDS_REVIEW).

## 2026-11-24 · 38d638f..25e8872
No API changes. Only service-side commit was a non-functional redeploy marker in
`apps/payment-service/src/main.ts` (4c6600c chore: deploy payment-service force redeploy).

## 2026-11-24 · baseline..81aac72
### medical-service
Baseline: full rebuild of `openapi/medical-service.yaml` and `postman/medical-service.postman_collection.json` from `81aac72`. Each line cites the latest commit touching that module.
- Added `GET /predict-rank-score/rank` (33428e1 fix: remove auth middleware functions)
- Added `GET /predict-rank-score/score` (33428e1 fix: remove auth middleware functions)
- Added `GET /providers` (d4570c9 feat: add providers, classes, subjects and topics crud)
- Added `GET /providers/{id}` (d4570c9 feat: add providers, classes, subjects and topics crud)
- Added `POST /providers` (d4570c9 feat: add providers, classes, subjects and topics crud)
- Added `PUT /providers/{id}` (d4570c9 feat: add providers, classes, subjects and topics crud)
- Added `DELETE /providers/{id}` (d4570c9 feat: add providers, classes, subjects and topics crud)
- Added `GET /classes` (d4570c9 feat: add providers, classes, subjects and topics crud)
- Added `GET /classes/{id}` (d4570c9 feat: add providers, classes, subjects and topics crud)
- Added `POST /classes` (d4570c9 feat: add providers, classes, subjects and topics crud)
- Added `PUT /classes/{id}` (d4570c9 feat: add providers, classes, subjects and topics crud)
- Added `DELETE /classes/{id}` (d4570c9 feat: add providers, classes, subjects and topics crud)
- Added `GET /subjects` (9c30a02 fix: filter subjects by classId)
- Added `GET /subjects/{subjectId}` (9c30a02 fix: filter subjects by classId)
- Added `POST /subjects` (9c30a02 fix: filter subjects by classId)
- Added `PUT /subjects/{subjectId}` (9c30a02 fix: filter subjects by classId)
- Added `DELETE /subjects/{subjectId}` (9c30a02 fix: filter subjects by classId)
- Added `GET /chapters` (0f5562a feat: merge mock test changes with questions)
- Added `POST /chapters` (0f5562a feat: merge mock test changes with questions)
- Added `GET /chapters/{id}` (0f5562a feat: merge mock test changes with questions)
- Added `PUT /chapters/{id}` (0f5562a feat: merge mock test changes with questions)
- Added `DELETE /chapters/{id}` (0f5562a feat: merge mock test changes with questions)
- Added `GET /topics` (94f7962 fix: add chapter validation)
- Added `GET /topics/{id}` (94f7962 fix: add chapter validation)
- Added `POST /topics` (94f7962 fix: add chapter validation)
- Added `PUT /topics/{id}` (94f7962 fix: add chapter validation)
- Added `DELETE /topics/{id}` (94f7962 fix: add chapter validation)
- Added `GET /questions` (383cb1c feat: add queation count and year)
- Added `GET /questions/search` (383cb1c feat: add queation count and year)
- Added `GET /questions/{id}` (383cb1c feat: add queation count and year)
- Added `POST /questions` (383cb1c feat: add queation count and year)
- Added `PUT /questions/{id}` (383cb1c feat: add queation count and year)
- Added `DELETE /questions/{id}` (383cb1c feat: add queation count and year)
- Added `GET /options` (98c0753 feat: enhance option validation to require either text or image)
- Added `GET /options/{id}` (98c0753 feat: enhance option validation to require either text or image)
- Added `POST /options` (98c0753 feat: enhance option validation to require either text or image)
- Added `PUT /options/{id}` (98c0753 feat: enhance option validation to require either text or image)
- Added `DELETE /options/{id}` (98c0753 feat: enhance option validation to require either text or image)
- Added `POST /images/upload` (a77a33b feat: add route to upload image to s3)
- Added `GET /mock-tests` (36fa7e2 feat: added mocktest-phase2)
- Added `GET /mock-tests/{id}` (36fa7e2 feat: added mocktest-phase2)
- Added `POST /mock-tests` (36fa7e2 feat: added mocktest-phase2)
- Added `PUT /mock-tests/{id}` (36fa7e2 feat: added mocktest-phase2)
- Added `DELETE /mock-tests/{id}` (36fa7e2 feat: added mocktest-phase2)
- Added `GET /mock-tests-live/active-attempt` (3ba6dc1 refactor(medical-service): sync mock test errors through error notebook service)
- Added `GET /mock-tests-live/history` (3ba6dc1 refactor(medical-service): sync mock test errors through error notebook service)
- Added `GET /mock-tests-live/mock-test-tracker` (3ba6dc1 refactor(medical-service): sync mock test errors through error notebook service)
- Added `GET /mock-tests-live/readiness` (3ba6dc1 refactor(medical-service): sync mock test errors through error notebook service)
- Added `PATCH /mock-tests-live/set-goals` (3ba6dc1 refactor(medical-service): sync mock test errors through error notebook service)
- Added `GET /mock-tests-live/attempts/details/{attemptId}` (3ba6dc1 refactor(medical-service): sync mock test errors through error notebook service)
- Added `GET /mock-tests-live/attempts/review/{attemptId}` (3ba6dc1 refactor(medical-service): sync mock test errors through error notebook service)
- Added `GET /mock-tests-live/analysis` (3ba6dc1 refactor(medical-service): sync mock test errors through error notebook service)
- Added `GET /mock-tests-live/mark-analysis` (3ba6dc1 refactor(medical-service): sync mock test errors through error notebook service)
- Added `GET /mock-tests-live/rank-analysis-card` (3ba6dc1 refactor(medical-service): sync mock test errors through error notebook service)
- Added `GET /mock-tests-live/reported-questions` (3ba6dc1 refactor(medical-service): sync mock test errors through error notebook service)
- Added `GET /mock-tests-live/{id}` (3ba6dc1 refactor(medical-service): sync mock test errors through error notebook service)
- Added `POST /mock-tests-live/nta` (3ba6dc1 refactor(medical-service): sync mock test errors through error notebook service)
- Added `POST /mock-tests-live/start/{mockTestId}` (3ba6dc1 refactor(medical-service): sync mock test errors through error notebook service)
- Added `GET /mock-tests-live/attempt/{attemptId}` (3ba6dc1 refactor(medical-service): sync mock test errors through error notebook service)
- Added `PATCH /mock-tests-live/attempts/{attemptId}/questions/{questionId}` (3ba6dc1 refactor(medical-service): sync mock test errors through error notebook service)
- Added `POST /mock-tests-live/attempts/submit/{attemptId}` (3ba6dc1 refactor(medical-service): sync mock test errors through error notebook service)
- Added `DELETE /mock-tests-live/delete/{mockTestId}` (3ba6dc1 refactor(medical-service): sync mock test errors through error notebook service)
- Added `POST /mock-tests-live/attempts/{attemptId}/questions/{questionId}/report` (3ba6dc1 refactor(medical-service): sync mock test errors through error notebook service)
- Added `GET /mock-tests-live/attempts/{attemptId}/questions/{questionId}/report` (3ba6dc1 refactor(medical-service): sync mock test errors through error notebook service)
- Added `GET /chapter-progress` (7ea6cdb feat: high yeild tags added in backend and frontend)
- Added `GET /chapter-progress/completion-forecast` (7ea6cdb feat: high yeild tags added in backend and frontend)
- Added `GET /chapter-progress/{chapterId}` (7ea6cdb feat: high yeild tags added in backend and frontend)
- Added `POST /chapter-progress/{chapterId}` (7ea6cdb feat: high yeild tags added in backend and frontend)
- Added `GET /topic-progress` (6ed6693 feat: revision activity backend and frontend)
- Added `GET /topic-progress/chapter/{chapterId}` (6ed6693 feat: revision activity backend and frontend)
- Added `GET /topic-progress/{topicId}` (6ed6693 feat: revision activity backend and frontend)
- Added `PATCH /topic-progress` (6ed6693 feat: revision activity backend and frontend)
- Added `GET /study-activity` (6ed6693 feat: revision activity backend and frontend)
- Added `GET /topic-revision` (3cff216 feat: topic-revision medical-service add overview endpoint)
- Added `GET /topic-revision/overview` (3cff216 feat: topic-revision medical-service add overview endpoint)
- Added `GET /topic-revision/due` (3cff216 feat: topic-revision medical-service add overview endpoint)
- Added `POST /topic-revision/{topicId}` (3cff216 feat: topic-revision medical-service add overview endpoint)
- Added `POST /chapter-notes/{chapterId}/notes` (25fa6bb fix: added validations and js documentation)
- Added `GET /chapter-notes/{chapterId}` (25fa6bb fix: added validations and js documentation)
- Added `PATCH /chapter-notes/notes/{noteId}` (25fa6bb fix: added validations and js documentation)
- Added `DELETE /chapter-notes/notes` (25fa6bb fix: added validations and js documentation)
- Added `GET /states/{stateId}` (ec6ac79 feat: added state table endpoint)
- Added `GET /states` (ec6ac79 feat: added state table endpoint)
- Added `POST /states/create-post` (ec6ac79 feat: added state table endpoint)
- Added `PATCH /states/{stateId}` (ec6ac79 feat: added state table endpoint)
- Added `DELETE /states/{stateId}` (ec6ac79 feat: added state table endpoint)
- Added `GET /flashcard` (a70b014 refactor: update Answers type to use ResultOption for correct and user selected options)
- Added `POST /flashcard/questions/count` (a70b014 refactor: update Answers type to use ResultOption for correct and user selected options)
- Added `POST /flashcard/start` (a70b014 refactor: update Answers type to use ResultOption for correct and user selected options)
- Added `PATCH /flashcard/sets/{setId}/questions/{questionId}/status` (a70b014 refactor: update Answers type to use ResultOption for correct and user selected options)
- Added `GET /flashcard/sets/{setId}/result` (a70b014 refactor: update Answers type to use ResultOption for correct and user selected options)
- Added `GET /error-notebook/overview` (002b64c refactor(medical-service): remove legacy error notebook module)
- Added `GET /error-notebook/stats` (002b64c refactor(medical-service): remove legacy error notebook module)
- Added `GET /error-notebook/filters` (002b64c refactor(medical-service): remove legacy error notebook module)
- Added `GET /error-notebook/analytics` (002b64c refactor(medical-service): remove legacy error notebook module)
- Added `GET /error-notebook/errors` (002b64c refactor(medical-service): remove legacy error notebook module)
- Added `GET /error-notebook/errors/{errorId}` (002b64c refactor(medical-service): remove legacy error notebook module)
- Added `PUT /error-notebook/errors/{errorId}/reflection` (002b64c refactor(medical-service): remove legacy error notebook module)
- Added `GET /error-notebook/tests/availability` (002b64c refactor(medical-service): remove legacy error notebook module)
- Added `GET /error-notebook/tests/history` (002b64c refactor(medical-service): remove legacy error notebook module)
- Added `POST /error-notebook/tests` (002b64c refactor(medical-service): remove legacy error notebook module)
- Added `GET /error-notebook/tests/{testId}` (002b64c refactor(medical-service): remove legacy error notebook module)
- Added `PATCH /error-notebook/tests/{testId}/responses/{questionId}` (002b64c refactor(medical-service): remove legacy error notebook module)
- Added `POST /error-notebook/tests/{testId}/submit` (002b64c refactor(medical-service): remove legacy error notebook module)
- Added `GET /error-notebook/tests/{testId}/result` (002b64c refactor(medical-service): remove legacy error notebook module)
- Added `GET /study-plan/overview` (c1fffa4 feat: added study plan api's)
- Added `GET /study-plan/sessions` (c1fffa4 feat: added study plan api's)
- Added `POST /study-plan/create-studyplan` (c1fffa4 feat: added study plan api's)
- Added `PATCH /study-plan/schedules/{scheduleId}` (c1fffa4 feat: added study plan api's)
- Added `POST /study-plan/occurrences/{occurrenceId}/checkins` (c1fffa4 feat: added study plan api's)
- Added `POST /study-plan/occurrences/{occurrenceId}/undo-checkin` (c1fffa4 feat: added study plan api's)
- Added `POST /study-plan/occurrences/{occurrenceId}/skip` (c1fffa4 feat: added study plan api's)
- Added `POST /study-plan/occurrences/{occurrenceId}/unskip` (c1fffa4 feat: added study plan api's)
- Added `POST /study-plan/occurrences/{occurrenceId}/reschedule` (c1fffa4 feat: added study plan api's)
- Added `GET /v2-study-plan/dashboard` (5400e7a fix: allow decimal to user)
- Added `GET /v2-study-plan` (5400e7a fix: allow decimal to user)
- Added `GET /v2-study-plan/history` (5400e7a fix: allow decimal to user)
- Added `POST /v2-study-plan` (5400e7a fix: allow decimal to user)
- Added `PATCH /v2-study-plan` (5400e7a fix: allow decimal to user)
- Added `DELETE /v2-study-plan/{id}` (5400e7a fix: allow decimal to user)
- Added `POST /my-schedules/add-new-event` (af5c89a feat: add ordering to getMySchedules by creation date)
- Added `GET /my-schedules/all` (af5c89a feat: add ordering to getMySchedules by creation date)
- Added `PUT /my-schedules/{scheduleId}` (af5c89a feat: add ordering to getMySchedules by creation date)
- Added `PATCH /my-schedules/{scheduleId}` (af5c89a feat: add ordering to getMySchedules by creation date)
- Added `DELETE /my-schedules/{scheduleId}` (af5c89a feat: add ordering to getMySchedules by creation date)
- Added `POST /resources` (dc9fbf1 fix: unlink file)
- Added `GET /resources` (dc9fbf1 fix: unlink file)
- Added `GET /resources/{id}` (dc9fbf1 fix: unlink file)
- Added `GET /set-goals/activities/dashboard` (faf33cb feat: add error correction goal type)
- Added `GET /set-goals/activities` (faf33cb feat: add error correction goal type)
- Added `GET /set-goals/activities/{activityId}` (faf33cb feat: add error correction goal type)
- Added `POST /set-goals/activities` (faf33cb feat: add error correction goal type)
- Added `PATCH /set-goals/activities/{activityId}` (faf33cb feat: add error correction goal type)
- Added `DELETE /set-goals/activities/{activityId}` (faf33cb feat: add error correction goal type)
- Added `POST /onboard-form` (542edb2 feat: add patch route for updating the free onboarding data)
- Added `PATCH /onboard-form` (542edb2 feat: add patch route for updating the free onboarding data)
- Added `GET /onboard-form` (542edb2 feat: add patch route for updating the free onboarding data)
- Added `GET /plan-onboarding` (dd8fdab feat: create the api for updating plan-onboard fields)
- Added `POST /plan-onboarding/steps/{stepKey}` (dd8fdab feat: create the api for updating plan-onboard fields)
- Added `PATCH /plan-onboarding/about-student` (dd8fdab feat: create the api for updating plan-onboard fields)
- Added `PATCH /plan-onboarding/guardian` (dd8fdab feat: create the api for updating plan-onboard fields)
- Added `PATCH /plan-onboarding/address` (dd8fdab feat: create the api for updating plan-onboard fields)
- Added `PATCH /plan-onboarding/education` (dd8fdab feat: create the api for updating plan-onboard fields)
- Added `PATCH /plan-onboarding/neet-details` (dd8fdab feat: create the api for updating plan-onboard fields)
- Added `PATCH /plan-onboarding/counselling` (dd8fdab feat: create the api for updating plan-onboard fields)
- Added `GET /subscriptionPlans` (a9bea92 fix: pricing add GET /subscriptionPlans list endpoint)
- Added `GET /coupons/code/{code}` (928fcc3 feat: pricing add fetch coupon by code endpoint)
- Added `POST /support-tickets/feedback` (5ebb898 feat: support add support tickets APIs with S3 screenshot upload)
- Added `POST /support-tickets/issues` (5ebb898 feat: support add support tickets APIs with S3 screenshot upload)
- Added `POST /support-tickets/requests` (5ebb898 feat: support add support tickets APIs with S3 screenshot upload)
- Added `GET /dream-college` (31f5d78 feat: add institute website)
- Added `PUT /dream-college` (31f5d78 feat: add institute website)
- Added `GET /dream-college/filters` (31f5d78 feat: add institute website)
- Added `GET /dream-college/colleges` (31f5d78 feat: add institute website)
- Added `GET /dream-college/seat-analysis` (31f5d78 feat: add institute website)
- Added `GET /categories/state` (1211c4e feat: add full name column in categories table)
- Added `GET /categories/state-degree` (1211c4e feat: add full name column in categories table)
- Added `GET /categories/all-india` (1211c4e feat: add full name column in categories table)
- Added `GET /reservation-types` (a4120b3 feat: implement new components (categories, reservations))
- Added `GET /rank-analysis` (ff5c7ef feat: implement rank analysis functionality with controller, service, router, and validations)
- Added `GET /rank-analysis/dashboard` (ff5c7ef feat: implement rank analysis functionality with controller, service, router, and validations)
- Added `GET /college-seat-predictor` (13aed3f refactor: export seat predictor helpers for reuse)
- Added `GET /college-seat-predictor/filters` (13aed3f refactor: export seat predictor helpers for reuse)
- Added `GET /degree-type/{degreeTypeId}` (1993145 feat: addede degree-type endpoint)
- Added `GET /degree-type` (1993145 feat: addede degree-type endpoint)
- Added `POST /degree-type/create` (1993145 feat: addede degree-type endpoint)
- Added `PATCH /degree-type/{degreeTypeId}` (1993145 feat: addede degree-type endpoint)
- Added `DELETE /degree-type/{degreeTypeId}` (1993145 feat: addede degree-type endpoint)
- Added `GET /degrees` (d2a09aa feat: added degree-endpoints)
- Added `GET /degrees/{degreeId}` (d2a09aa feat: added degree-endpoints)
- Added `POST /degrees/create` (d2a09aa feat: added degree-endpoints)
- Added `PATCH /degrees/{degreeId}` (d2a09aa feat: added degree-endpoints)
- Added `DELETE /degrees/{degreeId}` (d2a09aa feat: added degree-endpoints)
- Added `GET /course-types` (4e676e7 fix: hide the degreeType resolve the isue)
- Added `GET /course-types/{courseTypeId}` (4e676e7 fix: hide the degreeType resolve the isue)
- Added `POST /course-types/create` (4e676e7 fix: hide the degreeType resolve the isue)
- Added `PATCH /course-types/{courseTypeId}` (4e676e7 fix: hide the degreeType resolve the isue)
- Added `DELETE /course-types/{courseTypeId}` (4e676e7 fix: hide the degreeType resolve the isue)
- Added `GET /courses` (4e676e7 fix: hide the degreeType resolve the isue)
- Added `GET /courses/{courseId}` (4e676e7 fix: hide the degreeType resolve the isue)
- Added `POST /courses/create` (4e676e7 fix: hide the degreeType resolve the isue)
- Added `PATCH /courses/{courseId}` (4e676e7 fix: hide the degreeType resolve the isue)
- Added `DELETE /courses/{courseId}` (4e676e7 fix: hide the degreeType resolve the isue)
- Added `GET /colleges-seats` (423274e feat: implemented mongo-repo)
- Added `GET /colleges-seats/latestYear` (423274e feat: implemented mongo-repo)
- Added `GET /refer-and-earn` (9f08d73 feat: added pending status for track status)
- Added `POST /refer-and-earn/invite` (9f08d73 feat: added pending status for track status)
- Added `POST /refer-and-earn/claim` (9f08d73 feat: added pending status for track status)
- Added `POST /refer-and-earn/attribute` (9f08d73 feat: added pending status for track status)
- Not documented (seed/test/debug): `GET /images`, `GET /resources/seeders`, `DELETE /plan-onboarding/test/{userId}`, `POST /college-seat-predictor/test` (81aac72)
- Documented as public (mounted before auth, see NEEDS_REVIEW.md): `POST /predict-rank-score/upload`, `DELETE /predict-rank-score` (81aac72)
