#!/usr/bin/env bash
# Build locally so the Android signing key never leaves the maintainer's Mac.
set -euo pipefail
cd "$(dirname "$0")/.."
repo=itsmeshibintmz/trainradar-mobile
version=$(awk '/^version:/{print $2}' pubspec.yaml)
if [[ ! $version =~ ^([0-9]+\.[0-9]+\.[0-9]+)\+([1-9][0-9]*)$ ]]; then
  echo "Expected version X.Y.Z+BUILD in pubspec.yaml" >&2
  exit 1
fi
name=${BASH_REMATCH[1]}
code=${BASH_REMATCH[2]}
tag=v$name
notes="releases/$tag.md"
out="build/releases/$tag"
apk="TrainRadar-$tag.apk"
ipa="TrainRadar-$tag-unsigned.ipa"
case ${1:-build} in
  publish)
    test -s "$notes" || { echo "Missing $notes" >&2; exit 1; }
    test -z "$(git status --porcelain)" || { echo "Commit changes first" >&2; exit 1; }
    test "$(gh repo view "$repo" --json visibility --jq .visibility)" = PUBLIC
    test "$(gh api "repos/$repo/commits/main" --jq .sha)" = "$(git rev-parse HEAD)" ||
      { echo "Push this commit to main first" >&2; exit 1; }
    # Reject duplicate versions and non-increasing Android build numbers.
    git fetch origin --tags
    for previous in $(git tag --list 'v[0-9]*'); do
      prior=$(git show "$previous:pubspec.yaml" | awk '/^version:/{print $2}')
      if [[ "$previous" = "$tag" ]] || (( code <= ${prior##*+} )); then
        echo "Choose a new version and a higher build number than $previous" >&2
        exit 1
      fi
    done
    ;;
  build) ;;
  *) echo "Usage: scripts/release.sh [build|publish]" >&2; exit 2 ;;
esac

export JAVA_HOME=${JAVA_HOME:-/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home}
sdk=${ANDROID_HOME:-$HOME/Library/Android/sdk}
tools="$sdk/build-tools/${BUILD_TOOLS_VERSION:-36.0.0}"
key="$HOME/.android/trainradar-mobile/release.p12"
test -r "$key" || { echo "Restore the original signing key at $key" >&2; exit 1; }
flutter pub get --enforce-lockfile
flutter analyze --no-pub
flutter test --no-pub
flutter build ios --release --no-codesign --no-pub
./scripts/package-ios.sh
flutter build apk --release --no-pub
mkdir -p "$out"
unsigned=build/app/outputs/apk/release/app-release-unsigned.apk
test -s "$unsigned" || { echo "Missing unsigned APK" >&2; exit 1; }
"$tools/zipalign" -c -P 16 4 "$unsigned"
password=$(security find-generic-password -a "$USER" -s com.itsmeshibintmz.trainradar.release -w)
TRAINRADAR_PASSWORD="$password" "$tools/apksigner" sign --ks "$key" \
  --ks-key-alias trainradar --ks-pass env:TRAINRADAR_PASSWORD --out "$out/$apk" "$unsigned"
unset password
cert=$("$tools/apksigner" verify --print-certs "$out/$apk")
grep -Fq 'certificate SHA-256 digest: 6e554bc70ab9b109265f3f08896bf5205ff1b6ea3839ba582be55115fd183369' <<< "$cert"
package=$("$tools/aapt" dump badging "$out/$apk")
grep -Fq "package: name='com.itsmeshibintmz.trainradar' versionCode='$code' versionName='$name'" <<< "$package"
(cd "$out" && shasum -a 256 "$apk" > SHA256SUMS)
echo "Verified $out/$apk"

if [[ ${1:-build} = publish ]]; then
  test -z "$(git status --porcelain)" || { echo "Build changed tracked files" >&2; exit 1; }
  title=$(head -1 "$notes")
  gh release create "$tag" "$out/$apk" "$out/SHA256SUMS" \
    "$out/$ipa" "$out/$ipa.sha256" --repo "$repo" \
    --target "$(git rev-parse HEAD)" --title "$tag - ${title#\# }" \
    --notes "$(tail -n +2 "$notes")" --latest
fi
