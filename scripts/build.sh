#!/bin/bash
# Flutter Android debug APK와 iOS Simulator debug 빌드.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

echo "Android debug APK 빌드"
run_flutter build apk --debug

echo "iOS Simulator debug 빌드"
run_flutter build ios --simulator --debug --no-codesign
