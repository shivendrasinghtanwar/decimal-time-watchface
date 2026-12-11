# Decimal Time Watch Face for Galaxy Watch Ultra — Design

Date: 2026-12-11

## Intent & why

Build a custom, open-source Wear OS Watch Face Format (WFF) watch face
that displays true decimal time (10 decimal hours/day, 100 decimal
minutes/hour, 100 decimal seconds/minute) on a Samsung Galaxy Watch
Ultra (first-gen).

Motivation: the closest existing option — the Facer community face
"Decimal Time" by ned-ludd — has an inverted hour-hand orientation and
offers no customization, and using it at all means running it through
Facer's app (ads unless paying for Premium). This project fixes the
orientation bug from first principles, adds real user-facing
customization, and is owned/versioned by the author instead of living
inside a third-party platform.

## Goals

- Correct, true decimal-time display: 10/100/100 subdivision, analog
  hands and/or digital readout, hour-hand orientation derived correctly
  (not copied from the buggy reference face).
- Multiple real customization options exposed through the watch's
  native face-settings UI (long-press → Settings), not a companion app:
  1. Color theme (a few preset palettes)
  2. Red low-light / night theme
  3. Seconds visibility (show/hide)
  4. Layout style: analog / digital / both
  5. Standard-time readout (optional small 24h-time text alongside
     decimal time)
- A day-date window: day-of-week abbreviation + date number, styled as
  a classic Seiko/Rolex cutout window. Fixed for now (not user-swappable
  — other complications explicitly deferred).
- Lives as a clean, buildable, versioned Gradle project, hosted at
  `github.com/shivendrasinghtanwar/<repo-name>`.
- No ads, no subscription, no third-party companion app required to
  run on the watch.
- Buildable and testable headlessly (`gradlew` + `adb`) so iteration
  doesn't require a GUI tool.
- Structured so a later Google Play Console submission (Wear OS form
  factor) needs no rework.

## Non-goals (v1)

- No complications beyond the fixed day-date window.
- No actual store submission this round — v1 stops at a sideload-tested,
  store-ready build. Publishing is a deliberate later step.
- No chasing broad cross-device compatibility with older Wear OS
  watches — targeted squarely at the Galaxy Watch Ultra's confirmed
  current OS.
- No Watch Face Studio GUI project file — authored as hand-written WFF
  XML in a plain Gradle module, so it's scriptable and diffable in git.

## Anti-goals

- Don't recreate Facer's trap: no ads, no required companion app, no
  vendor lock-in.
- Don't let "customizable" become scope creep — ship the five agreed
  options plus the date window, not an unbounded settings menu.
- Don't diverge from the official WFF schema in ways that would fail
  Google's WFF validator or Play Console review later.

## Constraints

- **Target device & OS**: Galaxy Watch Ultra (first-gen). Confirmed
  current stable OS is One UI 8 Watch / Wear OS 6 / API 36. One UI 9
  Watch (Wear OS 7/API 37) is rolling out to other models but not yet
  confirmed stable on this one — targeting it now would risk an install
  failure.
  → **WFF schema version 4, minSdk 36, compileSdk 36.**
- **No code**: WFF requires `android:hasCode="false"` in the manifest —
  everything is declarative XML + resources, no Kotlin/Java.
- **Ambient-mode power budget**: roughly 15% of pixels lit in ambient
  mode, per Wear OS App Quality guidelines.
- **Local tooling**: Android SDK platforms 34/35/36 and build-tools
  36.1.0 already installed at `~/Library/Android/sdk`; `adb` present
  there but not on `PATH`; Java 21 available; `gh` authenticated as
  `shivendrasinghtanwar`. No Watch Face Studio installed — not needed,
  since the raw-XML/Gradle route is fully scriptable without it.
- **On-device testing**: building and validating the XML/APK can happen
  headlessly, but actually sideloading onto the physical watch needs
  the watch in developer mode with wireless debugging enabled, paired
  over `adb` — a step only the user can do.

## Approaches considered

1. **Native Watch Face Format (WFF), hand-authored XML — chosen.**
   Declarative, no code. Directly fixes both complaints: the hand
   orientation is a correctly-derived angle formula, and customization
   is native `UserConfigurations` rendered by the OS's own settings UI.
   Zero ongoing cost, no ads, produces a genuine versionable repo.
2. **Native Kotlin/Compose Wear OS watch face app**
   (`androidx.wear.watchface`). Full programmatic control, but real
   app complexity (lifecycle, canvas drawing, a hand-built settings
   Activity) for a feature set that's mostly time math and a handful
   of toggles — ruled out as unneeded complexity for this scope.
3. **Facer community face.** Fastest to publish, but customization is
   bounded by Facer's Creator engine, distribution requires their app
   (ads unless Premium), and it isn't really independent, hostable
   software — ruled out, it's the thing being replaced.

## The how, as decided

- **Repo**: new folder under `/Users/sunny/work/`, proposed name
  `decimal-time-watchface` (my call — easy to rename before first
  push), git-initialized, pushed to
  `github.com/shivendrasinghtanwar/decimal-time-watchface`.
- **Project layout**: mirrors Google's official WFF sample
  (`android/wear-os-samples`, `WatchFaceFormat/SimpleAnalog`) — a plain
  Gradle module using the `com.android.application` plugin with Kotlin
  disabled, manifest declaring `hasCode="false"` and
  `com.google.wear.watchface.format.version = 4`, the face itself in
  `res/raw/watchface.xml`.
