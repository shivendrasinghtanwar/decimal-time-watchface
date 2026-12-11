# Decimal Time Watch Face

A custom Wear OS Watch Face Format (WFF) watch face for the Samsung
Galaxy Watch Ultra, showing true decimal time: 10 decimal hours per
day, 100 decimal minutes per hour, 100 decimal seconds per minute.

Built as hand-authored, declarative WFF XML — no Kotlin/Java code
(`android:hasCode="false"` is required by the format). See
[`docs/superpowers/specs/2026-12-11-decimal-time-watchface-design.md`](docs/superpowers/specs/2026-12-11-decimal-time-watchface-design.md)
for the full design and
[`docs/superpowers/plans/2026-12-11-decimal-time-watchface.md`](docs/superpowers/plans/2026-12-11-decimal-time-watchface.md)
for the implementation plan.

## Customization (in progress — see the plan for status)

1. Color theme (preset palettes)
2. Red low-light theme (active + ambient)
3. Seconds visibility
4. Layout style (analog / digital / both)
5. Standard-time readout

Plus a fixed day-date window (Seiko/Rolex-style cutout).

## Build

```bash
./gradlew :watchface:assembleDebug
```

Produces `watchface/build/outputs/apk/debug/watchface-debug.apk`.

## Validate

```bash
./validate-watchface.sh
```

Runs Google's official WFF schema validator (`tools/wff-validator.jar`,
from the [google/watchface](https://github.com/google/watchface)
releases) against `watchface/src/main/res/raw/watchface.xml`, checked
for format version 4.

## Test on an emulator

```bash
~/Library/Android/sdk/emulator/emulator -avd Wear_OS_Large_Round_API36 -no-window -no-audio -no-boot-anim &
adb wait-for-device
adb install -r watchface/build/outputs/apk/debug/watchface-debug.apk
```

Then set it as the active face via the emulator's watch face picker.

## Sideload onto the Galaxy Watch Ultra

Enable Developer Mode and Wireless Debugging on the watch, then:

```bash
adb connect <watch-ip>:<port>
adb install -r watchface/build/outputs/apk/debug/watchface-debug.apk
```

Set it as the active face via long-press on the watch face, and find
the customization options under Settings for this face.
