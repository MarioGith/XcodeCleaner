#!/bin/bash
set -euo pipefail

APP_NAME="XcodeCleaner"
BUNDLE_ID="com.itsemi.XcodeCleaner"
VERSION="${1:-1.0.0}"
TEAM_ID="Y826TQGQS9"
SIGNING_IDENTITY="Developer ID Application: Mario Da Cunha ($TEAM_ID)"
BUILD_DIR="build"
APP_BUNDLE="$BUILD_DIR/$APP_NAME.app"

echo "🔨 Building $APP_NAME v$VERSION..."

# Clean
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

# Build release binary
swift build -c release --arch arm64 --arch x86_64

# Get the binary path (universal build goes to .build/apple/Products/Release/)
BINARY=".build/apple/Products/Release/$APP_NAME"
if [ ! -f "$BINARY" ]; then
    echo "❌ Binary not found at $BINARY"
    exit 1
fi

# Assemble .app bundle
echo "📦 Assembling app bundle..."
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"

cp "$BINARY" "$APP_BUNDLE/Contents/MacOS/$APP_NAME"

# Copy resources
if [ -d "Sources/$APP_NAME/Resources" ]; then
    cp -R "Sources/$APP_NAME/Resources/"* "$APP_BUNDLE/Contents/Resources/" 2>/dev/null || true
fi

# Copy SPM resource bundle
SPM_BUNDLE=".build/apple/Products/Release/${APP_NAME}_${APP_NAME}.bundle"
if [ -d "$SPM_BUNDLE" ]; then
    cp -R "$SPM_BUNDLE" "$APP_BUNDLE/Contents/Resources/"
fi

# Write PkgInfo
echo -n "APPL????" > "$APP_BUNDLE/Contents/PkgInfo"

# Write Info.plist
cat > "$APP_BUNDLE/Contents/Info.plist" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleExecutable</key>
    <string>$APP_NAME</string>
    <key>CFBundleIdentifier</key>
    <string>$BUNDLE_ID</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>Xcode Cleaner</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>$VERSION</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>CFBundleSupportedPlatforms</key>
    <array>
        <string>MacOSX</string>
    </array>
</dict>
</plist>
EOF

# Write entitlements
cat > "$BUILD_DIR/entitlements.plist" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>com.apple.security.app-sandbox</key>
    <false/>
</dict>
</plist>
EOF

# Sign
echo "🔏 Signing with: $SIGNING_IDENTITY"
codesign --force --options runtime \
    --entitlements "$BUILD_DIR/entitlements.plist" \
    --sign "$SIGNING_IDENTITY" \
    "$APP_BUNDLE"

# Verify
echo "✅ Verifying signature..."
codesign --verify --verbose "$APP_BUNDLE"

# Zip for distribution
echo "📦 Creating zip..."
cd "$BUILD_DIR"
ditto -c -k --keepParent "$APP_NAME.app" "$APP_NAME.zip"
cd ..

ZIP_SIZE=$(du -h "$BUILD_DIR/$APP_NAME.zip" | cut -f1)
echo ""
echo "✅ Done! $BUILD_DIR/$APP_NAME.zip ($ZIP_SIZE)"
echo ""
echo "Next steps:"
echo "  1. Notarize:  xcrun notarytool submit $BUILD_DIR/$APP_NAME.zip --apple-id YOUR_APPLE_ID --team-id $TEAM_ID --password APP_SPECIFIC_PASSWORD --wait"
echo "  2. Staple:    xcrun stapler staple $APP_BUNDLE"
echo "  3. Release:   gh release create v$VERSION $BUILD_DIR/$APP_NAME.zip --title \"v$VERSION\" --notes \"Release v$VERSION\""
