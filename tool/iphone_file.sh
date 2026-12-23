#!/usr/bin/env bash
# iphone_file.sh <file.ipa> <build number> [version]
# Builds the app for iPhones without a signature and packs it as an .ipa, which
# a tool such as Sideloadly signs for one phone. Needs a Mac with Xcode and
# env/prod.json. Give the file as an absolute path. See docs/iphone-file.md.
set -euo pipefail

out=$1 number=$2 version=${3:-}
checks=$(cd "$(dirname "$0")" && pwd)
cd "$checks/../apps/game"

args=(--release --no-codesign --build-number "$number"
      --dart-define-from-file=../../env/prod.json)
if [ -n "$version" ]; then
  args+=(--build-name "$version")
fi
flutter pub get
flutter build ios "${args[@]}"

# An .ipa is a zip with the app in a folder called Payload.
stage=$(mktemp -d)
mkdir "$stage/Payload"
cp -R build/ios/iphoneos/Runner.app "$stage/Payload/"

# Without an account there is no real signature, but this one says that the app
# and its widgets share a folder. The tool that signs it for a phone reads that
# and asks Apple for the folder. Without it the widgets stay on their first
# picture, and the app is the same.
app="$stage/Payload/Runner.app"
for part in "$app"/Frameworks/*; do
  # An Intel Mac wraps code for one processor as if it were for several.
  code=$part/$(basename "$part" .framework)
  if lipo -info "$code" | grep -q '^Architectures in the fat file'; then
    lipo "$code" -thin arm64 -output "$code"
  fi
  codesign --force --sign - "$part"
done
codesign --force --sign - --entitlements ios/HomeWidgets/HomeWidgets.entitlements \
  "$app/PlugIns/HomeWidgets.appex"
codesign --force --sign - --entitlements ios/Runner/Runner.entitlements "$app"

(cd "$stage" && zip -qry app.ipa Payload)
mv "$stage/app.ipa" "$out"
du -h "$out"
python3 "$checks/check_iphone_file.py" "$out" "$number" "$version"
