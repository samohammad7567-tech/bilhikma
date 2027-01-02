# Task 5 — Multiple-choice question name does not appear in English

## Source task

- [GoodDay J2ZMDu](https://www.goodday.work/t/J2ZMDu): **5-اختيار من متعدد اسم بالانكليزي لا يظهر**
- Project: `BilHikma / Development / Mobile / Testing Issues`
- Report: The English name for a multiple-choice question does not appear.
- Status: Not started; assigned to Hadeel.

## What the task images show

See `images/` for both attachments.

- Dashboard Arabic question text: `اختيار من متعدد`; English text: `choose`.
- The English app screenshot shows the question heading as Arabic `اختيار من متعدد`; its answer options are `a`, `b`, `c`, `d` and are not identified as the issue.
- This ticket is specifically about the question name/prompt, not option labels or explanation.

## Existing code path

- `TestQuestionModel.fromJson` reads `question_text` with `Json.asString`.
- `TestChoiceQuestion` renders `question.prompt` through `TestQuestionPrompt` for multi-select and single-select question types.
- Multiple-selection state and option IDs are handled independently of the prompt string.
- The shared JSON reader supports localized maps with Arabic fallback.

## Implementation plan

1. Inspect the attempt payload for this multiple-choice item in English and Arabic and confirm the exact `question_text` shape/key.
2. Change the question prompt parsing to the shared localized helper if the response supplies language maps; if separate localized properties exist, map the documented properties and preserve scalar compatibility.
3. Verify prompt transforms used by rich text/blank parsing do not remove or alter the selected translation. Do not alter options, IDs, `max_selections` or multi-select behavior.
4. Add model tests for English `choose`, Arabic `اختيار من متعدد`, missing-English fallback, and existing scalar payloads.
5. Add a widget regression test proving the English prompt appears above options and multiple selection remains functional.
6. Verify the same question in both locales and run targeted lesson-test tests plus `flutter analyze`.

## Acceptance criteria

- English mode displays `choose` as the question prompt.
- Arabic mode displays `اختيار من متعدد`.
- Option labels, multi-select limits, answer persistence and grading are unchanged.
- Regression tests cover the actual API format and fallback.

## API dependency

The screenshot clearly identifies `question_text`’s expected translations, but the payload shape still needs confirmation. If English is not returned for English requests, fix the API/locale handling rather than hardcoding text.
