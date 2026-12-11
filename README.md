# Decimal Time Watch Face

A free, open-source Wear OS Watch Face Format (WFF) watch face showing
true decimal time: 10 decimal hours per day, 100 decimal minutes per
hour, 100 decimal seconds per minute — alongside a normal 12/24-hour
analog or digital display, your choice.

Built and tested on a Samsung Galaxy Watch Ultra, but it's plain WFF
XML with no device-specific code, so it should run on any Wear OS
watch that supports Watch Face Format version 4 (see
[Requirements](#requirements)).

Built as hand-authored, declarative WFF XML — no Kotlin/Java code at
all (`android:hasCode="false"` is required by the format itself). See
[`docs/superpowers/specs/2026-12-11-decimal-time-watchface-design.md`](docs/superpowers/specs/2026-12-11-decimal-time-watchface-design.md)
for the full design and
[`docs/superpowers/plans/2026-12-11-decimal-time-watchface.md`](docs/superpowers/plans/2026-12-11-decimal-time-watchface.md)
for the implementation plan.

## What is decimal time?

Decimal time divides the day using powers of ten throughout, instead
of the mix of 24, 60, and 60 we normally use:

- 1 day = **10 decimal hours**
- 1 decimal hour = **100 decimal minutes**
- 1 decimal minute = **100 decimal seconds**

That's 100,000 decimal seconds in a day, versus 86,400 standard
seconds — so the units don't line up 1:1 with the ones on a normal
clock:

| Decimal unit | Equal to (standard time) |
|---|---|
| 1 decimal hour | 2.4 standard hours (144 standard minutes) |
| 1 decimal minute | 1.44 standard minutes (86.4 standard seconds) |
| 1 decimal second | 0.864 standard seconds |

Midnight is still `0.00.00`, but noon — the middle of the day — falls
at exactly `5.00.00` decimal, since 10 decimal hours span the full 24
standard hours and noon is halfway through the day either way.

### A bit of history

This isn't a new idea invented for this app. France actually tried to
make this the law of the land during the French Revolution, as part
of the same rationalizing push that gave the world the metric system.
The French Republican government officially adopted decimal time on
24 November 1793, and for a while it was mandatory: clockmakers
produced real decimal clocks and watches (some with both a decimal
dial and a small standard-time dial together — a few survive today in
museums, including the Musée Carnavalet in Paris), and official
documents were dated and timed using it.

It didn't last. Manufacturing enough decimal clocks and retraining
everyone's sense of time proved impractical, and the public largely
ignored it in favor of the clocks they already had. Mandatory use was
suspended on 7 April 1795 (18 Germinal, Year III, in the Revolutionary
calendar itself), and decimal time quietly faded out along with it,
though it was never formally abolished outright.

Decimal time has come back as a hobbyist curiosity ever since —
there's no practical case for switching modern life over to it, but
the clean math (everything in powers of ten, like the rest of the
metric system) has kept it appealing to tinkerers. This watch face is
exactly that: a fun, working revival of the French Revolutionary
system on a modern smartwatch, not a serious proposal to replace your
normal clock. That's also why it shows standard time alongside it —
decimal time here is a feature to enjoy, not a replacement to adapt
to.

## Features

- Analog hands showing decimal time (10 decimal hours/rotation), with
  Roman-numeral hour markers and minute ticks
- Optional digital decimal readout, and an optional standard
  12h/24h-time readout in its own boxed window (mirroring the date
  window)
- Toggleable layout: analog only, digital only, or both at once
- Toggleable seconds hand
- Toggleable 24-hour vs 12-hour format for the standard-time readout
- Three color themes (Classic / Ocean / Slate)
- A day-date window (Seiko/Rolex-style cutout)
- A proper ambient (always-on-display) mode: dimmed/simplified hands
  with the lume still visible, white hour markers at a reduced size,
  and the date window hidden

## Requirements

**On the watch:**
- Wear OS with Watch Face Format v4 support. In practice this means
  Wear OS 4+ devices, or Samsung Galaxy Watch4/5/6/Ultra running One
  UI Watch 5+. Older watches that predate WFF cannot run this face.
- Developer options and Wireless (or USB) debugging enabled —
  Settings → About watch → tap "Software version" repeatedly to
  unlock Developer options, then enable Debugging there.

**On your computer:**
- A JDK (17 or newer)
- The Android SDK, with `platform-36` and `build-tools` installed —
  easiest via [Android Studio](https://developer.android.com/studio),
  or just the
  [command-line tools](https://developer.android.com/studio#command-tools)
  if you don't want the full IDE
- `adb` (comes with the Android SDK's `platform-tools`)
- No separate Gradle install needed — this repo includes the Gradle
  wrapper (`./gradlew`)

## Get the code

```bash
git clone https://github.com/shivendrasinghtanwar/decimal-time-watchface.git
cd decimal-time-watchface
```

Point Gradle at your SDK by creating `local.properties` (gitignored,
machine-specific) in the repo root:

```
sdk.dir=/path/to/your/Android/sdk
```

On macOS this is typically `/Users/<you>/Library/Android/sdk`; on
Linux, `~/Android/Sdk`; on Windows, `C:\Users\<you>\AppData\Local\Android\Sdk`.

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
releases, included in this repo) against
`watchface/src/main/res/raw/watchface.xml`, checked for format
version 4. Worth running after any XML edit — it catches schema
mistakes long before you'd see them on a real device.

## Install on your watch

First confirm your computer can see the watch:

```bash
adb devices
```

**If your watch has a USB/charging cradle that supports data** (most
non-Samsung Wear OS watches), plug it in and skip straight to the
install command below.

**If your watch is wireless-debugging only** (e.g. the Galaxy Watch
Ultra, which has no data-capable USB port), pair over Wi-Fi first:
open Settings → Developer options → Wireless debugging on the watch,
and use the pairing code/port it shows you:

```bash
adb pair <watch-ip>:<pairing-port> <pairing-code>
adb connect <watch-ip>:<connect-port>
```

Both the pairing code and the connect port are shown fresh each time
you open that screen, and the pairing session can time out after
roughly 10-20 minutes of use — if `adb devices` stops showing the
watch, just redo the pair/connect step with a new code from the
watch's screen.

Then, either way:

```bash
adb install -r watchface/build/outputs/apk/debug/watchface-debug.apk
```

## Apply the watch face

1. Long-press the current watch face on the watch itself. This opens
   a quick-switcher carousel of your favorited faces with a
   **Customise** button underneath.
2. Swipe to the end of that carousel and tap the **+** (add more watch
   faces) button. A freshly sideloaded face usually does **not**
   appear in the quick carousel yet — that list is a favorites
   shortcut, not every installed face — but it is always reachable
   from this fuller gallery, under "My watch faces."
3. Find **Decimal Time** and tap it to apply.
4. Long-press again and tap **Customise** to reach the settings below.

## Customization

Reachable via long-press → Customise on the applied face:

1. **Layout** — Analog / Digital / Both
2. **Show Seconds** — toggles the seconds hand/digit
3. **Standard Time** — toggles the 12/24-hour readout window
4. **24-Hour Format** — switches that readout between 12-hour and
   24-hour digits
5. **Color Theme** — Classic / Ocean / Slate

## Test on an emulator (optional, in place of a physical watch)

```bash
~/Library/Android/sdk/emulator/emulator -avd Wear_OS_Large_Round_API36 -no-window -no-audio -no-boot-anim &
adb wait-for-device
adb install -r watchface/build/outputs/apk/debug/watchface-debug.apk
```

Then apply it via the emulator's watch face picker, same as above.
Note: the stock Wear OS emulator image is flakier than real hardware
at re-discovering a sideloaded WFF face after a reinstall — if it
disappears from the picker entirely, a clean `adb uninstall` followed
by `adb install` (not `-r`) usually fixes it.

## Troubleshooting

- **Face doesn't show up anywhere after installing:** make sure
  `adb install` actually reported `Success`, and that your watch's
  Wear OS version supports Watch Face Format v4 (see Requirements). A
  watch face with no `Service` component (which is normal and
  expected for a WFF face — `android:hasCode="false"` means there's no
  code at all) won't show up in `adb shell dumpsys package` the way a
  traditional watch face would; that's not a sign of a broken install.
- **No "Customise" button on long-press:** confirm
  `watch_face_info.xml` has `<Editable value="true" />` — without it,
  the system hides the settings entry entirely even though the face
  itself works fine.
- **Settings show generic "1st setting", "2nd setting", etc.:** every
  `displayName` in `watchface.xml`'s `<UserConfigurations>` must
  reference a `@string/...` resource, not inline literal text — some
  devices silently fall back to a placeholder label otherwise.
- **Wireless debugging keeps dropping:** this is normal on wireless-only
  watches; just re-pair with a fresh code from the watch's Wireless
  debugging screen.

## License

[MIT](LICENSE) — free to use, modify, and redistribute.
