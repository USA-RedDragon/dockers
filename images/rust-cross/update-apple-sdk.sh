#!/bin/bash
# Extract the macOS, iPhoneOS and iPhoneSimulator SDKs from an Xcode .xip on a
# Mac reachable over ssh, pack them as <Name><version>.sdk.tar.bz2 (the names
# osxcross and the rust-cross Dockerfile read), upload them to an S3 bucket
# with mcli, and print the version numbers the Dockerfile and the iOS
# Makefile need.
#
# Usage: update-apple-sdk.sh <Xcode_NN.N.xip> <mac ssh host> <mcli target>
#   e.g. update-apple-sdk.sh ~/Downloads/Xcode_28.0.xip mymac myminio/public
set -euo pipefail
[ $# -eq 3 ] || { sed -n '2,9p' "$0"; exit 2; }
XIP=$1 MAC=$2 DEST=$3
[ -f "$XIP" ] || { echo "no such file: $XIP"; exit 2; }
OUT=$(dirname "$(realpath "$XIP")")
NAME=$(basename "$XIP")

ssh "$MAC" 'mkdir -p "$HOME/apple-sdk-work"'
scp -q "$XIP" "$MAC:apple-sdk-work/$NAME"

ssh "$MAC" bash -s -- "$NAME" "${KEEP_XCODE:-0}" <<'REMOTE' | tee "$OUT/sdk-versions.txt"
set -euo pipefail
cd "$HOME/apple-sdk-work"
NAME=$1 KEEP_XCODE=$2
pkgutil --check-signature "$NAME" | grep -q 'signed Apple Software' || { echo "$NAME is not signed by Apple" >&2; exit 1; }
rm -rf ./Xcode*.app
xip --expand "$NAME" >/dev/null
X=$(ls -d ./Xcode*.app | head -1)
pl() { /usr/libexec/PlistBuddy -c "Print :$1" "$2"; }
echo "XCODE_VERSION=$(pl CFBundleShortVersionString "$X/Contents/Info.plist")"
echo "XCODE_BUILD=$(pl ProductBuildVersion "$X/Contents/version.plist")"
echo "DTXCODE=$(pl DTXcode "$X/Contents/Info.plist")"
echo "MACHINE_OS_BUILD=$(pl BuildMachineOSBuild "$X/Contents/Info.plist")"
for sdk in MacOSX iPhoneOS iPhoneSimulator; do
  d="$X/Contents/Developer/Platforms/$sdk.platform/Developer/SDKs"
  [ -d "$d/$sdk.sdk" ] && [ ! -L "$d/$sdk.sdk" ] || { echo "no $sdk.sdk folder in $d" >&2; exit 1; }
  v=$(pl Version "$d/$sdk.sdk/SDKSettings.plist")
  echo "SDK $sdk $v $(pl ProductBuildVersion "$d/$sdk.sdk/System/Library/CoreServices/SystemVersion.plist")"
  if [ "$sdk" = MacOSX ]; then
    tar -C "$d" -s "|^MacOSX.sdk|MacOSX$v.sdk|" -cjf "$sdk$v.sdk.tar.bz2" MacOSX.sdk
  else
    tar -C "$d" -cjf "$sdk$v.sdk.tar.bz2" "./$sdk.sdk"
  fi
done
[ "$KEEP_XCODE" = 1 ] || rm -rf ./Xcode*.app
REMOTE

for f in $(awk '/^SDK /{print $2 $3 ".sdk.tar.bz2"}' "$OUT/sdk-versions.txt"); do
  scp -q "$MAC:apple-sdk-work/$f" "$OUT/$f"
  [ "$(stat -c %s "$OUT/$f")" -gt 1000000 ] || { echo "$f is too small to be an SDK" >&2; exit 1; }
  [ "$(tar -tjf "$OUT/$f" | grep -c 'SDKSettings.json$')" -ge 1 ] || { echo "$f has no SDKSettings.json" >&2; exit 1; }
  mcli cp -q "$OUT/$f" "$DEST/$f"
  echo "uploaded $DEST/$f ($(stat -c %s "$OUT/$f") bytes)"
done
if [ "${KEEP_XCODE:-0}" = 1 ]; then ssh "$MAC" 'rm -f "$HOME"/apple-sdk-work/*.xip "$HOME"/apple-sdk-work/*.tar.bz2'; else ssh "$MAC" 'rm -rf "$HOME/apple-sdk-work"'; fi
echo "Next: DARWIN_SDK_VERSION in images/rust-cross/Dockerfile, the three SDK URL secrets, and the iPhoneOS SDK build row in the iOS Makefile."
