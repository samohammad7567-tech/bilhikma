# Task 7 — Ordering question name and explanation do not appear in English

## Source task

- [GoodDay 6X3TsK](https://www.goodday.work/t/6X3TsK): **7- الاسم و الشرح بالانكليزية لا يظهر في سؤال الترتيب**
- Project: `BilHikma / Development / Mobile / Testing Issues`
- Report: English name and explanation do not appear in an ordering question.
- Status: Not started; assigned to Hadeel.

## What the task images show

See `images/` for all three attachments.

- Dashboard Arabic question text is `ترتيب`; the visible English explanation field contains `SSFDSF` (literal test text). The screenshot crop does not clearly expose a populated English question-text field, despite the task title mentioning the English name.
- Dashboard Arabic explanation is a test string; the English explanation `SSFDSF` is circled.
- English-mode app attempt screen still shows Arabic heading `ترتيب`.
- Result screen shows Arabic heading and Arabic explanation. The ordering answer itself is represented by numeric rows and is not the localization target.

## Existing code path

- Question prompt is parsed by `TestQuestionModel.fromJson` from `question_text`.
- Ordered items are parsed from `options.details.items` into `TestSentenceModel`.
- The attempt UI renders `question.prompt` and reorderable sentence labels; the result/review path uses `QuizQuestionResultModel`.
- The shared JSON reader supports language maps and Arabic fallback.

## Implementation plan

1. Check the full dashboard record for this question to establish whether an English prompt is actually populated; the attached crop only clearly shows the English explanation field `SSFDSF`.
2. Inspect attempt and result payloads in both locales. Confirm localized prompt and explanation fields and whether ordering item text is also translated for this ticket.
3. Resolve the prompt and result explanation through localized parsing in their respective models; if no English question prompt exists in dashboard data, record that as a content gap rather than inventing a translation.
4. Keep the reorderable items’ IDs, ordering, save format and scoring intact. Localize item display labels only if the actual payload supplies translations and the screenshots/task scope support it.
5. Add model tests for English/Arabic question text and explanation, fallback, and scalar compatibility. Add result/widget regression tests and verify the ordered ID sequence remains unchanged after reorder/save.
6. Verify in both locales and run targeted lesson-test tests plus `flutter analyze`.

## Acceptance criteria

- Any configured English ordering prompt and explanation display in English; Arabic remains correct.
- If the English prompt is absent in source data, the plan is reported as a dashboard/content gap rather than silently fabricating it.
- Reordering, answer IDs, persistence, grading and review remain correct.
- Tests cover the observed API contract and fallback.

## API/content dependency

The screenshots prove an English explanation value exists, but do not clearly prove an English prompt is populated. Confirm both source data and API payload before implementing the name portion.
