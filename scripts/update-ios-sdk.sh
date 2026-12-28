#!/bin/bash
# Replace ios/Frameworks/OmniSegmentKit.xcframework with a released version of the native iOS SDK.
set -euo pipefail

version=${1:-}
if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-beta\.[0-9]+)?$ ]]; then
  echo "Usage: bash scripts/update-ios-sdk.sh <version>, for example 1.1.2 or 1.1.2-beta.0" >&2
  exit 1
fi

cd "$(dirname "$0")/.."
url="https://github.com/beBit-tech/bebit-tech-ios-app-sdk/releases/download/$version/OmniSegmentKit.xcframework.zip"
work_dir=$(mktemp -d)
trap 'rm -rf "$work_dir"' EXIT

curl --fail --location --silent --show-error --output "$work_dir/OmniSegmentKit.xcframework.zip" "$url"
unzip -q "$work_dir/OmniSegmentKit.xcframework.zip" -d "$work_dir"

for plist in "$work_dir"/OmniSegmentKit.xcframework/*/OmniSegmentKit.framework/Info.plist; do
  actual=$(plutil -extract OSGSDKVersion raw -o - "$plist")
  if [[ "$actual" != "$version" ]]; then
    echo "$plist has SDK version $actual, expected $version." >&2
    exit 1
  fi
done

rm -rf ios/Frameworks/OmniSegmentKit.xcframework
mkdir -p ios/Frameworks
mv "$work_dir/OmniSegmentKit.xcframework" ios/Frameworks/
echo "ios/Frameworks/OmniSegmentKit.xcframework is now $version."
