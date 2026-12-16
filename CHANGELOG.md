# Changelog

Each entry cites the HelloMentor/hm commit that changed the API.

## 2026-12-16 · post-exam saved keys + isSaved (worktree, uncommitted)
### resource-service
- Changed `GET/PUT/DELETE /v2/resources/saved`: `section` also accepts `counselling-timeline`,
  `counselling-guides`, `medical-guidebook`; `sectionCounts` has those 3 keys; `HubCard.type`
  adds `deadline`, `guide`, `guidebook`. Needs the `resource_collection_key` enum migration.
- Changed every section list/detail GET (official-exam-links, news-updates, hm-communities,
  learning-library, reference-books, pyq-papers, study-resources, formula-quick-revision,
  counselling-timeline, counselling-guides, medical-guidebook incl. `/editions`): optional
  Bearer token; `isSaved` is now real (false when anonymous). A bad token now returns 401
  `INVALID_TOKEN` on routes that were fully public.
- Added `id` + `isSaved` to `CounsellingGuide`, `MedicalGuidebook`, `GuidebookEditionSummary`;
  `isSaved` to `CounsellingEvent`.

## 2026-12-15 · post-exam advisories (41f70b79..60cdc7f3, worktree)
### resource-service
- Added `GET /v2/resources/advisories` (public): query `exam`, `phase` (`pre` | `post`,
  default `post`); returns the single best live `Advisory` or `data: null` (200, no 404);
  400 `VALIDATION_ERROR` on bad params. Schemas `Advisory`, `AdvisorySeverity`; Postman folder
  "Advisories" (AD1-AD3, with tests). Migration 0018 (99fb7094, schema 41f70b79).

## 2026-12-15 · post-exam medical guidebook (worktree, uncommitted)
### resource-service
- Added `GET /v2/resources/medical-guidebook` (optional auth): query `exam`; current edition
  with chapters, `freeChapterNumbers`, signed `readUrl` + `readScope` (`full` | `preview` |
  `none`), `editionCount`; `data: null` when no current edition. Migration 0017 (37a184b0,
  schema 14003281).
- Added `GET /v2/resources/medical-guidebook/editions`: query `exam`; `{ editions }` newest
  `publishedAt` first, with `changeNotes` and `isCurrent`.
- Changed: none. Removed: none. Endpoint commit not made yet.

## 2026-12-15 · post-exam counselling guides (worktree, uncommitted)
### resource-service
- Added `GET /v2/resources/counselling-guides`: query `exam`, `year`, `scope`
  (`state` | `mcc` | `aaccc`), `states`, `sort`, `search`, `page`, `limit`; returns `{ year,
  items, total, matchedCount, page, limit, scopeCounts, filterCounts: { states, years } }`.
  Migration 0016_motionless_ben_parker (schema 900d19d1).
- Added `GET /v2/resources/counselling-guides/{slug}` (optional auth): guide + description,
  rights, accessibility, gated signed `pdfUrl`, up to 3 related (same scope).
- Changed: none. Removed: none. Endpoint commit not made yet.

## 2026-12-15 · post-exam counselling notice types (b1fe25b7)
### resource-service
- Changed `GET /v2/resources/news-updates`: `noticeTypes` accepts `round-schedule`,
  `seat-matrix`, `allotment-result`; item `noticeType` and `filterCounts.noticeTypes` include
  them. Migration 0015_serious_king_cobra (b1fe25b7 feat: post-exam resource-service accept
  counselling notice types in news updates).
- Added: none. Removed: none.

## 2026-12-15 · post-exam counselling timeline (worktree, uncommitted)
### resource-service
- Added `GET /v2/resources/counselling-timeline`: query `exam`, `year`, `authority`, `states`,
  `sort`, `search`, `activeLimit`; returns `{ year, active, finished, finishedCount,
  matchedCount, total, authorityCounts, filterCounts: { states, years } }` with status computed
  from server time (PRD 8.2). Migration 0014_big_susan_delgado (a5188785).
- Added `GET /v2/resources/counselling-timeline/{slug}`: event + `details` + up to 4 related.
- Changed `GET /v2/resources/official-exam-links`: optional query `authority` (key; `all` = no
  filter) and new `authorityCounts` in the response. Defaults unchanged.
- Removed: none. Endpoint commit not made yet.

