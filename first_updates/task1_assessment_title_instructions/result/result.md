# Task 1 Result: Assessment title/instructions show Arabic in English mode

## Status
Diagnosed from live debug-console network logs (Marionette-driven run). **Backend/content localization issue**, not an app parsing issue.

## Evidence (debug console, live run)
- Ran app on Linux in debug mode and opened: `Subject content` (`تجربة`) -> `Assessments` -> `درس مع مدة درس برمجية 5 و الفيديو 2 دقائق`.
- Request captured from `flutter run -d linux` logs:
  - `GET https://dev.bilhikma.tech/api/user/content/105/assessment`
  - `Accept-Language: en`
  - `Authorization: ***REDACTED***` (authenticated user session)
- Response captured (200):
  - `requested_locale: "en"`
  - `effective_locale: "ar"`
  - `available_locales: ["ar"]`
  - `title: "اختبار بمؤقت قصير وفاصل إعادة"`
  - `instructions: "مدة الاختبار 3 دقائق. بعد التسليم تنتظر دقيقتين قبل المحاولة التالية."`

This shows the app requested English (`Accept-Language: en`), but the backend returned Arabic content because only Arabic is available for this assessment (`effective_locale=ar`, `available_locales=["ar"]`).

## App-side check
- `LessonTestDataSource.fetchQuiz()` calls `GET /api/user/content/{contentId}/assessment` and passes the JSON through.
- `LessonTestModel.fromJson()` reads `title`/`instructions` as strings (`Json.asString` / `Json.asOptionalString`).
- `LessonTestIntroBody` renders `quiz.title` and `quiz.instructions` directly.
- `DeviceInterceptor` already sends `Accept-Language` from app language (`en` in this run), and the captured request confirms it was sent.

The app is displaying the values returned by the API; it is not hardcoding Arabic for this screen.

## Cause
- **Backend/content data issue (confirmed by runtime evidence):** assessment `id=4` / `content_id=105` has no English localized content, so API falls back to Arabic.
- **App issue:** not indicated by this capture.

## What needs to be fixed
- Backend/content: add English translations for this assessment (and audit other assessments) so `available_locales` includes `en` and `effective_locale` becomes `en` when requested.
- App: no code fix required for this specific symptom unless product wants a fallback label/notice when requested locale is unavailable.

## Notes
- The same debug session later lost device connection after token refresh failure (`401`) and navigated to login; Marionette connection to that run is no longer active. Relaunch/connect is needed before checking the next task.
