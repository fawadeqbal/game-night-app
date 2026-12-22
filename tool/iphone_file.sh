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
(cd "$stage" && zip -qry app.ipa Payload)
mv "$stage/app.ipa" "$out"
du -h "$out"
python3 "$checks/check_iphone_file.py" "$out" "$number" "$version"
