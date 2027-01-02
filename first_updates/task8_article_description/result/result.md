# Task 8 — Article description is wrong (Arabic and English): diagnosis

**Ticket:** [GoodDay s8x3dC](https://www.goodday.work/t/s8x3dC) — "8-وصف المقالة خطأ في العربية و الانكليزية"
**Checked on:** 2026-12-23, against `https://dev.bilhikma.tech/api`. The app ran in debug mode on Linux desktop and was driven with marionette. The API responses were read with the app's own session (GET only).

## Verdict

The ticket covers two separate problems. **One is in the app and one is in the backend/content.**

| # | Symptom in the screenshots | Owner | Status |
|---|---|---|---|
| 1 | Article body shows raw tags (`<p>نص المقالة</p>…`, `<p>وصف</p>`) instead of formatted text | **App** | Confirmed at runtime |
| 2 | In English, the article body is Arabic (`<p>وصف</p>`) | **Backend / content** | Confirmed from the API |
| 3 | "Description" field (`wasef` / `وصف`) | Works correctly | Backend localizes it and the app shows it correctly |

The "malformed / repeated tags" in the Arabic screenshot are **not corrupted data**. The backend sends clean HTML. It only looks scrambled because raw tags are mixed with Arabic text in a right-to-left layout.

## Lessons from the screenshots

| Screenshot | Lesson | `content_id` |
|---|---|---|
| `article_screenshot_1.jpg` (Arabic UI, title `عنوان`, description `وصف`) | Article in subject "صناعة طالب العلم" | **217** |
| `article_screenshot_30.jpg` (English UI, title `TEst 4`, description `wasef`) | Article in the same subject | **222** |

## Evidence

### Backend responses: `GET /user/content/{id}`, only the `Accept-Language` header changed

| Lesson | Lang | `title` | `description` | `article_body` |
|---|---|---|---|---|
| 217 | en | `test` | `test` | `<p>نص المقالة</p><p>نص المقالة</p><p>نص المقالة</p><p>نص المقالة</p><p>نص المقالة</p>` |
| 217 | ar | `عنوان` | `وصف` | *(identical to en)* |
| 222 | en | `TEst 4` | `wasef` | `<p>وصف</p>` |
| 222 | ar | `تجربة 4` | `وصف` | `<p>وصف</p>` |
| 224 | en | `English test 22-12-2026` | `null` | `<p>نص صغير للتجربة </p>` |
| 224 | ar | `تجربة الاسئلة باللغتين 22-12-2026` | `null` | *(identical to en)* |

What this shows:
- The app sends the language correctly (`Accept-Language: en` was seen in the app's own API log).
- The backend **does** localize `title` and `description`: they differ between en and ar.
- The backend returns **the same Arabic `article_body` for both languages**, on all three lessons.
- `article_body` is valid, well-formed HTML (paragraph tags). There is no double-escaping and there are no broken tags.

### App at runtime (marionette, English UI, lesson 217)

The widget tree of the article screen contains this `Text` widget, word for word:

```
Text: "<p>نص المقالة</p><p>نص المقالة</p><p>نص المقالة</p><p>نص المقالة</p><p>نص المقالة</p>"
```

Screenshots: `runtime/lesson217_en_raw_html.png` and `runtime/lesson222_en.png`.

### Code path

- `lib/features/lesson_detail/data/models/lesson_detail_model.dart`: `articleBody: Json.asOptionalString(data['article_body'])` keeps the HTML string as-is. That is correct, because the backend already picks the language and sends a plain string.
- `lib/features/lesson_detail/presentation/refactor/lesson_detail_body.dart` passes `detail.articleBody` to `LessonTextSection`.
- `lib/features/lesson_detail/presentation/widgets/lesson_text_section.dart` renders `body` with a plain `Text(...)` widget. **This is the cause of the visible tags.**
- The project already depends on `flutter_widget_from_html_core` (`pubspec.yaml`) and already renders HTML in the quiz (`lesson_test/presentation/widgets/test_html_text.dart`). The article screen just doesn't use it.

## Responsibilities

### App (fix in mobile)
1. Render `article_body` as HTML, not plain text. Reuse `flutter_widget_from_html_core` the same way `test_html_text.dart` does, with the app's text style and right-to-left support.
2. Keep plain-text bodies working: if a body has no tags, it should render as it does today.
3. Changing the model parsing to a "localized map" is **not needed**: the API returns a plain string.

### Backend / content
1. `article_body` is not localized. English requests get the Arabic body, while `title` and `description` on the same response *are* localized. The backend should return the English body for `Accept-Language: en` when one exists, or the English body needs to be entered in the dashboard.
2. Lesson 222's body is literally `<p>وصف</p>` ("description") in both languages. This looks like test data typed into the wrong field. Whoever entered it should check the content in the dashboard.

## App fix applied (2026-12-23)

- `lib/features/lesson_detail/presentation/widgets/lesson_text_section.dart` now checks the body for HTML markup:
  - **With markup:** it renders through `HtmlWidget` (`flutter_widget_from_html_core`, already a dependency) using the same `cardBlurb` text style. Paragraphs keep a 0.5em gap between them, and the outer page margins are removed.
  - **Plain text** (e.g. `wasef`, or `2 < 3`): unchanged, still a `Text` widget.
- The fix applies to both sections on the lesson screen ("Description" and "Article content").
- New tests in `test/features/lesson_detail/lesson_text_section_test.dart` cover markup detection, an HTML body with no visible tags, and a plain body staying plain. All lesson-detail tests pass and the analyzer is clean.
- **Runtime check (marionette, English UI, lesson 217):** the article now shows five separate `نص المقالة` paragraphs and no `<p>` text anywhere in the widget tree. Screenshot: `runtime/lesson217_en_after_fix.png`.

**Still open on the backend/content side:** `article_body` is not localized, and lesson 222's body is `<p>وصف</p>`. The app fix doesn't change this. The English UI will show the Arabic body correctly formatted until the backend sends English content.

## Note on test-account state

To reach these lessons, articles 217, 218, 222 and 224 were marked as read ("I have finished reading") on the dev server with the test account. This was approved by the user. No quiz attempt was started deliberately. However, a local answer cache for attempt 423 appeared in the app's saved data during the session, and its origin was not checked.
