# #3070 · Return complete student data from the profile endpoint

**Task:** [HHLcfW — GoodDay #3070](https://www.goodday.work/t/HHLcfW)  
**Project:** BilHikma / Development / Backend  
**Status when read:** Review · **Assignee:** AlMouayad Shwin · **Action required:** Mohammad AlKhateeb  
**Reviewed:** 2026-12-31 · **Scope of this delivery:** plan and evidence inventory only.

## 1. What the task requires

`GET /api/user/profile` must return the signed-in student's complete, permitted profile data while keeping existing fields backward compatible:

1. **Academic placement:** entity, study year, semester, academic year, intake, and section.
2. **All of that student's enrollments**, not just the active enrollment.
3. **Personal details supplied during registration.**
4. Existing response fields remain unchanged so older mobile versions continue working.

### Read the latest delivery before implementing again

All **four task messages** were read. The backend developer reports the following is **already ready on Dev**:

- `enrollment`: academic placement, including the six dimensions above.
- `enrollments`: all of the student's enrollments, with the current enrollment first.
- Personal details: the same fields as the registration request.
- Legacy fields: unchanged.
- Contract location: **Apidog → Student / Profile / My profile**.

**Decision:** start with verification of the delivered change. If it meets the contract, record acceptance evidence without rewriting it. Implement only demonstrated gaps.

### Screenshots and attachment check

The task reports **0 attachments**, and every message has an empty attachment list. There are **no screenshots to inspect or copy**. The requested [images/](images/README.md) folder records this fact; it deliberately contains no fabricated screenshots or unrelated images from another task.

## 2. Verified local integration points

The inspected checkout is BilHikma mobile at revision `4206025`, with existing local changes left untouched. The backend implementation and Apidog schema were **not inspected**. Line references below are from the current mobile files and may move.

| File | Observed behavior | Relevance |
| --- | --- | --- |
| `lib/core/constants/api_endpoints.dart:4–5,24` | Dev origin is `https://dev.bilhikma.tech`; profile path is `/user/profile` under `/api`. | Confirms the mobile environment and endpoint. Record the actual deployed backend revision separately. |
| `lib/core/network/api_client.dart:38–47` and `api_envelope.dart:17–24,34–38` | `getObject` parses `envelope.dataMap`; application success uses `status_code: 1`. | Preserve the existing response envelope as well as field names/types. HTTP success alone is not enough. |
| `lib/features/profile/data/models/profile_model.dart:4–30,71–82` | Parses identity/contact, institution/path, student number, avatar, and capture permission; no new enrollment or registration-detail fields. | Extra response fields are currently ignored. New fields will not automatically appear in the app. |
| Same model, `:47–69,83–90` | `copyWith` knows only legacy fields; `toJson` emits a subset of the profile. | If mobile adoption is approved, audit all construction/copy/serialization paths; do not assume this serializer is a complete cache or a write contract. |
| `lib/features/profile/data/data_source/profile_data_source.dart:16–49` | Fetches profile through `ApiClient`, saves only name/email to the existing cached user, and seeds a partial profile from login data. PATCH sends only explicitly supplied name/email. | Do not replace the login cache with the expanded profile or echo read-only profile data into PATCH. |
| `lib/features/profile/data/repos/profile_repo.dart:11–16` | Delegates fetching, cache reads, and updates. | Keep mapping/persistence out of the repo. |
| `lib/core/models/enrollment_model.dart:4–48` | Existing model has flat entity/category fields, status, and current flag; no full academic-placement structure. | Reuse only if the confirmed wire schema matches; do not force a different response shape into it. |
| `lib/core/models/auth_user_model.dart:39–47` | Active-enrollment lookup falls back from active ID to current flag, then the first enrollment. | Profile ordering must not silently change authentication or context-selection behavior. |
| `lib/features/profile/presentation/cubit/profile_cubit.dart:60–104,118–135` | Profile updates re-fetch; reset/reload separates sessions; load tokens reject stale Cubit emissions. | Preserve those behaviors if model changes become necessary. Review data-source/cache side effects separately from Cubit emission protection. |
| `lib/core/enums/profile_field_enum.dart:3–6` and `profile_info_card.dart:16–36` | Existing profile card renders institution, academic path, and phone. | Rendering all new fields is a separate product/UI decision, not an implied backend acceptance condition. |

## 3. Contract gate — resolve before coding

Use the documented Apidog request and an approved **Dev test account**. Obtain the backend checkout/revision if a defect needs a patch. Do not use production student data or discover credentials from local caches.

Build a field-level contract matrix covering **every existing key**, every registration-derived personal field, and each new academic/enrollment field:

| Area | Confirm and record |
| --- | --- |
| Response envelope | HTTP and application status, `data` nesting, error behavior, existing message/error keys. |
| Legacy fields | Exact key, JSON type, nullability, and value semantics before/after for the same student. Check numeric vs string IDs, path shape, and contact aliases rather than assuming equivalence. |
| `enrollment` | Object shape, IDs/labels for all six academic dimensions, and the documented no-current-enrollment representation. Confirm whether it means current enrollment or selected active context. |
| `enrollments` | Full list scope, included statuses/history, item shape, deduplication, current-first rule, and deterministic ordering for remaining items. No hidden default pagination or active-only scope. |
| Personal details | Exhaustive field list from registration **validation/schema and persisted profile data**. Record wire key, location, type, optionality, date format, and any intentionally excluded field. |
| Missing relationships | Document how absent/deleted entity, year, semester, intake, or section is represented. A missing relation must not make the whole profile fail. |

**Important distinctions:**

- Do not invent personal-detail names or JSON nesting from the task's prose. The exact registration fields and new payload schema remain unverified.
- “All registration fields” means permitted persisted student information, **not** passwords, confirmation fields, one-time codes, session/access tokens, internal flags, or raw upload/storage secrets.
- Resolve `current` vs `active` vs historical enrollment semantics with the backend owner. Do not arbitrarily select the newest enrollment or the first list item to fabricate a current one.
- Establish one explicit contract for `null`, missing keys, empty collections, and unknown optional values. Preserve legacy behavior unless a separately approved contract change says otherwise.

**Exit:** a documented schema plus sanitized old/new fixture responses and a field-to-source mapping; no coding against guessed payloads.

## 4. Backend verification and conditional implementation

### A. Verify the existing Dev delivery

1. Confirm the deployed backend revision and inspect **Student / Profile / My profile** in Apidog.
2. Fetch the profile for a dedicated test student with a known placement, several enrollments, and populated registration details. Compare values to controlled fixtures/source records, not merely the presence of keys.
3. Compare the same student's legacy response fields and envelope with the previous contract. Freeze volatile values or document expected changes; do not compare two unrelated accounts.
4. Exercise no-current, no-history, nullable-personal-data, and historical-enrollment cases from the test matrix below.
5. Check a representative old mobile build and the current mobile parser against the expanded response.

### B. Patch only confirmed backend gaps

Backend filenames/framework are unknown; locate the existing authenticated route, profile query, serializer/resource, registration validator, and feature tests before choosing files.

- Resolve the student from the authenticated principal; never trust a client-supplied student ID for this endpoint.
- Extend the existing explicit response mapping additively. Do not serialize the entire student/database model with all relationships.
- Load the current placement and **all permitted enrollments belonging to that student**. Remove accidental active-only filtering without bypassing ownership/tenant constraints. Include historical/status variants according to the agreed contract.
- Retrieve required placement relations efficiently; avoid per-enrollment database calls and unbounded recursive relationship serialization. Measure representative large histories rather than adding an arbitrary cap that violates “all enrollments.”
- Apply current-first ordering and an agreed stable tie-breaker. Handle inconsistent source records explicitly; do not hide duplicate/current flags by silently mutating data in a read endpoint.
- Map registration-derived personal values from the canonical persisted fields with stable formats and null handling. Use an allowlist to prevent sensitive/internal field leakage.
- Keep existing authorization, application error codes, and response envelope behavior. Do not alter login/PATCH/account-deletion contracts as a side effect.
- Update the existing API documentation, examples, and regression tests alongside the implementation. A schema change does not imply a database migration; add one only if a proven persisted-data gap requires it.

**Exit:** contract assertions pass and the smallest responsible backend change explains each previously failing case. If Dev already passes, this phase is skipped.

## 5. Mobile adoption — separate, conditional scope

Backend acceptance does **not** require a redesigned profile page. The current app ignores the new fields, so verify backward compatibility first. Obtain agreement before expanding mobile consumption or display.

If adoption is required:

1. Extend `ProfileModel` with typed, nullable/default-safe additions based on the verified schema. Put small nested models under `features/profile/data/models/`; reuse core models only when their wire semantics genuinely match.
2. Keep `fromJson`, `toJson`, constructors, and `copyWith` consistent. Distinguish an absent update argument from an intentional nullable-field clear where needed. Keep read-model serialization separate from the existing allowlisted PATCH payload.
3. Test old/minimal and new/full responses through the real `ApiClient` envelope path. Preserve legacy name/contact/path fallbacks and avoid turning optional absence into a fatal parse failure.
4. Keep cache/persistence/error mapping in `ProfileDataSource`, repos delegating, and behavior/state in `ProfileCubit`. Do not persist the full personal profile unless there is a confirmed offline requirement and a deliberate data-retention policy.
5. Preserve existing edit→refresh, reset/reload, and request-order behavior. If async cache writes change, verify that an old account's delayed response cannot write after logout/account switch; a Cubit token alone does not protect data-source side effects.
6. Do not reuse `AuthUserModel.activeEnrollment`'s first-item fallback to define the new profile's academic placement. Likewise, do not overwrite active context from server list ordering.
7. If display is separately approved, use local widgets with Arabic/English `LangKeys`, RTL/LTR support, explicit loading/empty/error states, and no data fetching/selection logic in UI. Do not carry forward the existing full-screen spinner as the pattern for new UI.

No `domain/`, use-case layer, shared-package dependency, broad profile refactor, or editable academic-placement flow is needed for this task.

## 6. Acceptance test matrix

| Fixture / scenario | Expected result |
| --- | --- |
| Fully populated student | `enrollment` resolves all six academic dimensions; permitted personal details match registration source values and documented formats. |
| Several enrollments | Every permitted record for that student appears once; current first; stable ordering afterward; more records than the backend's default page size are not silently truncated. |
| Pending/rejected/completed/historical records | Inclusion and optional fields match the agreed “all enrollments” contract, rather than an active-only ORM scope. |
| No current enrollment | Documented empty/null current-placement representation; historical list retained if present; no invented fallback or 500 error. |
| No enrollments | Stable empty collection and documented absence semantics; remaining profile information still returned. |
| Optional/missing registration values | Contract-consistent null/empty behavior, valid date formats, no literal `"null"` strings, no dropped unrelated values. |
| Missing academic relation | Documented nullable relation or label fallback; endpoint stays usable without fabricating a placement. |
| Old response fixture → current parser | Existing app model still parses and retains legacy field values. |
| Expanded response → old mobile | Profile loads with unchanged identity/contact/institution/path; no existing screen/edit flow breaks. |
| Student A vs student B / tenant separation | Each authorized request returns only its own student's profile and enrollments; no cross-account/tenant rows or sensitive fields. Use controlled accounts, not production data. |
| Missing/expired authentication | Existing documented refusal/session behavior is preserved; no profile information exposed. |
| Read-only request | Repeated GET requests do not mutate current enrollment, profile fields, or active context. |
| Large enrollment history | Complete, correct response; bounded query count without N+1 growth; latency/payload measured against the existing service baseline. |

### Automated regression coverage

- **Backend:** authenticated profile feature/contract tests, exact legacy-field assertions, full registration-field allowlist coverage, enrollment ordering/completeness, null relations, and ownership/auth tests. Use the backend's actual test framework once the repository is available.
- **Mobile, if changed:** proposed `test/features/profile/profile_model_test.dart`, `profile_data_source_test.dart`, and `profile_cubit_test.dart`; sanitized fixtures for old/full/empty/null payloads, nested-model serialization, data preservation on edit/refresh, reset, and request/session races.
- Reuse the controlled Dio/interceptor and mocked-storage approach visible in `test/features/profile/account_deletion_test.dart`; do not run tests against real student accounts or delete any real account.

## 7. Execution and completion gates

| Order | Owner | Deliverable / completion gate |
| --- | --- | --- |
| 1 | Reviewer + backend owner | Confirm Dev revision, Apidog contract, registration field inventory, and approved test fixtures. |
| 2 | Reviewer | Run the acceptance matrix against delivered Dev behavior; record pass/fail per contract item. |
| 3 | Backend owner, only if failing | Minimal patch, documented schema/examples, automated regressions, and redeployment revision. |
| 4 | Mobile owner, only if approved/needed | Backward-compatible model/integration patch; no unrequested UI redesign. |
| 5 | Reviewer | Re-run failed cases, compare old/current mobile behavior, and prepare a redacted acceptance summary. |

### Validation during implementation

- Backend changes: run the repository's formatter/static checks, targeted profile tests, and relevant full regression suite; commands cannot be specified accurately until the backend checkout is identified.
- Flutter changes: call `flutter_pattern`/`flutter_lessons` and relevant `flutter_search` before implementation, then `flutter_check` after each edit. Keep screens 30–70 lines and extracted widgets/refactor bodies below 150 lines; use relative imports inside `lib/`.
- Run `flutter analyze`, targeted profile tests, then `flutter test`. Record baseline failures separately and fix any introduced violations without discarding user work.
- **`build_runner`: not expected** for plain hand-written profile models. Run generation only if the actual implementation uses generated files; follow the project's localization tooling if adding approved UI labels.
- This delivery changes documentation only: no live profile request, backend test, Flutter analysis, or runtime UI verification has been performed or claimed.

### Final acceptance checklist

- [ ] Dev response returns all six academic placement dimensions, all permitted enrollments, and the complete agreed personal-detail field set.
- [ ] Current-first order and no-current behavior are verified against authoritative fixture records.
- [ ] Old field names, types, semantics, and envelope remain compatible with older apps.
- [ ] Authenticated ownership, sensitive-field exclusions, and query behavior pass regression checks.
- [ ] Current and representative older mobile profile/edit flows remain functional.
- [ ] Any required code changes have documented test results and deployment/build revisions; no rewrite was done if existing delivery passed.
- [ ] Evidence is redacted, unknowns are recorded, and backend acceptance is not conflated with new mobile display scope.

## 8. Evidence, dependencies, and handoff

**Still required for executable verification:** Apidog schema/export, authorized Dev fixture access, deployed revision, exhaustive registration-field inventory, and backend repository access if implementation fails a check. These are dependencies—not reasons to invent a payload or report success.

- Save only **sanitized** contract fixtures and test summaries if later provided. Preserve field names/types and relationships without committing real names, emails, phones, student identifiers, documents, or tokens.
- Add any later authorized screenshots to `images/` with source, date, environment/build, and a note that they were not present on the original task. Prefer API assertions over screenshots as proof of response completeness.
- Prepare a GoodDay review summary with verified build/environment, matrix results, changes made or “no changes required,” and remaining gaps. This planning request does **not** authorize posting messages, changing status, or mutating test records.
