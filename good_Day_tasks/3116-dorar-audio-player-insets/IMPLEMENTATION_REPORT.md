# #3116 · Implementation report

**Task:** [VbGIED](https://www.goodday.work/t/VbGIED) · **Date:** 2026-12-31  
**Outcome:** targeted Dorar player inset fix implemented in code; device verification and automated regression tests are **not completed** in this session.

## Scope / boundary

- Plan/evidence source: `good_Day_tasks/3116-dorar-audio-player-insets/` (this BilHikma checkout).
- Code change applied in Dorar checkout: `/home/kali/Desktop/apps/gitlab/dorar_app` (revision `d4b1e5d` at start, local working copy was clean before this edit).
- No BilHikma application code was changed for this Dorar issue.

## Implemented (Dorar)

File: `lib/features/player/widgets/expanded_player_overlay.dart`

1. **Bottom system inset restored for the expanded player content**
   - Removed `bottom: false` from the existing `SafeArea` inside the full-screen gradient container.
   - The gradient/background remains outside `SafeArea`, so the background can still paint behind system navigation while interactive content is kept inside the usable viewport.
   - This is the smallest layout-boundary fix for the reported three-button Android navigation overlap.

2. **Footer control hit targets hardened**
   - Changed `_BottomIconButton` from `Padding(all:8)` around a 26px icon (~42x42 logical) to a fixed `SizedBox(width:48,height:48)` with centered icon.
   - This applies to the speedometer and sleep-timer footer controls.

3. **Player sheets guarded for bottom inset / constrained height (defensive, not screenshot-confirmed)**
   - Wrapped `_SpeedSheet` and `_TimerSheet` content in `SafeArea(top:false)` + `SingleChildScrollView` with bottom padding.
   - Made the active-timer cancel control a 48x48 `IconButton` with tooltip `إلغاء المؤقت`.
   - Keeps options reachable on smaller heights / large text and avoids modal content sitting under navigation bars.

## Why this matches the reported symptom

The reported screenshot shows the footer (speed/save/timer row) visually covered by Android three-button navigation. The inspected code had `SafeArea(bottom: false)` on the expanded player content and fixed footer spacing (`EdgeInsets.fromLTRB(28,0,28,28)`) after a `Spacer()`. Restoring bottom safe-area ownership addresses the exact overlap boundary without changing playback logic or adding platform-specific offsets.

## Validation performed

| Check | Result |
| --- | --- |
| `dart format lib/features/player/widgets/expanded_player_overlay.dart` (Dorar) | Formatted (clean after second pass). |
| `flutter analyze lib/features/player/widgets/expanded_player_overlay.dart` (Dorar) | 14 existing `info` diagnostics only (deprecated Flutter imports / unnecessary underscores already present in file context); no new errors/warnings introduced by this edit. |
| `flutter_check` (flutter-agent MCP) | **Not run** in this session because no MCP flutter_check call was executed after the edit; should be run before handoff. |
| Targeted/widget tests for expanded player insets | **Not added/run**. No existing `*expanded_player*inset*` tests found in Dorar. |
| Device verification (Android 3-button, gesture nav, compact/large text, iOS home indicator) | **Not run** (no device/runtime session executed). |

## Risks / follow-ups

- The save button (`_SaveButton`) still has no explicit 48x48 minimum size; it was not the clearest clipping point in the screenshot, but it should be checked on device and tightened if needed.
- The expanded player file is already very large (pre-existing architecture/size issues). Fix was intentionally minimal; no refactor/migration performed.
- The modal-sheet changes are defensive; verify they do not alter sheet visuals unexpectedly on devices with zero bottom inset.
- Before release/handoff: run `flutter_check` on the touched file/folder, run Dorar `flutter analyze`, add/run targeted inset widget tests (synthetic bottom padding / `viewPadding`), and capture after-screenshots on three-button + gesture navigation.

## Evidence

- Original task evidence remains in `images/01-reported-audio-player.png` and `images/02-footer-overlap-crop.png`.
- No after-screenshot captured in this session.
- GoodDay status/messages were not changed.
