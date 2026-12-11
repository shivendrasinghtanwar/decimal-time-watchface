# Decimal Time Watch Face Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ship a hand-authored Wear OS Watch Face Format (WFF) decimal-time
watch face for the Galaxy Watch Ultra, with five native customization
options and a fixed day-date window, as a versioned repo pushed to
`github.com/shivendrasinghtanwar`.

**Architecture:** A single-module Gradle Android project with no code
(`hasCode="false"`) — one `res/raw/watchface.xml` declares the entire
face as declarative XML: time math via WFF's expression language,
customization via `UserConfigurations`, and ambient-mode variants via
`<Variant>` overrides.

**Tech Stack:** Watch Face Format (WFF) v2, Android Gradle Plugin, JDK 21,
Android SDK platforms 34–36, `adb`.

**Spec:** `docs/superpowers/specs/2026-12-11-decimal-time-watchface-design.md`
(copied into the repo in Task 1; originally drafted at
`/private/tmp/claude-502/s/828310696436/scratchpad/decimal-time-watchface-design.md`)

## Global Constraints

- Target device: Galaxy Watch Ultra (first-gen), confirmed stable OS
  One UI 8 Watch / Wear OS 6 / API 36.
- No code in the watch face module: `android:hasCode="false"` in the
  manifest, pure XML + resources.
- Ambient mode: respect the ~15%-lit-pixel guideline; layout `BOTH`
  always collapses to hands + date window only in ambient.
- Five customization options, no more, no fewer, for v1: color theme,
  red low-light theme (active + ambient), seconds visibility, layout
  style (analog/digital/both), standard-time readout. Plus the fixed
  day-date window.
- No complications beyond the day-date window. No store submission
  this round.
- Repo: new folder at `/Users/sunny/work/decimal-time-watchface`,
  pushed to `github.com/shivendrasinghtanwar/decimal-time-watchface`.

**Target confirmed as approved: WFF version 4 / minSdk 36 / compileSdk 36**
(matches the spec exactly — no fallback needed). A matching Wear OS
API 36 emulator (`Wear_OS_Large_Round_API36` AVD, system image
`system-images;android-36;android-wear-signed;arm64-v8a`) was installed
and smoke-tested (boots and reaches `sys.boot_completed=1`) specifically
so emulator-based tasks below stay valid at the real target version
instead of needing a lower-version fallback.

## Testing approach (used by every task below)

- **Build check**: `cd /Users/sunny/work/decimal-time-watchface && ./gradlew :watchface:assembleDebug` → `BUILD SUCCESSFUL`, APK at
  `watchface/build/outputs/apk/debug/watchface-debug.apk`.
- **Validator check**: run the WFF schema validator Task 1 wires up;
  zero errors.
- **Emulator visual check**: boot the `Wear_OS_Large_Round_API36` AVD
  headlessly (already running from setup; if restarted:
  `~/Library/Android/sdk/emulator/emulator -avd Wear_OS_Large_Round_API36 -no-window -no-audio -no-boot-anim &`)
  then `~/Library/Android/sdk/platform-tools/adb wait-for-device`,
  `adb install -r watchface/build/outputs/apk/debug/watchface-debug.apk`,
  set it as active face via `adb shell am broadcast` or the emulator's
  watch-face picker, then
  `adb exec-out screencap -p > /tmp/wf-screenshot.png`. Note the real
  wall-clock time at capture, compute the expected decimal-time values
  and hand angles for that instant from the formulas in Task 3, and
  visually confirm the screenshot matches (read the PNG, check hand
  positions/digit values against the computed expectation).
- **Physical device check** (only Tasks 2 and 9 — everything else is
  emulator-verified): ask the human partner to enable Developer Mode +
  Wireless Debugging on the watch, run
  `adb connect <watch-ip>:<port>` then `adb install -r <apk>`, and
  report back what they observe. Do not proceed past a physical-device
  gate until they confirm.

## Review Focus

- **Midnight/day rollover**: `[SECONDS_IN_DAY]` resetting to 0 must not
  make any hand jump backward or the date window show the wrong day —
  test at a time close to real midnight, or by reasoning through the
  formulas at `SECONDS_IN_DAY = 86399` vs `0`.
- **Single-digit date/day values**: `[DAY]` on the 1st–9th of the month
  must render unpadded (e.g. "5", not "05") per the spec's styling
  choice — verify explicitly, not just on a double-digit day.
