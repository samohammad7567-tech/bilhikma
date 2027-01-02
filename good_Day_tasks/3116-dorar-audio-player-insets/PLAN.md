# #3116 · Keep audio-player controls above Android navigation

**Task:** [VbGIED — GoodDay #3116](https://www.goodday.work/t/VbGIED)  
**Project:** Dorar / testing issue · **Status when read:** Not started  
**Reporter:** Rama AlAjlany · **Assignee:** Mohammad AlKhateeb  
**Reviewed:** 2026-12-31 · **Deliverable:** implementation plan and saved visual evidence; no application changes.

> تداخل أزرار التحكم الموجودة أسفل واجهة مشغّل الصوت مع شريط التنقل الخاص بنظام Android، مما يؤدي إلى ظهور الأزرار بشكل جزئي وصعوبة الضغط عليها.

## 1. Screenshot evidence — visually reviewed

The task contains **one attachment**, `image.png`, and no additional written reproduction steps, checklist, or subtasks. Both messages were read. The original attachment is saved locally, not just linked to a temporary download URL.

| File | Purpose |
| --- | --- |
| [Original screenshot](images/01-reported-audio-player.png) | Unmodified task attachment, 591 × 1280 pixels. |
| [Footer detail](images/02-footer-overlap-crop.png) | Unscaled crop of the original's bottom 160 pixels; highlights the overlap. This is a derived detail, not another task attachment. |

![Reported overlap between the player footer and Android navigation](images/02-footer-overlap-crop.png)

### What the screenshot actually shows

- An expanded, cream-background audio player in Arabic, displaying «هل تريد جنتك في الدنيا؟» in the «حكم ومواعظ» category.
- Android **three-button navigation** is visible at the bottom: Recents, Home, and Back.
- The footer contains the **speedometer on the left**, **«حفظ» save button in the center**, and **sleep timer on the right**. Android's pale navigation-bar surface covers their lower portions; the save pill visibly extends behind it.
- The artwork, metadata, seek bar, elapsed/duration labels, and main playback row remain above the system bar. This is specifically a footer/system-inset defect, not evidence of every player control being broken.
- The task reports difficult tapping. The screenshot proves visual overlap; actual hit testing still requires reproduction.

**Not established by the screenshot:** device model, Android/API version, logical viewport, device-pixel ratio, app version, gesture-navigation behavior, landscape behavior, or the appearance of opened speed/timer sheets. Do not infer these from the screenshot's physical pixel dimensions or status-bar icons.

## 2. Code findings and project boundary

This documentation lives in the current **BilHikma checkout**, as requested. The application change belongs in **Dorar**, not BilHikma.

Read-only source inspection used `/home/kali/Desktop/apps/gitlab/dorar_app`, revision `d4b1e5d`. A second copy exists at `/home/kali/Desktop/apps/github/company/dorar_app`; it differs, so do not patch both automatically. Confirm the release checkout/build before implementation. Paths and line numbers below are relative to the inspected Dorar checkout and may move.

| Source | Finding | Meaning |
| --- | --- | --- |
| `lib/features/main/views/main_screen.dart:69–82` | A transparent `PageRouteBuilder` pushes `ExpandedPlayerOverlay`. | The underlying screen's inset handling does not automatically pad this route's content. Trace the new route's own constraints and inherited `MediaQuery`. |
| `lib/features/player/widgets/expanded_player_overlay.dart:295–318` | The full-screen gradient container wraps a `SafeArea(bottom: false)`. | The expanded player explicitly excludes the bottom safe inset. This is a concrete code defect consistent with the screenshot. |
| Same file, `:605–633` | Footer follows a `Spacer()` and has fixed `EdgeInsets.fromLTRB(28, 0, 28, 28)`. | Decorative spacing is being used without accounting for the system navigation region. It cannot replace a device-provided inset. |
| Same file, `:664–956` | A separate landscape layout uses fixed bottom spacing inside the same shared safe-area boundary. | The shared boundary can protect both layouts; also verify side navigation/cutout insets. |
| Same file, `:1303–1323` | `_BottomIconButton` uses a 26-unit icon plus 8 units of padding on each side. | The current target is approximately 42 × 42 logical units; clearing the system bar alone does not guarantee a 48 × 48 tap target. |
| Same file, `:230–269`, `:1463–1580` | Speed/timer sheets have no explicit bottom `SafeArea`; their columns end with fixed spacing. | Adjacent code risk to reproduce, **not** a second screenshot-confirmed issue. |
| `lib/features/player/widgets/attachments_sheet.dart:35` | An existing sheet already uses `SafeArea`. | Reuse this local approach rather than introducing an inset framework or dependency. |
| `lib/main.dart:45–54` | Default orientation is portrait; video/live screens can change it. | Do not enable landscape as part of this fix. Test the existing landscape branch in a harness, and check returning from video. |

**Working diagnosis:** bottom inset exclusion plus fixed footer spacing explains the reported overlap. Confirm the active build and runtime inset before calling the device-level cause fully reproduced.

## 3. Desired result and scope

All three footer controls must be **fully visible and fully tappable inside the usable viewport**, regardless of the system navigation mode. Preserve the current colors, order, Arabic layout, playback behavior, and edge-to-edge background.

### Primary fix — one inset owner

1. Restore bottom protection on the existing `SafeArea` **inside** the full-screen gradient container. Removing `bottom: false` is the smallest candidate change.
2. Let this shared boundary own top/bottom/left/right system intrusions for both portrait and the existing landscape layout. Do not also add `MediaQuery.padding.bottom` to the footer or its children.
3. Keep design spacing separate from system spacing. Start by preserving the current footer gap. Review the resulting gesture/zero-inset layout before making any intentional spacing change; do not subtract the inset manually.
4. Leave the background outside `SafeArea`, so it continues painting behind the system navigation region without moving interactive content there.
5. Keep transparent-route transitions, Hero animations, drag-to-collapse, and tour anchors intact.

**Invariant:** the complete tappable rectangle of every footer action lies inside the safe content rectangle. System insets are consumed once, not estimated from the screenshot.

### Tap targets

- Give timer, speed, and save controls a minimum **48 × 48 logical-unit** interaction area without enlarging their icons unnecessarily.
- Preserve callbacks and disabled/loading behavior. Ensure semantics identify the controls as buttons, with localized labels; reuse existing `LangKeys`, or add any necessary keys to both Arabic and English resources.
- Preserve `TourKeys.playerSpeed` and `TourKeys.playerDownload`. Add stable keys for missing test targets without duplicating existing global keys.

### Constrained height and text scaling

- Use the actual available layout constraints, not a device-name or Android-version condition.
- Let flexible artwork and surplus spacing give way before shrinking or obscuring tap targets.
- Exercise two-line titles, metadata, status/loading rows, and text scaling. If fixed content still cannot fit, provide a bounded scrollable content region with an accessible footer; do not put `Expanded`/`Spacer` directly inside an unbounded scroll view.
- Preserve the normal-height composition. Do not introduce a general responsive-layout rewrite unless reproduction proves it necessary.

### Speed/timer sheets — verify, then guard affected content

- Open both sheets with three-button navigation. Check the last speed option, last timer preset, and timer-cancel action, including large text.
- If content overlaps or lacks protection, give the sheet body its own `SafeArea(top: false)`, using the sheet route's context. The player route's safe area does not substitute for a new modal route's protection.
- Do not rely on `showModalBottomSheet(useSafeArea: true)` alone: the installed Flutter implementation uses `SafeArea(bottom: false)` for that flag.
- Keep options bounded and scrollable when their content exceeds available height. Preserve selection, callbacks, and playback/timer state.

## 4. Implementation sequence

| Phase | Work | Exit condition |
| --- | --- | --- |
| 1 · Establish baseline | Confirm Dorar checkout/revision and reported build. Record Android version, navigation mode, logical viewport, text scale, and route-level `padding`/`viewPadding`. Reproduce using a long-enough lesson; save a before screenshot. | Same three footer controls overlap as reported, or the build/device difference is documented before editing. |
| 2 · Correct inset ownership | Restore the existing content safe area's bottom protection; retain background outside it. Audit parents/children for duplicate inset application. | Footer hit rectangles clear the system region on three-button, gesture, and zero-bottom-inset layouts. |
| 3 · Finish interaction quality | Enforce minimum tap targets and localized semantics. Test compact height and large text; adjust only the layout elements that demonstrably fail. | No obscured actions, flex exceptions, or accidental gesture capture. |
| 4 · Check modal routes | Reproduce speed/timer sheet behavior and fix any confirmed inset or height defect using local widgets. | All options and cancel/close actions remain reachable. |
| 5 · Automated regression | Test the real production footer/overlay and modal routes with synthetic view metrics, fake playback/save dependencies, and stable selectors. | Tests fail for the old inset behavior and pass with the fix. |
| 6 · Device verification | Run the matrix below; capture after evidence and compare with the original. | Visual and touch acceptance checks pass; outstanding environment limits are recorded. |

### Keep the change clean

- This is a presentation/layout fix: no backend, persistence, audio-service, or repository change is expected. Existing Cubits/BLoC keep owning playback, timer, speed, and save behavior.
- The inspected overlay is already 1,671 lines. A read-only `flutter_refactor_plan` reports existing file-size, self-import, and hardcoded-text violations. Record that baseline; do not disguise an unrelated full-player migration as this bug fix.
- Prefer the minimal edit at the existing layout boundary. If extraction is necessary for production testability, keep new widgets local under `presentation/widgets/`, use relative imports, keep them below 150 lines, and preserve behavior. Reuse app-local controls; add no shared-package dependency.
- A broad cleanup needed to make the legacy file fully architecture-clean must be explicitly scoped before implementation. Do not suppress checks or claim existing violations are fixed by changing padding.

## 5. Regression tests

Suggested Dorar test files, adapting names to the active checkout:

- `test/features/player/expanded_player_insets_test.dart`
- `test/features/player/player_sheet_insets_test.dart` if sheet changes are required.

| Test | Required assertion |
| --- | --- |
| Bottom insets: 0, small gesture-like inset, and larger navigation-bar inset | For each actual footer tap target, `rect.bottom <= logicalViewport.height - bottomInset`; no duplicate inset growth. Synthetic values are fixtures, not assumed Android constants. |
| Actual control interactions | Tapping speed/timer opens the correct sheet; save calls the expected action once. Mock services to avoid downloading/deleting real user content. |
| Tap-target size and semantics | Timer, speed, and save have at least 48 × 48 interaction bounds and accessible localized labels. |
| Short viewports and text scaling | Cover 360 × 640 and 320 × 568 logical-unit fixtures; normal, 1.3, and 2.0 text scale; long Arabic title and populated metadata/status. No layout exceptions; controls stay reachable. |
| Arabic RTL / English LTR | Correct labels/direction, no clipped save text, no unintended change to existing control order. |
| Modal route metrics | Open sheets through `showModalBottomSheet`, not only an isolated column. Last options/cancel remain tappable or reachable by scrolling above the system area. |
| Orientation/side inset | Exercise the existing landscape branch in a harness with side/bottom insets; do not alter the app's orientation policy. |

Set synthetic `padding` and `viewPadding` consistently and restore modified test-view metrics after each test. Test production widgets, not a copied approximation of the intended layout. Wait for relevant finite transitions; avoid indefinite settling on continuously animated playback/progress widgets.

### Commands and reporting during implementation

Run from the **Dorar** checkout, not this BilHikma documentation checkout:

1. Run `flutter_check` for every touched Dart file/folder after edits; resolve violations and explicitly record any pre-existing architectural blocker.
2. Run `flutter analyze` and the targeted player regression tests, then the project's full `flutter test` suite.
3. Review the diff for unrelated changes, repeated inset addition, hardcoded platform offsets, and untranslated labels.

**Code generation:** `build_runner` is not expected for a layout-only fix. Reassess only if implementation touches generated models/state/localization tooling. No analysis/test/build success is claimed by this documentation-only delivery.

## 6. Device verification and acceptance

| Environment | Checks |
| --- | --- |
| Real Android, three-button navigation | Match the reported screen; inspect all three footer actions, tap each, open both sheets, and verify system Back/Home remain normal. Include the reporter's device/build when available. |
| Android, gesture navigation | Footer clears the gesture region without a doubled gap. Drag-to-collapse, seeking, and system gestures remain distinct. |
| Supported older Android + current edge-to-edge Android (API 35+ where supported by the app) | Insets follow the actual host configuration; no platform offset or system-UI workaround is needed. |
| Compact viewport / large text | All footer actions and sheet options are reachable; no overflow or clipped save state. |
| Return from video/fullscreen | Orientation/system-bar restoration does not leave audio controls underneath navigation. |
| iOS simulator/device if supported and available | Home-indicator safety without unnecessary extra padding on devices with no bottom inset. |

- [ ] Speed, «حفظ», and sleep timer are entirely above Android navigation, including their complete touch targets.
- [ ] Save idle/progress/saved states remain usable; speed selection and timer start/cancel still work.
- [ ] Playback/pause, seeking, next/previous, shuffle/repeat, collapse/back, and reopening the player still work.
- [ ] Tour anchors, artwork transition/swipe, share, summary, and attachments are not displaced or broken.
- [ ] Background still reaches the screen edges; no duplicated safe-area gap or arbitrary Android offset.
- [ ] Targeted tests pass; analyzer, architecture checks, and full-suite results are recorded honestly with any baseline failures separated.
- [ ] Before/after screenshots and device/build/navigation details demonstrate the fix on the reported three-button scenario.

## 7. Evidence and handoff

- Keep the original and derived crop in `images/`; see [image provenance](images/README.md).
- During implementation, add clearly named `after-*` images and record build, device, Android version, navigation mode, logical viewport, and text scale. Never overwrite the original evidence.
- Do not commit signed attachment URLs, account tokens, or credentials.
- After implementation and verification, summarize the change and evidence for GoodDay. Upload results or change task status only when authorized; this planning request does not authorize a GoodDay write.

**Out of scope:** hiding/disabling Android navigation, global system-bar/theme changes without a separately proven host issue, new landscape support, audio logic redesign, unrelated app fixes, or editing BilHikma's player.
