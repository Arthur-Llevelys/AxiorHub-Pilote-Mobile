#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build
plutil -lint Pilote/Info.plist Pilote/PrivacyInfo.xcprivacy Pilote.xcodeproj/project.pbxproj
xcrun --sdk macosx swiftc Pilote/Cabinet.swift Tests/main.swift -o build/tests
./build/tests
xcodebuild -project Pilote.xcodeproj -scheme Pilote -configuration Debug -destination 'generic/platform=iOS Simulator' -derivedDataPath build/DerivedData CODE_SIGNING_ALLOWED=NO build
test -d build/DerivedData/Build/Products/Debug-iphonesimulator/Pilote.app
echo "Pilote.app pour simulateur disponible dans build/DerivedData/Build/Products/Debug-iphonesimulator"