- **All four `layout_style` combinations interacting with `show_seconds`
  and `show_standard_time`**: e.g. `DIGITAL` + `show_seconds=FALSE` must
  not leave an empty gap where the seconds digits were — verify at
  least one toggle combination per layout mode, not just the defaults.
- **Ambient entry while `red_theme=TRUE`**: confirm the red override
  still applies in ambient (not just interactive) — this is the exact
  risk the spec flagged for this mechanism.
- **Samsung Settings UI exposing all three `UserConfiguration` types**,
  not just the one tested in Task 2's smoke test — Task 2 only proves
  `BooleanConfiguration` renders; `ListConfiguration` and
  `ColorConfiguration` are separate element types and should each get
  at least one physical-device confirmation before Task 9's final pass
  is treated as a rubber stamp.

---

### Task 1: Repo scaffold, build pipeline, and validator

**Files:**
- Create: `settings.gradle.kts`, `build.gradle.kts` (root)
- Create: `watchface/build.gradle.kts`
- Create: `watchface/src/main/AndroidManifest.xml`
- Create: `watchface/src/main/res/raw/watchface.xml` (minimal: one
  `<WatchFace width="450" height="450"><Scene>` containing a single
  solid-color background `Group`, nothing else yet)
- Create: `watchface/src/main/res/xml/watch_face_info.xml`
- Create: `watchface/src/main/res/values/strings.xml`
- Create: `.gitignore`, `README.md`
- Create: `docs/superpowers/specs/2026-12-11-decimal-time-watchface-design.md`
  (copy of the approved spec)
- Create: `docs/superpowers/plans/2026-12-11-decimal-time-watchface.md`
  (copy of this plan)

**Interfaces:**
- Produces: a buildable module at path `watchface/`, manifest with
  `android:hasCode="false"` and
  `<property android:name="com.google.wear.watchface.format.version" android:value="4" />`,
  `minSdk 36`, `compileSdk 36`. Later tasks add to
  `res/raw/watchface.xml`'s `<Scene>` and declare `UserConfigurations`
  there — this task creates that file and its root structure only.

- [ ] **Step 1: Create the Gradle project files** (settings.gradle.kts,
  root build.gradle.kts, `watchface/build.gradle.kts` using the
  `com.android.application` plugin with Kotlin disabled, minSdk 36,
  compileSdk 36, matching the layout of Google's
  `android/wear-os-samples` `WatchFaceFormat/SimpleAnalog` sample).
- [ ] **Step 2: Create `AndroidManifest.xml`** with `hasCode="false"`,
  the `com.google.android.wearable.standalone` meta-data set `true`,
  and the format-version property set to `4`.
- [ ] **Step 3: Create the minimal `watchface.xml`** — a 450x450
  `WatchFace` with a `Scene` containing one `Group` named
  `g_background` filled with a placeholder solid color.
- [ ] **Step 4: Create `watch_face_info.xml` and `strings.xml`** with a
  placeholder preview reference and the face's display name
  ("Decimal Time").
- [ ] **Step 5: Run the build check.**

Run: `./gradlew :watchface:assembleDebug`
Expected: `BUILD SUCCESSFUL`, APK produced.

- [ ] **Step 6: Locate and wire up Google's WFF schema validator**
  (per `developer.android.com/training/wearables/wff` tooling
  references) as a script or Gradle task; document the exact
  invocation in `README.md`.
- [ ] **Step 7: Run the validator check against the minimal face.**

Expected: zero errors reported.

- [ ] **Step 8: `git init`, write `.gitignore` (standard Android/Gradle
  ignores), `git add`, commit.**
- [ ] **Step 9: Create the GitHub repo and push.**

Run: `gh repo create shivendrasinghtanwar/decimal-time-watchface --private --source=. --remote=origin --push`
(use `--private` for now; flip to public later when ready to share)

---

### Task 2: Physical-device risk gate — does Samsung expose `BooleanConfiguration`?

**Files:**
- Modify: `watchface/src/main/res/raw/watchface.xml` (add one temporary
  `BooleanConfiguration`, remove it again at the end of this task once
  the risk is cleared — this task's XML addition does not survive into
  Task 3)

