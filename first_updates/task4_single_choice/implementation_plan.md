# Task 4 — Single-choice question image, English name and explanation

## Source task

- [GoodDay okhyzk](https://www.goodday.work/t/okhyzk): **4-سؤال اجابة واحدة لا يظهر الصور و الاسم و الشرح لا يظهر بالانكليزية**
- Project: `BilHikma / Development / Mobile / Testing Issues`
- Report: Question image does not appear, and English name/explanation do not appear.
- Status: Not started; assigned to Hadeel.

## What the task images show

See `images/` for all four attachments.

- Dashboard Arabic question text: `اجابة واحدة`; English question text: `one answer`.
- An image is attached to the question; the mobile screenshot shows a large empty/broken-image placeholder instead of the actual image.
- Dashboard Arabic explanation: `الشرح`; English explanation: `description`.
- In the English app screenshot the title remains Arabic (`اجابة واحدة`); the result screenshot shows Arabic explanation `الشرح`.
- Options are visible (`a`, `b`, etc.); the screenshot focuses the missing question image and title/explanation, not an option-label translation issue.

## Existing code path

- `TestQuestionModel.fromJson` reads `question_text`, question image aliases, and resolves image paths with `MediaUrl.resolve`.
- `TestOptionModel` separately parses option labels/media.
- `TestChoiceQuestion` passes question image to `TestQuestionPrompt`; `TestOptionTile` renders any option image.
- Result text/explanations are parsed by `QuizQuestionResultModel` and rendered by review widgets.

## Implementation plan

1. Inspect attempt and result API payloads in both locales. Confirm question text/explanation shapes, exact image property/path and whether media is question-level or option-level.
2. Compare the returned image value to the URL shown in the dashboard attachment. Check whether the API omits it, returns a relative storage path requiring URL resolution, returns an invalid URL, or whether the media widget is failing to load/render it.
3. Localize the confirmed question prompt and explanation in both active-attempt and result models with the shared helpers. Preserve scalar compatibility and Arabic fallback.
4. Correct image mapping/resolution only for the confirmed response shape. Keep the current `MediaUrl.resolve` behavior for absolute URLs/assets; ensure missing/failed image has a deliberate fallback and does not leave a misleading blank area.
5. Add model tests for localized text/explanation and image-path variants; add widget tests for successful image rendering and image-error fallback while preserving single-choice selection behavior.
6. Verify against the task’s dashboard image in English and Arabic, check answer submission/scoring, and run targeted tests plus `flutter analyze`.

## Acceptance criteria

- English mode shows `one answer` and `description` in their existing display locations.
- Arabic title and explanation remain correct in Arabic mode.
- The attached image loads from its correct source; a missing/bad URL fails gracefully.
- Option labels, single-choice selection, IDs and grading are unchanged.

## API/media dependency

The task screenshot confirms a dashboard image and English strings exist, but not the API media key or URL. Verify the real payload before adding aliases or changing URL construction. If the endpoint omits the image or English strings, report/fix the backend response.
