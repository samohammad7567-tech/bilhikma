# Task 3 — Matching question name and explanation do not appear in English

## Source task

- [GoodDay Wi7LYV](https://www.goodday.work/t/Wi7LYV): **3-سؤال وصل الجمل اسم و شرح بالانكليزي**
- Project: `BilHikma / Development / Mobile / Testing Issues`
- Report: Matching question name or explanation does not appear in English.
- Status: Not started; assigned to Hadeel.

## What the task images show

See `images/` for all four attachments.

- Dashboard Arabic prompt: `وصل الجمل 445444`; English prompt field: `wasel eh jomal`.
- Dashboard Arabic explanation: `شرح`; English explanation: `shareh`.
- The English-mode app screenshot still shows Arabic question text `وصل الجمل 445444` above the matching rows.
- The result screenshot also shows the Arabic question title and Arabic `شرح` under Explanation. This is not only an attempt-screen issue.

## Existing code path

- Question prompt and matching pairs are parsed by `TestQuestionModel.fromJson`.
- `TestMatchItemModel.fromJson` currently reads scalar `text` / `label` and media values.
- Active matching UI is in the match-pairs widgets; result display uses `QuizQuestionResultModel` and review widgets.
- Shared `Json.asLocalizedString` / `asOptionalLocalizedString` helpers already handle language maps and Arabic fallback.

## Implementation plan

1. Inspect actual attempt and result payloads in English and Arabic. Confirm localized question-text and explanation fields and determine whether pair labels are included in this task’s complaint (the screenshots mark the prompt and explanation, not the individual pair rows).
2. Trace active question prompt and result title/explanation independently; both show Arabic in the screenshots, so cover both model paths.
3. Parse only the confirmed localized prompt/explanation values using the shared helpers. Preserve scalar compatibility and Arabic fallback. Do not alter matching item IDs or the answer map.
4. If pair-item translations are also present in the API and should follow the locale, localize `TestMatchItemModel.text` only after verifying the item contract; maintain the existing `text`/`label` aliases.
5. Add model tests for active prompt, result prompt, explanation in both locales, fallback, and scalar responses. Add widget tests for English active and review screens, and verify selecting pairs still submits unchanged IDs.
6. Verify both locales, matching selection, autosave, result review and scoring; run targeted lesson-test tests and `flutter analyze`.

## Acceptance criteria

- English mode shows `wasel eh jomal` and `shareh` in the corresponding active/result UI locations.
- Arabic mode continues showing the Arabic prompt/explanation.
- Matching rows, IDs, selected pairs, submission and score are unchanged.
- Missing English translations fall back to Arabic and no empty explanation is shown.

## API dependency

The screenshots establish the expected literals and the affected screens. Confirm response shapes and field names before changing parsers. If either English value is absent from the API payload, fix the endpoint/locale negotiation first.
