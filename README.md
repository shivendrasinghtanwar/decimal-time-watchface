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

## Customization

1. Layout style (analog / digital / both)
2. Seconds visibility
3. Standard-time (12-hour) readout
4. Color theme (Classic / Ocean / Slate)

Plus a fixed day-date window (Seiko/Rolex-style cutout) and ambient
mode with simplified, dimmed hands, hub and background.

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

The Galaxy Watch Ultra has no USB port (wireless charging only), so
ADB over Wi-Fi is the only way to sideload. Enable Developer Mode and
Wireless Debugging on the watch (Settings → Developer options), then,
using the pairing code and port the watch's "Wireless debugging"
screen shows:

```bash
adb pair <watch-ip>:<pairing-port> <pairing-code>
adb connect <watch-ip>:<connect-port>
adb install -r watchface/build/outputs/apk/debug/watchface-debug.apk
```

Set it as the active face via long-press on the watch face, then tap
Settings (gear icon) for this face to reach the four customization
options above.
