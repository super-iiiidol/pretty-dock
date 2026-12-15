#!/bin/sh
# Builds PrettyDock.app and packages the release artifacts in dist/: a DMG with
# an Applications shortcut, and the zip some people still prefer.
set -eu
cd "$(dirname "$0")/.."

VERSION=$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" Info.plist)
NAME="PrettyDock-$VERSION-macOS"
STAGE=$(mktemp -d)
trap 'rm -rf "$STAGE"' EXIT

./build.sh

mkdir -p dist
rm -f "dist/$NAME.dmg" "dist/$NAME.zip"

ditto -c -k --sequesterRsrc --keepParent PrettyDock.app "dist/$NAME.zip"

mkdir -p "$STAGE"
ditto PrettyDock.app "$STAGE/PrettyDock.app"
ln -s /Applications "$STAGE/Applications"
hdiutil create -quiet -volname "PrettyDock $VERSION" -srcfolder "$STAGE" \
    -ov -format UDZO "dist/$NAME.dmg"

echo "packaged dist/$NAME.dmg and dist/$NAME.zip"