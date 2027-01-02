# Task 1 — Assessment title and instructions do not appear in English

## Source task

- [GoodDay A40gpY](https://www.goodday.work/t/A40gpY): **1-عنوان التقييم و التعليمات بالانكليزي**
- Project: `BilHikma / Development / Mobile / Testing Issues`
- Report: “The assessment title and instructions do not appear in English.”
- Status: Not started; assigned to Hadeel.

## What the task images show

See `images/` for the original GoodDay attachments.

- The dashboard screenshot has Arabic title `تقييم 4`, English title `taqeem 4`, Arabic instructions `التعليمات 4`, and English instructions `talemat 4`.
- The mobile screenshot is using English UI (English labels and buttons), but the test intro shows Arabic title `تقييم 4` and mixed-language instructions `Instructions: التعليمات 4`.
- The intro shows 3 questions, 50% pass score, and unlimited attempts. The marked problem is title/instructions localization, not those quiz settings.

## Existing code path

- API: `GET /api/user/content/{contentId}/assessment` through `LessonTestDataSource.fetchQuiz` and `ApiEndpoints.contentAssessment`.
- Model: `lib/features/lesson_test/data/models/lesson_test_model.dart` currently reads `title` with `Json.asString` and `instructions` with `Json.asOptionalString`.
- Display: `lib/features/lesson_test/presentation/refactor/lesson_test_intro_body.dart` renders `quiz.title` and `quiz.instructions` directly.
- Shared `Json.asLocalizedString` / `asOptionalLocalizedString` already select `AppLanguage.code` with Arabic fallback; `DeviceInterceptor` sends `Accept-Language`.

## Implementation plan

1. Capture the actual assessment response in English and Arabic and verify the exact `title` / `instructions` JSON shapes and values.
2. Confirm `AppLanguage.update(context.locale.languageCode)` has run before fetching and that the request header is `Accept-Language: en` in English mode.
3. If the API returns language maps under the existing keys, switch the model fields to the localized JSON helpers. If it uses different documented fields, map those without guessing and preserve scalar response compatibility.
4. Keep the intro widget dumb: it should continue receiving already-resolved strings from `LessonTestModel`.
5. Add model regression cases for English, Arabic, missing-English fallback, null/blank instructions, and scalar legacy payloads. Add request-header coverage if locale propagation is implicated.
6. Verify the same assessment in both locales and run targeted lesson-test tests plus `flutter analyze`.

## Acceptance criteria

- English intro displays `taqeem 4` and `talemat 4` when those translations are available.
- Arabic intro continues to display the Arabic values.
- Missing English text falls back to Arabic; blank instructions remain hidden.
- Quiz settings, start/resume, and attempt behavior remain unchanged.

## Dependency / uncertainty

The dashboard values are confirmed by the screenshot; the actual assessment API payload was not available during planning. If the endpoint returns Arabic only despite the English header, the backend/API response must be corrected—client code cannot select an English translation it never receives.
