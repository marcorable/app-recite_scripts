#!/bin/bash
# Flutter 포맷 검사, 정적 분석, 유닛·위젯 테스트.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

(cd "$FLUTTER_PROJECT" && dart format --output=none --set-exit-if-changed .)
run_flutter analyze
(cd "$FLUTTER_PROJECT" && dart test test/unit)
run_flutter test
