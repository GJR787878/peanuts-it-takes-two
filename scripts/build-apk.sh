#!/usr/bin/env bash
# Builds peanuts-native with the It Takes Two profile compiled in.
#
#   ./scripts/build-apk.sh <peanuts check out> <packer stage> [out.apk]
#
# <peanuts check out>  a clone of igawa6/peanuts-native at the pinned commit
# <packer stage>       the directory android/ondevice/build.sh (stage) wrote, i.e. <work>/stage
# out.apk              where to copy the APK (default: ./it-takes-two.apk)
#
# Two environment variables must point at a JDK 17 and an Android SDK with
# platform 36, build-tools 36.0.0, cmake 3.22.1 and NDK 28.2.13676358:
#   JAVA_HOME, ANDROID_SDK_ROOT (or ANDROID_HOME)
set -euo pipefail

PEANUTS=${1:?usage: build-apk.sh <peanuts check out> <packer stage> [out.apk]}
STAGE=${2:?usage: build-apk.sh <peanuts check out> <packer stage> [out.apk]}
OUT=${3:-$PWD/it-takes-two.apk}
TITLE=010092A0172E4000
HERE=$(cd "$(dirname "$0")" && pwd)

[ -f "$PEANUTS/build.gradle" ] || { echo "not a peanuts-native check out: $PEANUTS" >&2; exit 1; }
[ -f "$STAGE/lib/libnxpack.so" ] || { echo "no packer stage at $STAGE (run android/ondevice/build.sh first)" >&2; exit 1; }
: "${JAVA_HOME:?set JAVA_HOME to a JDK 17}"
: "${ANDROID_SDK_ROOT:=${ANDROID_HOME:-}}"; export ANDROID_SDK_ROOT
[ -d "$ANDROID_SDK_ROOT" ] || { echo "set ANDROID_SDK_ROOT to an Android SDK" >&2; exit 1; }

"$HERE/apply-profile.sh" "$PEANUTS"

cd "$PEANUTS"
# -PnxApp=peanuts is not optional: without it Gradle builds the upstream test app
# (dev.nxnative.android), which carries no libnximport.so, no library UI and no Prepare.
./gradlew --no-daemon apk \
  -PnxApp=peanuts \
  -PnxGames="$TITLE" \
  -PnxPackStage="$STAGE"

APK=$(ls -1t out/*.apk | head -1)
cp "$APK" "$OUT"
echo "wrote $OUT ($(stat -c %s "$OUT") bytes)"
