#!/bin/bash
# Builds Android and puts the file in builds/ as <mode>_<version>_<date>_<time>.
#   tool/build_android.sh release-aab | release-apk | debug-apk
set -euo pipefail
cd "$(dirname "$0")/.."

case "${1:-}" in
  release-aab) mode=release; ext=aab; target=appbundle; made=build/app/outputs/bundle/release/app-release.aab ;;
  release-apk) mode=release; ext=apk; target=apk; made=build/app/outputs/flutter-apk/app-release.apk ;;
  debug-apk)   mode=debug;   ext=apk; target=apk; made=build/app/outputs/flutter-apk/app-debug.apk ;;
  *) echo "Usage: $0 release-aab | release-apk | debug-apk" >&2; exit 2 ;;
esac

# Android Studio does not always have Flutter on its PATH.
local_value() { sed -n "s/^$1=//p" android/local.properties 2>/dev/null || true; }
flutter="$(local_value flutter.sdk)/bin/flutter"
[ -x "$flutter" ] || flutter=flutter

if [ "$mode" = release ] && [ ! -f android/key.properties ]; then
  echo "android/key.properties is missing, so this would be signed with the debug key. Stopped." >&2
  exit 1
fi

"$flutter" build "$target" "--$mode"

# A release must never leave here with the debug key.
if [ "$mode" = release ]; then
  if [ "$ext" = aab ]; then
    signer="$(keytool -printcert -jarfile "$made")"
  else
    sdk="$(local_value sdk.dir)"
    tools="$(ls -d "${sdk:-$ANDROID_HOME}"/build-tools/* | sort -V | tail -1)"
    signer="$("$tools/apksigner" verify --print-certs "$made")"
  fi
  if [ -z "$signer" ] || grep -q "Android Debug" <<<"$signer"; then
    echo "Not signed with the upload key. Stopped." >&2
    exit 1
  fi
fi

version="$(sed -n 's/^version:[[:space:]]*//p' pubspec.yaml)"
mkdir -p builds
out="builds/${mode}_${version}_$(date +%Y-%m-%d_%H-%M-%S).$ext"
cp "$made" "$out"
echo
echo "Done: $PWD/$out"
if [ "$(uname)" = Darwin ] && [ -z "${NO_OPEN:-}" ]; then open -R "$out"; fi