**Interfaces:**
- Consumes: `g_background` Group from Task 1.
- Produces: nothing persisted — this task only produces a go/no-go
  answer. If the answer is "no," stop and bring it back to the human
  partner before any later task proceeds, since all five v1
  customization options depend on this working.

- [ ] **Step 1: Add a temporary `UserConfigurations` block** with one
  `BooleanConfiguration id="debug_toggle" defaultValue="FALSE"`, and
  wrap `g_background`'s fill color so it's one color when FALSE and a
  visibly different color when TRUE.
- [ ] **Step 2: Build check**, then **validator check**.
- [ ] **Step 3: Physical device check (ask the human partner).** Build
  the APK, ask them to sideload it per the Testing Approach section,
  open the watch's long-press → Settings for this face, and report
  whether a toggle appears and whether switching it changes the
  background color on the actual hardware.
- [ ] **Step 4: Gate.** If confirmed working: remove the temporary
  `debug_toggle` configuration and revert `g_background` to the plain
  Task-1 state, commit ("chore: clear Samsung WFF config risk"), and
  continue to Task 3. If not confirmed: stop, do not proceed to any
  later task, and report back for a design-level decision (this would
  mean the native-settings-UI approach doesn't work on this device,
  which breaks a core goal of the spec).

---

### Task 3: Decimal time core — hands, digital readout, layout style

**Files:**
- Modify: `watchface/src/main/res/raw/watchface.xml`

**Interfaces:**
- Consumes: `g_background` from Task 1.
- Produces: `UserConfiguration id="layout_style"` (`ListConfiguration`,
  options `"ANALOG"` / `"DIGITAL"` / `"BOTH"`, default `"ANALOG"`);
  Groups `g_hands` (containing `g_hand_hour`, `g_hand_minute`,
  `g_hand_second`) and `g_digital` (containing digit text elements),
  each conditioned on `[CONFIGURATION.layout_style]`. Later tasks
  (seconds visibility, standard-time, color theme, red theme, ambient)
  all reference these group and configuration names — do not rename
  them.

- [ ] **Step 1: Add `layout_style` to `UserConfigurations`** as
  described above.
