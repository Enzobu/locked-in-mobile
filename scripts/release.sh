#!/usr/bin/env bash
# Builds a release of the app (#107). Local and manual: there is no automatic
# release on push (team decision); .github/workflows/release.yml runs this
# same script on demand.
#
# Usage: scripts/release.sh <apk|appbundle|ipa> <dev|staging|prod>
#
# Environment variables (all optional):
#   BUILD_NUMBER        build number; default: number of commits of HEAD
#   FLUTTER, DART       binaries to use; default: flutter, dart
#   ALLOW_DIRTY=1       allow a staging/prod build from a modified tree
#   SENTRY_AUTH_TOKEN   with SENTRY_ORG and SENTRY_PROJECT, uploads the debug
#                       symbols and the obfuscation map to Sentry (#131)
#
# Output: the artifact path, plus the symbols in build/symbols/<version>/.
# Keep the symbols of every published build: without them, stack traces of
# the obfuscated app cannot be read.
set -euo pipefail

cd "$(dirname "$0")/.."

FLUTTER="${FLUTTER:-flutter}"
DART="${DART:-dart}"
APP_ID="com.lockedin.mobile"

die() {
  echo "error: $*" >&2
  exit 1
}

usage() {
  sed -n '2,20p' "$0" | sed 's/^# \{0,1\}//'
  exit 64
}

[[ $# -eq 2 ]] || usage
target="$1"
env="$2"

case "$target" in
  apk | appbundle) platform=android ;;
  ipa) platform=ios ;;
  *) usage ;;
esac
case "$env" in
  dev | staging | prod) ;;
  *) usage ;;
esac

config="config/$env.json"
[[ -f "$config" ]] || die "$config not found: copy config/$env.example.json and fill it (docs/release.md)."

# 1. Configuration: same rules as the app at startup (#105), but here they
#    fail the build itself.
"$DART" run tool/check_config.dart "$config"

# 2. Signing (#106): staging and prod builds must be signed for the stores.
if [[ "$env" != dev ]]; then
  if [[ "$platform" == android && ! -f android/key.properties ]]; then
    die "android/key.properties not found: a $env build cannot be signed with the debug key (docs/release.md)."
  fi
  if [[ "$platform" == ios && ! -f ios/Flutter/Signing.xcconfig ]]; then
    die "ios/Flutter/Signing.xcconfig not found: copy Signing.xcconfig.example (docs/release.md)."
  fi
  if [[ "${ALLOW_DIRTY:-0}" != 1 && -n "$(git status --porcelain)" ]]; then
    die "the working tree has changes: a $env build must come from a commit (ALLOW_DIRTY=1 to bypass)."
  fi
fi

# 3. Version (#107): the name comes from pubspec.yaml (semver, bumped by hand
#    in a PR), the build number increases with every commit.
version_name="$(sed -n 's/^version: *\([0-9][0-9.]*\).*/\1/p' pubspec.yaml)"
[[ -n "$version_name" ]] || die "no version found in pubspec.yaml."
build_number="${BUILD_NUMBER:-$(git rev-list --count HEAD)}"
[[ "$build_number" =~ ^[0-9]+$ ]] || die "BUILD_NUMBER must be an integer (got '$build_number')."
release="$APP_ID@$version_name+$build_number"

symbols="build/symbols/$version_name+$build_number/$platform"
rm -rf "$symbols"
mkdir -p "$symbols"

echo "Building $target ($env) $release"

# 4. Build: obfuscated, symbols kept aside for crash symbolication.
"$FLUTTER" build "$target" --release \
  --dart-define-from-file="$config" \
  --dart-define=SENTRY_RELEASE="$release" \
  --dart-define=SENTRY_DIST="$build_number" \
  --build-name="$version_name" \
  --build-number="$build_number" \
  --obfuscate \
  --split-debug-info="$symbols" \
  --extra-gen-snapshot-options=--save-obfuscation-map="$symbols/obfuscation-map.json"

# 5. Symbols upload (#131).
if [[ -n "${SENTRY_AUTH_TOKEN:-}" ]]; then
  "$DART" run sentry_dart_plugin \
    --sentry-define=release="$release" \
    --sentry-define=dist="$build_number" \
    --sentry-define=symbols_path="$symbols" \
    --sentry-define=dart_symbol_map_path="$symbols/obfuscation-map.json"
else
  echo "SENTRY_AUTH_TOKEN not set: symbols not uploaded, keep $symbols."
fi

case "$target" in
  apk) artifact="build/app/outputs/flutter-apk/app-release.apk" ;;
  appbundle) artifact="build/app/outputs/bundle/release/app-release.aab" ;;
  ipa) artifact="$(ls build/ios/ipa/*.ipa 2>/dev/null | head -n 1)" ;;
esac

echo
echo "Release   $release ($env)"
echo "Artifact  $artifact"
echo "Symbols   $symbols"
