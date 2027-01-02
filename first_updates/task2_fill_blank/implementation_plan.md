# Task 2 — Fill-in-by-typing question name and explanation are not English

## Source task

- [GoodDay jZji6Z](https://www.goodday.work/t/jZji6Z): **2-سؤال فراغ بالكتابة اسم و شرح بالانكليزي**
- Project: `BilHikma / Development / Mobile / Testing Issues`
- Report: The typed fill-in question translation does not appear in English although it exists in the dashboard.
- Status: Not started; assigned to Hadeel.

## What the task images show

See `images/` for all four original attachments.

- Dashboard question text is Arabic `فراغ بالكتابة{{1}}`; the English text field contains `faragh bel ketabeh{{1}}`. The blank token is part of the translated prompt and must remain a token.
- The Arabic explanation is `شرح`; the English explanation field contains `shareh`.
- In the English app screenshot, the displayed prompt remains Arabic (`بالكتابة فراغ`) and the answer input shows the generic English hint “Type your answer”.
- In the result screenshot, the reported fill-in question title/prompt and explanation are Arabic, despite the supplied English values. Answer/correct-answer content is also present, so test grading itself is not the reported issue.

## Existing code path

- `TestQuestionModel.fromJson` in `lib/features/lesson_test/data/models/test_question_model.dart` reads `question_text` as a plain scalar and derives blank body/token replacements from it.
- Typed/fill blank metadata is in `TestBlankModel`; the UI is rendered by `TestTypedBlanksQuestion` / `TestFillBlanksQuestion` and prompt widgets.
- Result/review question text and explanation are parsed separately in `QuizQuestionResultModel` (verify exact fields there too).
- The shared JSON reader already supports localized strings with Arabic fallback.

## Implementation plan

1. Inspect the attempt and result API payloads in English and Arabic. Confirm fields for the question name/prompt, blank body, explanation, and any blank labels; establish whether these fields are localized maps or separate values.
2. Trace both active-attempt and result/review rendering. The screenshots show localization failure in both places, so do not fix only `TestQuestionModel` if result parsing has its own scalar reads.
3. Resolve the localized English prompt before deriving `body` and substituting `{{1}}` into the stable blank ID. Preserve exact token count/order so the answer remains attached to the same blank.
4. Parse the confirmed explanation field using the shared localized helper, and render it in the same result state as today. Do not translate answer values or IDs.
5. Add parser tests for prompt/name and explanation in English/Arabic, token preservation, missing-English fallback, optional empty explanation, and legacy scalar payloads. Add widget/result tests for the English active-question and review screens.
6. Verify typing, answer persistence, scoring, and review in both locales; run targeted lesson-test tests and `flutter analyze`.

## Acceptance criteria

- English mode shows `faragh bel ketabeh{{1}}` (with the blank rendered as an input) and the English explanation where the app currently displays it.
- Arabic mode preserves `فراغ بالكتابة{{1}}` and the Arabic explanation.
- Blank token mapping, typed answer state, save/submit, and grading remain correct.
- English-missing fallback and older scalar payloads are covered by tests.

## API dependency / uncertainty

The dashboard values and mobile symptom are clear, but inspect the actual attempt and result payload shapes before selecting fields. If the API returns only Arabic for English requests, correct the API contract or locale negotiation rather than inventing new JSON keys.