## 2026-12-14 · post-exam phase (worktree, uncommitted)
### resource-service
- Changed `GET /v2/resources/official-exam-links`, `GET /v2/resources/news-updates`,
  `GET /v2/resources/hm-communities`: optional query `phase` (`pre` | `post`, default `pre`)
  filters rows by exam phase; list items (and detail/related items) now include `phase`.
  Omitting `phase` keeps the Pre-exam results unchanged. Migration 0013_solid_secret_warriors
  adds the column (50783bc). Endpoint commit not made yet.
- Added: none. Removed: none.

## 2026-12-14 · feat/resources-hub-sections (ff1971a): saved
### resource-service
- Added `GET /v2/resources/saved` (Bearer; query `section` one of the eight collection keys,
  `page` default 1, `limit` 1-50 default 20). Returns `{items, total, page, limit,
  sectionCounts}`; items are `HubCard` + `savedAt` (ISO UTC), newest first; saves whose
  resource is removed or inactive are hidden and not counted. Replaces the planned
  resources-hub `GET /v2/resources/saved` (B3, `ResourceList` + cursor), which was never built.
  (ff1971a feat: saved resource-service add saved resources endpoints; schema 8c96c99,
  migration 50f4988)
- Added `PUT /v2/resources/saved/{section}/{resourceId}` (Bearer; idempotent, keeps the first
  `savedAt`; 404 `RESOURCE_NOT_FOUND` if missing, inactive or not in that section). (ff1971a)
- Added `DELETE /v2/resources/saved/{section}/{resourceId}` (Bearer; idempotent, 200 with
  `isSaved: false`, `savedAt: null`). (ff1971a)
- Changed `GET /v2/resources/start-here`: optional Bearer token; with a valid token
  `items[].isSaved` reflects the caller's saves, without one it is false; a bad token returns
  401 `INVALID_TOKEN`. (ff1971a; start-here router/controller/service and hub-cards module)
- `StartHereItem` renamed to shared `HubCard`; new schemas `SavedCard`, `SavedList`,
  `SaveResult`. `ApiError.status` enum gains `INVALID_TOKEN`. Postman folder "Saved"
  (SV1-SV3); B3 planned item removed.

## 2026-12-14 · feat/resources-hub-sections (working tree): start-here
### resource-service
- Added `GET /v2/resources/start-here` (public; query `exam` NEET UG|NEET PG default NEET UG,
  `phase` pre|post default pre, optional `year` 2000-2100, `limit` 1-12 default 4; 400
  `VALIDATION_ERROR` on invalid values). Returns `{exam, phase, year, items}`; items come from
  `start_here_picks` joined to the eight section collections. Without `year` only all-years
  picks return. `thumbnailUrl` is S3-signed for 24h for video/book/paper/study/formula.
  Postman folder "Start here" (SH1). (8167923 feat: start-here resource-service add start
  here endpoint; schema f13eb2b, migration 54b3e16)

## 2026-12-14 · feat/resources-hub-sections (working tree): formula-quick-revision
### resource-service
- Added `GET /v2/resources/formula-quick-revision` (public; same filters, pagination and
  `filterCounts` as study-resources) and `GET /v2/resources/formula-quick-revision/{slug}`
  (optional Bearer token). Only `study_resources` rows with `collection = 'formula'` and
  `action = 'pdf'` are returned, so `resource.viewer` is `{kind: 'pdf', ...}` or null
  (plan-locked / no PDF), and `related` comes from the formula collection only. 404
  `FORMULA_REVISION_NOT_FOUND`. Postman folder "Formula & quick revision" (F1, F2).
  (working tree, not committed yet: formula-quick-revision.router.ts, controller factories in
  study-resources.controller.ts, COLLECTION_RULES in study-resources.service.ts; schema from
  e2e686e, migration 0010_ordinary_hobgoblin in 4e45ee4)
- Changed `StudyResource.type` enum to `study | formula`; study-resources items still return
  `study` (now read from `study_resources.collection`).
- `ApiError.status` enum gains `FORMULA_REVISION_NOT_FOUND`.

