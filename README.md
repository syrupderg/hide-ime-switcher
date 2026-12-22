# Hide keyboard switcher (globe)

A Magisk module that removes the globe icon Xiaomi HyperOS shows in the
navigation bar whenever the keyboard is open, so you stop pressing it by accident.

Your keyboards and languages stay installed and enabled. Only the button goes away.

## Compatibility

Requires root with Magisk and 3-button navigation.

Tested on one setup so far:

| | |
|---|---|
| Device | Xiaomi `garnet` |
| ROM | HyperOS `OS3.0.307.0.WNRCNXM` (China) |
| Android | 16 |
| Magisk | 31.1 |

It may work on other HyperOS versions and devices whose SystemUI has a layout
named `ime_switcher`. To check yours before installing (needs `adb` and `aapt2`):

```bash
adb pull "$(adb shell pm path com.android.systemui | head -n 1 | tr -d '\r' | cut -d: -f2)" SystemUI.apk
aapt2 dump resources SystemUI.apk | grep "layout/ime_switcher"
```

If the second command prints nothing, this module won't work on your phone. A match
is a good sign, not a guarantee.

KernelSU and APatch are untested.

## Install

1. Download `hide_ime_switcher.zip` from Releases, or [build it](#build).
2. In the Magisk app, open **Modules** and choose **Install from storage**.
3. Pick the zip, then restart the phone.

To check that it loaded:

```bash
adb shell cmd overlay list | grep imeswitcher
```

`[x] com.local.overlay.imeswitcher` means the overlay is active.

## Uninstall

Turn off or remove the module in the Magisk app, then restart.

If the phone doesn't start properly, boot into Android safe mode. Magisk then
disables **all** modules, and you can turn the others back on afterwards.

## Switching keyboards without the globe

Use the system keyboard settings, or ADB:

```bash
adb shell ime list -s
adb shell ime set <id from the list>
```

## How it works

Android has an internal option for this button, `show_ongoing_ime_switcher`. Turning
it off makes the system report that the button should be hidden, but on the tested
ROM Xiaomi's navigation bar ignores that. In `NavigationBar.setImeWindowStatus`,
the "show the switcher" value passed on is always `true`:

```java
Utilities.updateNavbarFlagsFromIme(mNavbarFlags, backDisposition, isImeVisible, true);
```

So the button appears whenever a keyboard is open, however many keyboards or
languages are enabled.

This module leaves that code alone and replaces the button's layout instead. A
static runtime resource overlay (RRO) swaps SystemUI's `layout/ime_switcher` for an
empty `Space` with no ID. SystemUI looks the button up by ID, finds nothing, and has
nothing to show or tap.

Magisk mounts the overlay into `/product/overlay` at boot. The real partition isn't
modified.

## Does it work without root?

No. Creating this overlay from an ADB shell is refused without root, and Android
doesn't normally accept a SystemUI overlay installed as a regular app.

On China ROMs, gesture navigation may avoid the globe: the tested ROM's code skips
this step in gesture mode. That comes from reading the code and hasn't been tested.

## Build

You need:

- Android SDK build-tools (`aapt2`, `zipalign`, `apksigner`) and an SDK platform
- a JDK (`keytool`)
- `zip`

```bash
./build.sh
```

The module is written to `dist/hide_ime_switcher.zip`. The first build creates a
signing key, `signing.jks`, which Git ignores. Set `ANDROID_HOME` if your SDK isn't
in `~/Android/Sdk`; the other options are listed at the top of `build.sh`.

## Releasing

Pushing a version tag makes GitHub Actions build, sign and publish the release. It
needs two repository secrets: `SIGNING_KEYSTORE` (`signing.jks`, base64-encoded) and
`KEYSTORE_PASS`.

1. Raise `version` and `versionCode` in `module/module.prop`, and `versionName` and
   `versionCode` in `overlay/AndroidManifest.xml`.
2. Commit, then push a matching tag, such as `v2.1` for version `2.1`.

The workflow stops if the tag and the versions don't match, or if the key is missing.

To test the build and signing without publishing, run the workflow by hand from the
**Actions** tab, or with `gh workflow run release.yml`.

## Layout

```text
overlay/    source of the resource overlay APK
module/     Magisk module files
build.sh    builds both into a flashable zip
```
