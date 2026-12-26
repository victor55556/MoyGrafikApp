#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$ROOT_DIR/MoyGrafikApp"
BUILD_DIR="$ROOT_DIR/build"
APP_ZIP="$ROOT_DIR/MoyGrafikApp-appetize.zip"

rm -rf "$BUILD_DIR" "$APP_ZIP"
mkdir -p "$BUILD_DIR"

if command -v xcodegen >/dev/null 2>&1; then
  echo "Generating Xcode project with XcodeGen..."
  (cd "$PROJECT_DIR" && xcodegen generate)
fi

echo "Building MoyGrafikApp for iphonesimulator..."
xcodebuild \
  -project "$PROJECT_DIR/MoyGrafikApp.xcodeproj" \
  -scheme MoyGrafikApp \
  -configuration Release \
  -sdk iphonesimulator \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath "$BUILD_DIR/DerivedData" \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  ONLY_ACTIVE_ARCH=NO \
  build

APP_PATH="$BUILD_DIR/DerivedData/Build/Products/Release-iphonesimulator/MoyGrafikApp.app"

if [ ! -d "$APP_PATH" ]; then
  echo "Error: MoyGrafikApp.app not found at $APP_PATH"
  exit 1
fi

echo "Packaging $APP_PATH -> $APP_ZIP"
(cd "$(dirname "$APP_PATH")" && zip -r -y "$APP_ZIP" "MoyGrafikApp.app")

echo "Done! Upload $APP_ZIP to https://appetize.io"
