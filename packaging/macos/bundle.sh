#!/usr/bin/env sh
# Builds "Car Scanner.app" around a compiled binary. Run on macOS.
#
#   sh packaging/macos/bundle.sh <binary> <version> <output dir> [file to add to Resources ...]
#
# The release workflow runs it, then sign.sh. Locally:
#   cargo build -p car-scanner --release
#   sh packaging/macos/bundle.sh target/release/car-scanner 0.1.0 dist
set -eu

if [ "$#" -lt 3 ]; then
  echo "usage: $0 <binary> <version> <output dir> [resource ...]" >&2
  exit 2
fi
binary="$1"
version="$2"
out="$3"
shift 3

here="$(cd "$(dirname "$0")" && pwd)"
app="$out/Car Scanner.app"
# macOS version strings are numbers only: drop a pre-release part.
numeric="${version%%-*}"

rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp "$binary" "$app/Contents/MacOS/car-scanner"
chmod +x "$app/Contents/MacOS/car-scanner"
sed "s/@VERSION@/$numeric/g" "$here/Info.plist" > "$app/Contents/Info.plist"
printf 'APPL????' > "$app/Contents/PkgInfo"
for resource in "$@"; do
  cp "$resource" "$app/Contents/Resources/"
done

plutil -lint "$app/Contents/Info.plist"
echo "$app"
