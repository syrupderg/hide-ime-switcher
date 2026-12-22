#!/usr/bin/env bash
# Builds the overlay APK and packs it into dist/hide_ime_switcher.zip.
#
# Optional environment variables:
#   ANDROID_HOME   Android SDK location (default: ~/Android/Sdk)
#   ANDROID_JAR    android.jar to link against (default: newest installed platform)
#   KEYSTORE       signing keystore (default: signing.jks, created if missing)
#   KEYSTORE_PASS  keystore password (default: android)
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

SDK="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Android/Sdk}}"
KEYSTORE="${KEYSTORE:-signing.jks}"
export KEYSTORE_PASS="${KEYSTORE_PASS:-android}"

die() { echo "error: $*" >&2; exit 1; }

# Use a tool from PATH, or else from the newest SDK build-tools.
tool() {
    local found
    found="$(command -v "$1" || true)"
    if [[ -z "$found" ]]; then
        found="$(ls -d "$SDK"/build-tools/*/"$1" 2>/dev/null | sort -V | tail -n 1 || true)"
    fi
    [[ -n "$found" ]] || die "$1 not found. Install the Android SDK build-tools or set ANDROID_HOME."
    echo "$found"
}

AAPT2="$(tool aapt2)"
ZIPALIGN="$(tool zipalign)"
APKSIGNER="$(tool apksigner)"
for t in keytool zip; do
    command -v "$t" >/dev/null || die "$t not found"
done

ANDROID_JAR="${ANDROID_JAR:-$(ls "$SDK"/platforms/android-*/android.jar 2>/dev/null | sort -V | tail -n 1 || true)}"
[[ -f "$ANDROID_JAR" ]] || die "android.jar not found. Install an SDK platform or set ANDROID_JAR."

rm -rf build dist
mkdir -p build dist
cp -r module build/module
APK=build/module/system/product/overlay/HideImeSwitcherOverlay.apk
mkdir -p "$(dirname "$APK")"

"$AAPT2" compile --dir overlay/res -o build/res.zip
"$AAPT2" link -o build/unaligned.apk --manifest overlay/AndroidManifest.xml -I "$ANDROID_JAR" build/res.zip
"$ZIPALIGN" -f 4 build/unaligned.apk build/unsigned.apk

if [[ ! -f "$KEYSTORE" ]]; then
    echo "Creating signing key: $KEYSTORE"
    keytool -genkeypair -keystore "$KEYSTORE" -storepass:env KEYSTORE_PASS -alias overlay \
        -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=hide_ime_switcher"
fi
"$APKSIGNER" sign --ks "$KEYSTORE" --ks-pass env:KEYSTORE_PASS \
    --v4-signing-enabled false --out "$APK" build/unsigned.apk
"$APKSIGNER" verify "$APK"

(cd build/module && zip -qr ../../dist/hide_ime_switcher.zip .)
echo "Built dist/hide_ime_switcher.zip"