## 2026-12-12 · feat/learning-library (working tree): study-resources
### resource-service
- Added `GET /v2/resources/study-resources` (public; filters `exam`, `phase`, `search`, CSV
  `formats`, `subjects`, `actions`, `difficulty`, `status`, `access`, `years`; `chapterId` uuid;
  `sort`, `page`, `limit` 1-50) and `GET /v2/resources/study-resources/{slug}` (optional Bearer
  token; a bad token returns 401; `resource.viewer` is null, a signed `pdf` or `read` markdown;
  `related` ≤ 3; 404 `STUDY_RESOURCE_NOT_FOUND`) (uncommitted study-resources router; schema and
  migration in 014d435f, 35a7205b; not on `origin/development` yet).
- `ApiError.status` enum now lists `STUDY_RESOURCE_NOT_FOUND`.

## 2026-12-12 · feat/learning-library (working tree): pyq-papers
### resource-service
- Added `GET /v2/resources/pyq-papers` (public; filters `exam`, `phase`, `search`, CSV `kinds`,
  `status`, `access`, `examYears`, `years`; `sort`, `page`, `limit` 1-50) and
  `GET /v2/resources/pyq-papers/{slug}` (optional Bearer token; a bad token returns 401;
  `paper.viewer` is null or a signed `pdf`; `linked` = same exam sitting, `related` ≤ 3; 404
  `PYQ_PAPER_NOT_FOUND`) (uncommitted pyq-papers router; schema and migration in 506bfee4,
  1830acb1; not on `origin/development` yet).
- Docs fix: `ApiError.status` enum now lists `LEARNING_VIDEO_NOT_FOUND`,
  `REFERENCE_BOOK_NOT_FOUND`, `PYQ_PAPER_NOT_FOUND` and `HM_COMMUNITY_NOT_FOUND` (no API change).

## 2026-12-12 · feat/learning-library (working tree)
### resource-service
- Added `GET /v2/resources/reference-books` (public) and `GET /v2/resources/reference-books/{slug}`
  (optional Bearer token; a bad token returns 401; `book.reader` is null, a signed `pdf` or a
  legacy `flipbook`; 404 `REFERENCE_BOOK_NOT_FOUND`) (uncommitted reference-books router; schema
  and migration in 8068b568, 0f08a2d4; not on `origin/development` yet).
- Changed `GET /v2/resources/learning-library/{slug}`: `playback.captions` now returns
  `[{ startSecond, endSecond, text }]` cues parsed from the S3 `.vtt` (empty array when there is
  none) (72d26865 feat: learning-library resource-service return caption cues with video
  playback).

## 2026-12-11 · feat/learning-library (working tree)
### resource-service
- Added `GET /v2/resources/learning-library`, `GET /v2/resources/learning-library/{slug}` (optional
  Bearer token; a bad token returns 401) and `PUT /v2/resources/learning-library/{slug}/progress`
  (Bearer required) (uncommitted learning-library router; schema and migration in 6528eb29,
  ef50c377; not on `origin/development` yet).

## 2026-12-10 · feat/hm-communities (working tree)
### resource-service
- Added `GET /v2/resources/hm-communities` and `GET /v2/resources/hm-communities/{slug}`
  (feat: hm-communities resource-service add list and detail endpoints; not on
  `origin/development` yet). Table `hm_communities`, migration `0005_gigantic_quasar`.

## 2026-12-09 · 739e850..739e850 (auth-service, remaining v2 routes)
### auth-service
- Added `POST /v2/auth/register`, `POST /v2/auth/refresh` to the docs (64a82832 feat: implemnet
  and re-structure the v2 auth-service; register response per 9cc35262).
- Added `POST /v2/auth/otp/request`, `POST /v2/auth/otp/verify`, `POST /v2/auth/otp/raw-verify`
  to the docs (915489d7 feat: add otp end points; login guard per 0ba35119).
- Added `GET /v2/location/cities` to the docs (0ebdda92 feat: added location end point and
  migration things).
- Postman: the ad-hoc `login` folder is replaced by `auth`, `otp` and `location` folders (same
  OTP/token auto-save scripts; verify/refresh also save `refreshToken` / `registrationToken`).
- Skipped (not client-facing, no auth): `POST /v2/users/update-subscription`,
  `POST /v2/users/update-ai-quota`. All v1 routes skipped.
- Removed: none.

## 2026-12-09 · 076883c..739e850 (auth-service, profile scope)
### auth-service
- Changed `GET /v2/users/me/personal-info`: `data` is now the raw `users` row with snake_case
  keys (`SELECT *`), not `{ firstName, lastName, email, gender }` (75fab9f3 feat: added
  leader-board phase1 code). See NEEDS_REVIEW.md.
