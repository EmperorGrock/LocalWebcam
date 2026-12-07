#!/bin/sh
set -eu

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"

if [ "$#" -gt 1 ]; then
    printf 'Usage: %s [path/to/LocalWebcam.app]\n' "$0" >&2
    exit 2
fi

APP_PATH="${1:-$ROOT/dist/LocalWebcam.app}"
case "$APP_PATH" in
    /*) ;;
    *) APP_PATH="$ROOT/$APP_PATH" ;;
esac
ARCHIVE_PATH="${APP_PATH%.app}.zip"

BUILD_DIR="$ROOT/.build/app"
SDK_PATH="$(xcrun --sdk macosx --show-sdk-path)"

mkdir -p "$BUILD_DIR"
for ARCH in arm64 x86_64; do
    swiftc \
        -swift-version 5 \
        -target "$ARCH-apple-macosx14.0" \
        -sdk "$SDK_PATH" \
        -framework SwiftUI \
        -framework AVFoundation \
        "$ROOT"/Sources/LocalWebcam/*.swift \
        -o "$BUILD_DIR/LocalWebcam-$ARCH"
done

lipo -create \
    "$BUILD_DIR/LocalWebcam-arm64" \
    "$BUILD_DIR/LocalWebcam-x86_64" \
    -output "$BUILD_DIR/LocalWebcam"

mkdir -p "$APP_PATH/Contents/MacOS"
cp "$BUILD_DIR/LocalWebcam" "$APP_PATH/Contents/MacOS/LocalWebcam"
cp "$ROOT/Resources/Info.plist" "$APP_PATH/Contents/Info.plist"
xattr -cr "$APP_PATH"
if xattr -p com.apple.FinderInfo "$APP_PATH" >/dev/null 2>&1; then
    xattr -d com.apple.FinderInfo "$APP_PATH"
fi
codesign --force --sign - --timestamp=none "$APP_PATH"
codesign --verify --strict "$APP_PATH"
ditto -c -k --norsrc --keepParent "$APP_PATH" "$ARCHIVE_PATH"

printf 'Built universal, ad-hoc-signed app for macOS 14+: %s\n' "$APP_PATH"
printf 'Shareable archive: %s\n' "$ARCHIVE_PATH"
