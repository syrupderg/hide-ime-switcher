# Hide keyboard switcher (globe)

A root module that removes the globe icon Xiaomi HyperOS shows in the navigation
bar whenever the keyboard is open, so you stop pressing it by accident.

Your keyboards and languages stay installed and enabled. Only the button goes away.
The module is a few small shell scripts: no APK, and no system files are replaced.

## Compatibility

Requires root and 3-button navigation.

Tested on one setup so far:

| | |
|---|---|
| Device | Xiaomi `garnet` |
| ROM | HyperOS `OS3.0.307.0.WNRCNXM` (China) |
| Android | 16 |
| Root | KernelSU Next 3.4.2, without a metamodule |

Magisk, KernelSU and APatch should work too, but are untested with this version.

It may work on other HyperOS versions and devices. To check yours before installing:

```bash
adb shell cmd overlay lookup com.android.systemui com.android.systemui:string/config_navBarLayout
```

The output should contain `right[`, for example
`left[.5W],recent[1WC];home;back[1WC],right[.5W]`. That's a good sign, not a guarantee.

## Install

1. Download `hide_ime_switcher.zip` from Releases, or [build it](#build).
2. In your root manager, open **Modules** and install the zip.

The globe disappears during installation. The module hides it again at every startup.

If you're updating from version 2.0, which used an APK, restart once to finish
removing the old overlay.

## Turn the globe on or off

Press the module's **Action** button. It works after the first restart following
installation, and your choice is kept after later restarts.

## Uninstall

Turn the globe back on with the **Action** button, then remove the module. If you
remove the module first, restart to get the globe back.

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

So this module leaves the button out of the bar instead. SystemUI builds the bar from
a text resource, `config_navBarLayout`, or `config_navBarLayout_reverse` when Back and
Recents are swapped:

```text
left[.5W],recent[1WC];home;back[1WC],right[.5W]
```

`right` holds the globe. The module reads the phone's own text, replaces `right` with
an empty `space` of the same width, and applies it with Android's `cmd overlay
fabricate`, which needs root. The other buttons stay where they are.

These overlays don't stay active after a restart, so the module applies them again at
each startup. The globe can appear for a moment before that.

`right` also holds Android's accessibility button, so that is hidden as well if you
use it in the navigation bar.

## Build

```bash
(cd module && zip -r ../hide_ime_switcher.zip .)
```

## Releasing

Pushing a version tag makes GitHub Actions build and publish the release.

1. Raise `version` and `versionCode` in `module/module.prop`.
2. Commit, then push a matching tag, such as `v3.1` for version `3.1`.

The workflow stops if the tag and the version don't match. To test the build without
publishing, run it by hand from the **Actions** tab, or with
`gh workflow run release.yml`.

## Layout

```text
module/module.prop    module name and version
module/globe.sh       hides or shows the globe
module/service.sh     runs at startup
module/action.sh      runs when the Action button is pressed
module/customize.sh   runs during installation
```
