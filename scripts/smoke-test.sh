#!/usr/bin/env bash
# Smoke test of the signed release APK on a running emulator (stage ②b).
# Author: John Vega
#
#   bash scripts/smoke-test.sh <apk> <version-name> <out-dir>
#
# Passes only if the exact APK built in stage ② installs, starts, stays alive,
# shows "Version <version-name>" on screen and logs no crash. Leaves logcat,
# the UI dump and a screenshot in <out-dir> as evidence.

set -euo pipefail

APK="$1"
VERSION_NAME="$2"
OUT="$3"
PKG="com.johnvega.therapylab"
mkdir -p "$OUT"

fail() {
  echo "::error::Smoke test: $*"
  adb logcat -d > "$OUT/logcat.txt" 2>/dev/null || true
  exit 1
}

adb wait-for-device
until [ "$(adb shell getprop sys.boot_completed | tr -d '\r')" = "1" ]; do sleep 2; done

echo "Installing $APK"
adb install -r "$APK" || fail "the APK does not install"

installed=$(adb shell dumpsys package "$PKG" | tr -d '\r' | sed -n 's/^ *versionName=//p' | head -1)
[ "$installed" = "$VERSION_NAME" ] || fail "installed versionName is '$installed', expected '$VERSION_NAME'"
echo "Installed versionName: $installed"

adb logcat -c
adb shell am start -W -n "$PKG/.MainActivity" || fail "the main activity does not start"
sleep 5

# Read logcat first: if the app crashed, show the stack trace in the job log
# instead of only "process died".
adb logcat -d > "$OUT/logcat.txt"
if grep -qE "FATAL EXCEPTION|ANR in $PKG" "$OUT/logcat.txt"; then
  grep -A 20 -E "FATAL EXCEPTION|ANR in $PKG" "$OUT/logcat.txt" | head -40
  fail "crash or ANR in logcat (stack trace above)"
fi

adb shell pidof "$PKG" > /dev/null || fail "the app process died after launch"

adb shell uiautomator dump /sdcard/ui.xml > /dev/null
adb pull /sdcard/ui.xml "$OUT/ui.xml" > /dev/null
grep -q "Version ${VERSION_NAME} (build" "$OUT/ui.xml" \
  || fail "the screen does not show 'Version ${VERSION_NAME}'"

adb exec-out screencap -p > "$OUT/screenshot.png"
echo "Smoke test passed: ${PKG} ${VERSION_NAME} installed, started and rendered its main screen"
