# Task 8 — Article description/content is incorrect in Arabic and English

## Source task

- [GoodDay s8x3dC](https://www.goodday.work/t/s8x3dC): **8-وصف المقالة خطأ في العربية و الانكليزية**
- Project: `BilHikma / Development / Mobile / Testing Issues`
- Report: **وصف المقالة فيه خطأ** — “The article description is wrong.” The title scopes it to Arabic and English.
- Status: Not started; assigned to Hadeel.

## What the task images show

See `images/` for both original mobile screenshots.

- English UI screenshot: the **Description** is `wasef`; under **Article content**, markup is visibly rendered as raw text: `<p>وصف</p>` rather than formatted article content.
- Arabic UI screenshot: the description appears as `وصف`; **محتوى المقال** contains malformed/repeated escaped HTML-like text around `نص المقالة` (repeated `<p>` / `</p>` fragments), not a normal article body.
- This points to two issues to distinguish: possible incorrect source/locale values and article HTML/escaped markup being shown as literal text or corrupted content.

## Existing code path

- `LessonDetailModel.fromData` parses `description` with `Json.asOptionalLocalizedString`, but parses `article_body` with plain `Json.asOptionalString`.
- `LessonDetailBody` displays `description` and `articleBody` in separate `LessonTextSection`s.
- The app sends the selected locale via `Accept-Language` from `DeviceInterceptor`.
- Verify whether `LessonTextSection` displays plain text, sanitizes HTML, or is expected to render rich content before changing it.

## Implementation plan

1. Inspect both images alongside the authoritative dashboard/article fields. Record expected Arabic and English description and article body separately; do not assume `wasef` is correct English prose, as it may be literal test data.
2. Capture `GET /user/content/{contentId}` in Arabic and English. Compare `description` and `article_body` types and values: scalar, language map, HTML string, already-escaped HTML, or double-encoded content.
3. Confirm locale propagation (`AppLanguage.code` and `Accept-Language`) and whether the server returns the correct language for each property.
4. If `article_body` is localized map data, parse it with the localized helper. If it contains HTML, implement/retain safe HTML rendering with correct decoding and sanitization rather than showing tags as text. Avoid double-decoding or altering legitimate text/RTL content.
5. If API content itself contains repeated malformed tags or wrong translations, correct the authoritative backend/content record; do not hide the source-data problem with client string replacements.
6. Add model tests for localized description/body and scalar compatibility; add widget tests for valid HTML, escaped HTML, malformed/empty body behavior, and both locales.
7. Verify the affected article on device in Arabic and English, including RTL layout and article-read completion; run lesson-detail tests and `flutter analyze`.

## Acceptance criteria

- Description and article content show the correct language-specific values in both locales.
- HTML markup is rendered safely as content, not exposed as literal/repeated tags.
- Description and body stay in their correct sections, with no duplication or content loss.
- RTL Arabic and existing plain-text article bodies continue working.
- Regression tests distinguish valid HTML from malformed or double-encoded source content.

## Backend/content dependency

The screenshots show raw/garbled markup in addition to localization concerns. Determine whether that corruption exists in the API response or is introduced by client parsing/rendering before deciding ownership of the fix.
