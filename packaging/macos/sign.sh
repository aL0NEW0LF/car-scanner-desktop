#!/usr/bin/env sh
# Signs "Car Scanner.app". Run on macOS after bundle.sh.
#
#   sh packaging/macos/sign.sh "<path>/Car Scanner.app"
#
# Without APPLE_SIGNING_IDENTITY: ad-hoc signature (free, no account). The app
# runs, but Gatekeeper asks users to allow it once (System Settings > Privacy &
# Security > Open Anyway).
#
# With APPLE_SIGNING_IDENTITY set, also needs (see CONTRIBUTING.md, "macOS
# signing"): APPLE_CERTIFICATE_BASE64, APPLE_CERTIFICATE_PASSWORD, APPLE_ID,
# APPLE_APP_PASSWORD, APPLE_TEAM_ID. Then: Developer ID signature with the
# hardened runtime, notarization by Apple, and the ticket stapled to the app,
# so Gatekeeper opens it without asking, even offline.
set -eu

app="$1"

if [ -z "${APPLE_SIGNING_IDENTITY:-}" ]; then
  codesign --force --sign - "$app"
  codesign --verify --strict --verbose=2 "$app"
  echo "Ad-hoc signed (no Developer ID configured)."
  exit 0
fi

missing=0
for name in APPLE_CERTIFICATE_BASE64 APPLE_CERTIFICATE_PASSWORD APPLE_ID APPLE_APP_PASSWORD APPLE_TEAM_ID; do
  eval "value=\${$name:-}"
  if [ -z "$value" ]; then echo "::error::$name is not set." >&2; missing=1; fi
done
[ "$missing" -eq 0 ] || exit 1

# A throwaway keychain holds the certificate only for this run.
work="$(mktemp -d)"
keychain="$work/signing.keychain-db"
keychain_password="$(openssl rand -hex 24)"
cleanup() {
  security delete-keychain "$keychain" 2>/dev/null || true
  rm -rf "$work"
}
trap cleanup EXIT

security create-keychain -p "$keychain_password" "$keychain"
security set-keychain-settings -lut 3600 "$keychain"
security unlock-keychain -p "$keychain_password" "$keychain"
printf '%s' "$APPLE_CERTIFICATE_BASE64" | base64 --decode > "$work/certificate.p12"
security import "$work/certificate.p12" -k "$keychain" -P "$APPLE_CERTIFICATE_PASSWORD" -T /usr/bin/codesign
security set-key-partition-list -S apple-tool:,apple: -s -k "$keychain_password" "$keychain" >/dev/null
# shellcheck disable=SC2046 # the existing keychains, one word each
security list-keychains -d user -s "$keychain" $(security list-keychains -d user | tr -d '"')

codesign --force --options runtime --timestamp \
  --keychain "$keychain" --sign "$APPLE_SIGNING_IDENTITY" "$app"
codesign --verify --strict --verbose=2 "$app"

# notarytool takes a zip; the ticket is then stapled to the app itself.
ditto -c -k --keepParent "$app" "$work/notarize.zip"
result="$(xcrun notarytool submit "$work/notarize.zip" \
  --apple-id "$APPLE_ID" --password "$APPLE_APP_PASSWORD" --team-id "$APPLE_TEAM_ID" \
  --wait --output-format json)"
echo "$result"
case "$result" in
  *'"status":"Accepted"'*) ;;
  *)
    echo "::error::Notarization was not accepted. See the log: xcrun notarytool log <id>." >&2
    exit 1
    ;;
esac
xcrun stapler staple "$app"
spctl --assess --type execute --verbose=2 "$app"
echo "Signed with $APPLE_SIGNING_IDENTITY and notarized."