- Added `PATCH /v2/users/me/personal-info` to the docs (route from cd11019d feat: personal info
  update api; 502 `ZOHO_SYNC_FAILED` from ecb05bbd; response shape per 75fab9f3).
- Added `PATCH /v2/users/me/preferences` to the docs (route from 38d1379b fix: profile; 502
  `ZOHO_SYNC_FAILED` from ecb05bbd).
- Added `POST /v2/users/me/phone-change/otp`, `POST /v2/users/me/phone-change/otp/verify`,
  `POST /v2/users/me/phone-change/requests`, `GET /v2/users/me/phone-change/requests/current`
  to the docs (0ba35119 feat: add phone change otp request, verify and submit apis).
- Removed: none.

## 2026-12-09 · 49a88ec..739e850
- No API change. fc814d08 (feat: config medical-service force restart in development) only adds
  a comment to `apps/medical-service/src/main.ts`; 739e8506 merges it (PR #277).

## 2026-12-09 · ebf5db3..49a88ec
- No API change. The only commit in range, 341aabce (refactor(medical-portal): use ui-kit
  components and inline SVGs in book session drawer), touches `apps/medical-portal` and
  `libs/v2-ui-kit` (TagModal UI component) only; no service routes, validations or types.

## 2026-12-09 · 70ed34f..ebf5db3
### resource-service
- Added `GET /v2/resources/news-updates` is now on `origin/development` (029217fb feat:
  news-updates resource-service add list endpoint). Public, mounted before `/v2/resources`. The
  spec written earlier from the working tree matches the committed query params, validation
  messages and `NewsUpdateList` shape; no change to the path. `GET /v2/resources/news-updates/{slug}`
  is still not committed in hm and stays documented as working-tree only.
### medical-service
- No route change. a9a36e95 (docs: dream-college medical-service add swagger docs) adds in-repo
  OpenAPI docs for `/dream-college`; the 5 routes (`GET /dream-college`, `PUT /dream-college`,
  `GET /dream-college/filters`, `GET /dream-college/colleges`, `GET /dream-college/seat-analysis`)
  were already documented here and were re-checked against the router, validations and types at
  ebf5db3 with no differences.

## 2026-12-09 · 46a43b0..70ed34f
### medical-service
- Added `PATCH /sessions/{sessionId}/cancel` (8171d17b feat: medical-service cancel and
  reschedule guidance sessions): cancels in Zoho Bookings and sets `status = cancelled`. Optional
  body `cancel_reason` (≤500 chars) (82d734a7 feat: medical-service store a cancel reason on
  cancelled sessions).
- Added `PATCH /sessions/{sessionId}/reschedule` (8171d17b): body `start_time`
  (`dd-MMM-yyyy HH:mm:ss`, required) and optional `staff_id`.
- Errors on both: 404 `Session not found`, 409 `CONFLICT` (already cancelled, or no Zoho booking
  id), 400 on Zoho `failure`, 500 (8171d17b). New response `SessionNotChangeable`.
- Changed `GET /sessions/get-sessions`: `BookSession` now includes `booking_id`, `status`
  (`upcoming`|`cancelled`) (8171d17b) and `cancel_reason` (82d734a7).
- New schemas `CancelAppointmentBody`, `RescheduleAppointmentBody`, `ZohoAppointmentReturnValue`.
- Postman: 2 new requests in the `book-session` folder.

## 2026-12-09 · 833e179..46a43b0
### medical-service
New module `cutoff-allotments`, mounted at `/cutoff-allotments` after `verifyAccessToken` (ff9053b0).
It proxies the upstream closing-rank data source. The rest of the range is medical-portal and
v2-ui-kit work with no API effect.
- Added `POST /cutoff-allotments/filter-options` (ff9053b0 feat: add cut-off and allotments
  router): dropdown options for the selection. Body `CutoffFilterRequest` (dae8f2fb).
- Added `POST /cutoff-allotments/list` (ff9053b0): paginated cut-off rows with per-round
  `value_array`. Body adds `sort`, `page`, `limit` (≤100), `degreeType`, `isInicetCounselling`,
  plus optional `rankRange` and `feeRange` (dae8f2fb).
- Added `POST /cutoff-allotments/allotment-records` (ff9053b0): `[{ id, rank }]` behind one
  cut-off cell.
- Errors: 403 `PLAN_UPGRADE_REQUIRED` for free-plan users who send filters, on filter-options and
  list (3f2251e6, 5e6b1c33). 502 `DEV_TOOL_UNAVAILABLE` / `DEV_TOOL_BAD_RESPONSE` and 503
  `DEV_TOOL_NOT_CONFIGURED` on all three (5842b644, 3f2251e6).
- New tag `cutoff-allotments`. New schemas `CutoffFilterRequest`, `CutoffListRequest`,
  `CutoffNumberRange`, `CutoffFilterOptions`, `CutoffRow`, `CutoffIdName`, `CutoffNumericValue`
  (7c926b44). New responses `CutoffSourceError` and `CutoffSourceNotConfigured`.
- Postman: new folder `cutoff-allotments` with the 3 requests and example bodies.

## 2026-12-09 · f2b4f49..833e179
### medical-service
Merged in PR #272 (833e179). 8b6c435 (docker-compose env) has no API effect.
- Added `GET /leaderboard/events` (df7db77 feat: added the leaderboard notifications): bearer-auth
  Server-Sent Events stream (`text/event-stream`, not the envelope), with a 25 s `: ping`
  heartbeat. Event types are `FRIEND_REQUEST_RECEIVED`, `FRIEND_REQUEST_ACCEPTED`,
  `FRIEND_REQUEST_DECLINED`, `FRIEND_REQUEST_CANCELLED`, `FRIEND_REMOVED` and `NOTIFICATION_READ`.
  Adds the schema `LeaderboardSseEvent` and the tag `leaderboard`.
- Behaviour (df7db77): the friend-request send, accept, decline and cancel routes, plus remove
  friend and mark notification read, now publish these events. Their request and response shapes
  are unchanged.
- Postman: new folder `leaderboard` with `GET /leaderboard/events`.

## 2026-12-09 · news updates (uncommitted in hm)
### resource-service
From the hm working tree (branch `feat/resources-hub-resources-changes`, not yet committed), so no
synced commit is recorded. Schema from 9d5831d5 (feat: news-updates resource-service add news
updates schema), migration `0004_cute_ogun` (5d97dc4b).
- Added `GET /v2/resources/news-updates` (public). Query `exam`, `search`, `noticeTypes`, `sources`,
  `status`, `years`, `sort`, `page`, `limit`; returns `{ items, total, page, limit, filterCounts }`
  with `filterCounts` for `noticeTypes`, `sources`, `status` and `years`. New schemas `NewsUpdate`
  and `NewsUpdateList`.
- Added `GET /v2/resources/news-updates/{slug}` (public). Path `slug` 1–160 chars, lowercase
  kebab-case; returns `{ news, related }` with up to 3 related updates (same exam, active, same
  status first, then relevance order). 404 `NEWS_UPDATE_NOT_FOUND` (added to the `ApiError`
  status enum). New schema `NewsUpdateDetail`.
- Postman: new folder "News updates" with requests "N1 List news updates" (saved 200 example) and
  "N2 Get news update" (saved 200 and 404 examples).

## 2026-12-09 · abd7c70..f2b4f49
### resource-service
Merged in PR #271 (f2b4f49). This confirms the two working-tree entries below ("official exam
links" and "webinars port"). The code at f2b4f49 matches the documented shapes, so their paths
have no schema change.
- Added `GET /api/v5/webinar/upcomingwebinars/get-upcomingwebinars` (f9725723 feat: resources
  medical-portal render start here sections from mocks; mounted in resource-service app.ts)
- Added `POST /api/v5/webinar/upcomingwebinars/register-for-upcomingwebinar` (f9725723)
- Added `GET /v2/resources/official-exam-links` (d45f1b4 feat: official-exam-links
  resource-service add list endpoint)
- Added `GET /v2/resources/official-exam-links/{slug}` (6166b92 feat: official-exam-links
  resource-service add detail endpoint)
- Changed gateway prefix for every resource-service route: `/resource-service/*` (was documented as
  `/resource`; the old proxy was commented out). `baseUrl` descriptions updated in spec and
  collection (85a4f7e feat: gateway gateway-service proxy resource-service routes)
- No API changes: e4cbb19, ae2086a (official exam links schema and migration `0003`), 9d5831d,
  5d97dc4 (news-updates schema and migration `0004`, no routes yet).

## 2026-12-08 · official exam links (uncommitted in hm)
### resource-service
From the hm working tree (branch `feat/legacy-db-migration-webinars`, not yet committed), so no synced
commit is recorded. Schema from 44df6ee3 (feat: official-exam-links resource-service add official exam
links schema), migration `0003_peaceful_next_avengers` (1c11ffbf).
- Added `GET /v2/resources/official-exam-links` (public). Query `exam`, `search`, `status`, `years`,
  `sort`, `page`, `limit`; returns `{ items, total, page, limit, filterCounts }`.
- Added `GET /v2/resources/official-exam-links/{slug}` (public). Slug 1-160 chars, kebab-case; returns
  `{ link, related }` (up to 3 related active links for the same exam); 404
  `OFFICIAL_EXAM_LINK_NOT_FOUND` for unknown or inactive slugs. New schema `OfficialExamLinkDetail`.
- Postman: new folder "Official exam links" with request "E1 List official exam links" and a saved
  200 example.
- Postman: added "E2 Get official exam link" with saved 200 and 404 examples.

## 2026-12-08 · 7361f64..abd7c70
### medical-service
Merged in PR #270 (abd7c70). 9d29e9a (fix: stop caching a failed Zoho token refresh) has no
request/response shape change.
- Changed `GET /sessions/get-sessions`: now returns only the caller's own bookings
  (`WHERE user_id = <token user>`), newest first. It used to return all rows (596ea4d feat:
  medical-service tie book sessions to the authenticated user)
- Changed `POST /sessions/createAppointment`: the saved booking now records the caller's user id
  (596ea4d)

## 2026-12-08 · aa4c57a..7361f64
### medical-service
New `book-session` module mounted at `/sessions` (bearer auth). It handles guidance-session booking
through Zoho CRM and Zoho Bookings. Service code arrived in 19923a7, da83566, 080024f, 8886145 and
b4ff858. 8460e89 (pg library bump) has no API effect.
- Added `POST /sessions/zoho-book-session` (3a3637e feat: medical-service expose /sessions book
  session routes)
- Added `POST /sessions/createAppointment` (3a3637e)
- Added `GET /sessions/fetchAvailableSlots` (3a3637e)
- Added `GET /sessions/fetchMonthAvailability` (3a3637e; service from b4ff858)
- Added `GET /sessions/get-sessions` (3a3637e)

## 2026-12-07 · 0dda248..7de9984
No API changes. b19fea6 (feat: added auto notigication) only touches medical-portal and
`libs/v2-ui-kit` (phone-input country list), so no service request or response types changed.

## 2026-12-07 · webinars port (uncommitted in hm)
### resource-service
- Added `GET /api/v5/webinar/upcomingwebinars/get-upcomingwebinars` (public, legacy v5 path).
- Added `POST /api/v5/webinar/upcomingwebinars/register-for-upcomingwebinar` (public; LeadSquared
  push not ported).
- Postman collection renamed to "HelloMentor resource-service" (was "... (Resources Hub v1)");
  new folder "Webinars · Upcoming", new variable `webinarId`.

## 2026-12-07 · 4cc6ad1..0dda248
### resource-service
Resources Hub write routes are now in code (mounted at `/v2/resources` by 5a42547). They are no longer
`x-status: planned`, and their shapes and errors come from code. Admin routes use the `x-admin-key`
header (`verifyAdminKey`).
- Changed `POST /v2/resources/sources`: implemented. Body adds patterns and min lengths;
  `approvedUrl` must be on `canonicalHost`. Response `Source` adds `createdAt`. Errors: 409
  `DUPLICATE_SOURCE`, 401, 503 `ADMIN_KEY_NOT_CONFIGURED`
  (5f4da67 feat: resources-hub resource-service add create source endpoint)
- Changed `POST /v2/resources`: implemented. `publishStatus` is now optional (default `draft`).
  `years` and `isEvergreen` exclude each other; limits added for badges, priority and collections.
  `hm-communities` is rejected. Response is the full `Resource` record. Errors: 400 `INVALID_SOURCE`,
  409 `DUPLICATE_SLUG` (942ef80 feat: resources-hub resource-service add create resource endpoint)
- Changed `POST /v2/resources/communities`: implemented. `languages` is now optional; `stateCode`
  pattern `KA`/`IN-KA`; `expiresAt` must be in the future. Response is the full `Community` record
  (4fd4493 feat: resources-hub resource-service add create community endpoint)
- Changed `POST /v2/resources/{id}/save`: implemented. Response `data` is now
  `{ resourceId, savedAt }`. Errors: 404 `RESOURCE_NOT_FOUND`, 400 for a non-UUID id
  (509cedc feat: resources-hub resource-service add save resource endpoint)
- No API changes: 91b35d2 and 570c492 (webinars legacy tables schema and migration) touch only the schema.
- Still planned (not in code): `GET /v2/resources/home`, `GET /v2/resources`, `GET /v2/resources/saved`,
  `GET /v2/resources/communities`, `DELETE /v2/resources/{id}/save`.

## 2026-12-07 · 165ff71..4cc6ad1
### medical-service
- No API changes. 9fca0d9 (feat: added the viewable bugs, merged in 4cc6ad1) adds only a comment in
  `leaderboard.controllers.ts`. The rest of the commit changes the frontend and `libs/v2-ui-kit` UI.

## 2026-12-03 · 1b8dc26..165ff71
### resource-service
- No API changes. a707a68 (merged in 165ff71) adds only the Drizzle schema and migration
  `0001_motionless_quasar`. No router, validation or type changes. Planned routes stay `x-status: planned`.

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

## 2026-12-03 · f52b4b3..1b8dc26
### resource-service
No spec edits. The only service commit reset the Drizzle migration history to a single baseline,
with no route or type effect (98dc5a64 chore: migrations resource-service reset drizzle history
to single baseline). Other commits in range touched only `medical-portal` (resources UI).

## 2026-12-03 · 602a39f..93a9434
### medical-service
- Changed `POST /speedlabs/session` — profile now read from auth DB; new error 404 `USER_NOT_FOUND`
  (eaa51158 feat: refactor personal info retrieval to use auth_db and handle user not found error)

Other commits in range touched only `medical-portal` and `libs/v2-ui-kit` (study plan UI); no API effect.

## 2026-12-02 · 934d000..51e3562
### workspace
No spec edits. The only commit in range changed `medical-portal` (leaderboard UI) and
`libs/v2-ui-kit` (SwitchTab), with no effect on any service (da32193e feat: added leader board fe initial).

## 2026-12-02 · dfb9199..934d000
### gateway-service
No spec edits. The only change was a comment in `src/app.ts` (fe1ca032 chore: force restart comment).

## 2026-12-01 · 076883c..dfb9199
### medical-service
- Added `POST /speedlabs/session`, which returns a SpeedLabs `launchUrl` and registers the user on first
  call. Errors: 400 `SPEEDLABS_PHONE_MISSING`, 403 `SPEEDLABS_ACCESS_DENIED`, 502
  `SPEEDLABS_UNAVAILABLE`, 503 `SPEEDLABS_NOT_CONFIGURED` (f551d2b2 feat: add SpeedLabs session endpoint)
- No API effect: b2975c73 (speedlabs_registrations migration), 02b30344 (SpeedLabs env config).

## 2026-12-01 · 66257b3..076883c
### auth-service
No spec edits. The changed routes are not in the partial auth-service spec yet (see NEEDS_REVIEW.md).
- Behaviour: `PATCH /v2/users/me/personal-info` and `PATCH /v2/users/me/preferences` now update the
  Zoho Account before saving. They can return 502 `ZOHO_SYNC_FAILED` ("Could not update your profile
  right now. Please try again.") and 404 `USER_NOT_FOUND` (ecb05bbd feat: profile auth-service sync
  profile updates to zoho before saving)
### medical-service
- No API changes. 41ac1fa4 adds in-code OpenAPI docs for `GET /profile/me` (profile.docs.ts); routes
  and shapes are unchanged.
### gateway-service
- No API changes (928340a6 chore: gateway restart 1 dec 2026, comment only).

## 2026-11-30 · 644f454..525b892
### medical-service
The route documented pre-merge (98fe238 entry below) is now on origin/development as c3ab952 (merged
in 525b892). Re-checked against the merged code: no shape changes. Version and source now point to it.
- Added `GET /profile/me` (c3ab952 feat: profile medical-service add merged profile endpoint)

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