- [ ] **Step 2: Add `g_hands` with three hand sub-groups**, each
  rotated via a `<Transform target="angle" value="...">` using these
  exact formulas (from the spec, derived from first principles — this
  is what fixes the reference face's inversion bug):
  - `g_hand_hour`: `angle = [SECONDS_IN_DAY] / 86400 * 360`
  - `g_hand_minute`: `angle = ([SECONDS_IN_DAY] % 8640) / 8640 * 360`
  - `g_hand_second`: `angle = ([SECONDS_IN_DAY] % 86.4) / 86.4 * 360`
  Condition `g_hands`'s visibility on
  `[CONFIGURATION.layout_style] != "DIGITAL"`.
- [ ] **Step 3: Add `g_digital` with three digit-pair text elements**,
  each driven by:
  - Hours: `numberFormat("00", floor([SECONDS_IN_DAY] / 8640))`
  - Minutes: `numberFormat("00", floor(([SECONDS_IN_DAY] % 8640) / 86.4))`
  - Seconds: `numberFormat("00", floor(([SECONDS_IN_DAY] % 86.4) / 0.864))`
  Condition `g_digital`'s visibility on
  `[CONFIGURATION.layout_style] != "ANALOG"`.
- [ ] **Step 4: Build check, validator check.**
- [ ] **Step 5: Emulator visual check at three points**: with
  `layout_style` set to each of `ANALOG`, `DIGITAL`, `BOTH` (set via
  `adb shell` config override or the emulator's companion settings —
  discover the exact mechanism from the WFF docs' testing guidance and
  note it in `README.md` for reuse in later tasks), confirm hands/digits
  render in the right group for each mode and that the hour hand sits
  at the correct position for the time of capture (compute expected
  angle from the formula above and the real wall-clock time).
- [ ] **Step 6: Midnight-rollover check (Review Focus).** Reason
  through (no need to wait for real midnight) the three hand formulas
  and the digital-readout formulas at `[SECONDS_IN_DAY] = 86399` versus
  `[SECONDS_IN_DAY] = 0`: confirm every formula lands at (or within one
  tick of) `angle = 0` / `00:00:00` at rollover, with no backward jump
  or modulo-by-zero/negative result. If the emulator's clock can be
  nudged near real midnight during this task, confirm it visually too;
  otherwise the arithmetic check is sufficient.
- [ ] **Step 7: Physical device check (ask the human partner) —
  `ListConfiguration` (Review Focus).** Build the APK with
  `layout_style` present, ask them to sideload it and confirm the
  three-option list actually appears and is selectable in Samsung's
  Settings UI for this face (not just the `BooleanConfiguration`
  already cleared in Task 2). If it doesn't render correctly, stop and
  report back before Task 6 builds `ColorConfiguration` on the same
  assumption.
- [ ] **Step 8: Commit** ("feat: decimal time core — hands, digital
  readout, layout style").

---

### Task 4: Display toggles — seconds visibility and standard-time readout

**Files:**
- Modify: `watchface/src/main/res/raw/watchface.xml`

**Interfaces:**
- Consumes: `g_hand_second`, `g_digital`'s seconds digit element,
  `layout_style` from Task 3.
- Produces: `UserConfiguration id="show_seconds"` (`BooleanConfiguration`,
  default `TRUE`); `UserConfiguration id="show_standard_time"`
  (`BooleanConfiguration`, default `FALSE`); Group `g_standard_time`
  (a small text element showing conventional 24h time, independent of
  `layout_style`).

- [ ] **Step 1: Add `show_seconds`.** Condition `g_hand_second` and the
  digital seconds element on `[CONFIGURATION.show_seconds] == "TRUE"`,
  combined with their existing `layout_style` condition from Task 3 —
  when `FALSE`, hide the seconds hand/digits without leaving a visible
  gap (verify this explicitly, per Review Focus).
- [ ] **Step 2: Add `show_standard_time` and `g_standard_time`** — a
  small text element elsewhere on the dial (position left to the
  builder) showing standard 24h time via normal `[HOUR_0_23]`/`[MINUTE]`
  expressions, conditioned on `[CONFIGURATION.show_standard_time] == "TRUE"`.
- [ ] **Step 3: Build check, validator check.**
- [ ] **Step 4: Emulator visual check** for: `show_seconds=FALSE` under
  each of `layout_style` ANALOG/DIGITAL/BOTH (three checks, per Review
  Focus); `show_standard_time=TRUE` showing correct time matching the
  capture instant.
- [ ] **Step 5: Commit** ("feat: seconds visibility and standard-time
  readout toggles").

---

### Task 5: Day-date window

**Files:**
- Modify: `watchface/src/main/res/raw/watchface.xml`

**Interfaces:**
- Consumes: none from prior tasks (independent feature).
- Produces: Group `g_date_window` — always visible, no configuration
  attached.

- [ ] **Step 1: Add `g_date_window`** — a bordered/recessed rectangle
  positioned at 3 o'clock, containing text driven by
  `[DAY_OF_WEEK_S]` (3-letter day abbreviation) and `[DAY]` (unpadded
  date number — confirm it does NOT zero-pad, per Review Focus).
- [ ] **Step 2: Build check, validator check.**
- [ ] **Step 3: Emulator visual check** on two different days if
  feasible (or reason through the expected string for the capture
  day), explicitly confirming a single-digit date (1st–9th of the
  month, or the nearest available) renders without a leading zero.
- [ ] **Step 4: Commit** ("feat: day-date window").

---

### Task 6: Color theme

**Files:**
- Modify: `watchface/src/main/res/raw/watchface.xml`

**Interfaces:**
- Consumes: `g_background`, `g_hands`, `g_digital`, `g_date_window`
  from prior tasks (all need their tint driven by the active theme).
- Produces: `UserConfiguration id="color_theme"`
  (`ColorConfiguration`, option ids `"0"`/`"1"`/`"2"` named "Classic" /
  "Ocean" / "Slate" — exact RGB values left to the builder, placeholder
  palettes now, refined visually later per the spec), referenced as
  `[CONFIGURATION.color_theme.0]` / `.1` / `.2` for a given option's
  colors.

- [ ] **Step 1: Add `color_theme`** with three `ColorOption` entries,
  each listing a small palette (background, hand/digit, accent colors).
- [ ] **Step 2: Wire every colored element's `tintColor`/fill to
  reference the active option's colors** via the configuration
  expression.
- [ ] **Step 3: Build check, validator check.**
- [ ] **Step 4: Emulator visual check** cycling through all three
  theme options, confirming each element recolors correctly.
- [ ] **Step 5: Commit** ("feat: color theme configuration").
- [ ] **Step 6: Physical device check (ask the human partner)** —
  confirm `ColorConfiguration` (not just `BooleanConfiguration` from
  Task 2) actually surfaces in Samsung's Settings UI, per Review Focus.
  If it doesn't, stop and report back before Task 7 builds the more
  complex red-theme mechanism on the same assumption.

---

### Task 7: Red low-light theme (active + ambient override)

**Files:**
- Modify: `watchface/src/main/res/raw/watchface.xml`

**Interfaces:**
- Consumes: every colored element wired in Task 6.
- Produces: `UserConfiguration id="red_theme"` (`BooleanConfiguration`,
  default `FALSE`).

- [ ] **Step 1: Add `red_theme`.**
- [ ] **Step 2: For every element whose color Task 6 wired to
  `color_theme`, change the expression to check `red_theme` first**:
  when `[CONFIGURATION.red_theme] == "TRUE"`, use a fixed red/dark-red
  value regardless of `color_theme`; otherwise fall back to the Task 6
  expression. This must apply in the element's normal (interactive)
  attribute, not inside an `AMBIENT`-only `<Variant>` — it's independent
  of display mode (confirmed with the user: active + ambient both).
- [ ] **Step 3: Build check, validator check.**
- [ ] **Step 4: Emulator visual check**: `red_theme=TRUE` with
  `color_theme` set to each of the three options — confirm red wins
  every time (precedence, per the spec's decision).
- [ ] **Step 5: Commit** ("feat: red low-light theme").

*(The ambient-mode half of this check — confirming red persists after
entering ambient — happens in Task 8, once ambient variants exist to
enter.)*

---

### Task 8: Ambient mode

**Files:**
- Modify: `watchface/src/main/res/raw/watchface.xml`

**Interfaces:**
- Consumes: all groups from Tasks 3–7.
- Produces: `<Variant mode="AMBIENT">` overrides on every group.

- [ ] **Step 1: Add ambient overrides** dimming/simplifying each group
  to respect the ~15%-lit-pixel guideline.
- [ ] **Step 2: Add the `layout_style == "BOTH"` ambient collapse
  rule**: when in ambient mode, force `g_digital` and
  `g_standard_time` to hidden regardless of their active-mode
  configuration, leaving only `g_hands` and `g_date_window` visible.
- [ ] **Step 3: Build check, validator check.**
- [ ] **Step 4: Emulator visual check**: trigger ambient mode (via the
  emulator's extended controls or `adb shell` — document the exact
  command found), confirm the `BOTH`-layout collapse rule, and confirm
  `red_theme=TRUE` still renders red once in ambient (the Review Focus
  item for this mechanism, and the one piece of Task 7 that couldn't be
  checked there).
- [ ] **Step 5: Commit** ("feat: ambient mode variants").

---

### Task 9: Store-readiness polish and final physical-device acceptance

**Files:**
- Create: `watchface/src/main/res/drawable/ic_launcher.xml` (or `.png`)
- Create: `watchface/src/main/res/drawable/preview.png`
- Modify: `watchface/src/main/res/xml/watch_face_info.xml` (real
  preview/icon references)
- Modify: `README.md` (usage, build, and sideload instructions)

**Interfaces:**
- Consumes: the finished face from Tasks 1–8.
- Produces: nothing new consumed by later tasks — this is the last one.

- [ ] **Step 1: Add a centered, circular placeholder icon** (per Play
  Console's watch-face icon rule) and a 1:1 preview image (no device
  frame, per the spec's publishing-readiness notes).
- [ ] **Step 2: Fill in real `watch_face_info.xml` metadata**
  (preview/icon references, category).
- [ ] **Step 3: Write `README.md`** covering what the project is, the
  build command, the sideload command, and a list of the five
  customization options.
- [ ] **Step 4: Build check, validator check.**
- [ ] **Step 5: Physical device check (ask the human partner)** — full
  acceptance pass on the real Galaxy Watch Ultra: confirm every one of
  the five customization options appears and works in the Settings UI,
  the day-date window shows correctly, and ambient mode (with and
  without `red_theme`) looks right.
- [ ] **Step 6: Commit and push** ("chore: store-readiness polish").