- **Decimal time math**: computed purely via WFF's native expression
  language against `[SECONDS_IN_DAY]` — confirmed to support `%`
  (modulo, including float remainder), `floor()`, and `numberFormat()`
  for zero-padded digits. No code layer. Derived formulas:
  - Decimal hour hand: `angle = [SECONDS_IN_DAY] / 86400 * 360`
  - Decimal minute hand: `angle = ([SECONDS_IN_DAY] % 8640) / 8640 * 360`
  - Decimal second hand: `angle = ([SECONDS_IN_DAY] % 86.4) / 86.4 * 360`
  - Digital readout: three `numberFormat("00", floor(...))` expressions
    for decimal H:M:S
  - These are derived from first principles (not copied from the
    reference face), which is what fixes the orientation bug.
- **Customization options (v1)**, all via native `UserConfigurations`
  (no companion app):
  1. Color theme — `ColorConfiguration` with a few preset palettes.
  2. Red low-light theme — works in **both active and ambient display**
     (confirmed with the user — this is for genuine night-vision use
     while actively looking at the watch, like Samsung's own Night
     Mode or dive-watch red lighting, not just the dimmed AOD state).
     Implemented as a `BooleanConfiguration` (`red_theme`) read via
     `[CONFIGURATION.red_theme]` inside a `<Condition>`/expression on
     every color-bearing attribute, so it overrides the active
     `ColorConfiguration` palette uniformly across both the interactive
     rendering and the `<Variant mode="AMBIENT">` branch — not just a
     mode-scoped tweak. This is a bigger mechanism than a single
     ambient variant: every colored element needs its tint driven by
     an expression that checks `red_theme` first and falls back to the
     selected palette otherwise, in both states. **Flagged risk**:
     this exact conditional-coloring pattern (config-driven override
     composed across both display modes) wasn't found verbatim in an
     official sample — the `<Condition>`/`[CONFIGURATION.id]` mechanism
     and `<Variant mode="AMBIENT">` are each independently confirmed,
     but combining them this way needs empirical verification once
     building.
  3. Seconds visibility — `BooleanConfiguration` toggling the seconds
     hand/digits group.
  4. Layout style — `ListConfiguration`: analog / digital / both.
  5. Standard-time readout — `BooleanConfiguration` toggling a small
     24h-time text element.
- **Day-date window**: fixed, not user-configurable. Uses plain
  expression tokens `[DAY_OF_WEEK_S]` (3-letter day abbreviation) and
  `[DAY]` (unpadded date number) — no `ComplicationSlot`, no permission,
  same mechanism family as the time expressions. Rendered as a small
  bordered/recessed rectangle group positioned at 3 o'clock, styled to
  read as a physical cutout window (shadow/inset coloring) rather than
  flat text on the dial.
- **Ambient mode**: a full `<Variant mode="AMBIENT">` override set on
  each visual group — dimmed/simplified to respect the ~15%-lit-pixel
  guideline. When layout = "both" (analog + digital together), ambient
  mode always collapses to analog hands + date window only, regardless
  of the active-mode layout choice — showing hands, digits, seconds,
  standard time, and the date window all at once in ambient would blow
  well past the pixel budget, and hands alone read better at a glance
  anyway. (My call — flag if you'd rather ambient preserve the digital
  readout instead.)
- **Color theme + red low-light theme precedence**: the red-theme
  toggle is an independent override that wins over whichever color
  palette is selected, in both active and ambient display — turning it
  on recolors the face red everywhere regardless of the active
  `ColorConfiguration` choice; turning it off reverts to that palette.
  (My call on precedence; active+ambient scope confirmed with user.)
- **Build/test loop**: `./gradlew assembleDebug` headlessly;
  `adb install` to the paired watch (requires the user to enable
  developer mode + wireless debugging once); `adb logcat` filtered to
  the watchface runtime process for expression errors; Google's
  open-source WFF validator run before calling anything done.
- **Publishing readiness (not executed this round)**: there's only one
  real pipeline now — Google Play Console with Wear OS added as a form
  factor ($25 one-time registration fee); Galaxy Store surfaces
  Play-published Wear OS apps rather than running a separate submission.
  Icon must be a centered circular image, screenshots 1:1 with no
  device frame. The project will include icon/metadata placeholders
  from the start so this needs no structural rework later, but the
  actual submission is deferred.

## What's left to the builder

- Exact color values for the theme presets (placeholder palettes to
  start, refine visually once previewing on-device).
- Exact dial layout, typography, and tick-mark styling (visual design —
  iterate once there's an on-device preview).
- Confirming the final repo name before first push.
- Verifying the config-driven red-theme coloring mechanism (active +
  ambient) actually compiles and renders as expected (flagged risk
  above).
- Writing `watch_face_info.xml` metadata, a preview image, and an app
  icon placeholder.

## Open risk: does Samsung's One UI Watch render WFF UserConfigurations?

Google's WFF docs confirm `BooleanConfiguration`/`ListConfiguration`/
`ColorConfiguration` are part of the standard since Wear OS 4, rendered
by the stock watch-face editor's settings UI — but nothing found
confirms Samsung's One UI Watch skin surfaces these the same way on the
Galaxy Watch Ultra specifically (Samsung's skin has deviated from AOSP
watch-face-picker behavior before). A wrong assumption here would
undermine all five customization options at once, not just one.

Mitigation (my call, not asking you to decide this — it's an
engineering risk, not a product one): build and sideload the smallest
possible test face first — one `BooleanConfiguration` toggling a single
color — and confirm it actually appears in the watch's long-press
Settings before investing in the full feature set. This becomes step
one of the implementation plan rather than something discovered at the
end.
