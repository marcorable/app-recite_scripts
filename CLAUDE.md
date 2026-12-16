# 말또

사용자가 직접 입력한 대본을 소리 내어 읽으면, 온디바이스 음성 인식으로 목소리를 따라가며 어절을 하이라이트하고 반복 횟수를 세는 iOS·Android Flutter 앱이다. 서버는 없다.

제품 범위·저작권 같은 제품 정책은 `docs/product/PRD.md`의 정책을 따른다.

## 빌드와 테스트

Flutter 3.47.7과 Dart 3.13.5를 기준으로 한다.

```sh
flutter pub get

# 공개 저장소 검사 (커밋 금지 파일, 시크릿 패턴, 제3자 텍스트 표지)
./scripts/check_public_repo.sh

# 포맷 검사, flutter analyze, 순수 Dart 유닛 테스트, flutter test
./scripts/test.sh

# Android debug APK와 iOS Simulator debug 빌드
./scripts/build.sh

# 실행 중인 에뮬레이터·시뮬레이터에서 스크린샷 (.build/flutter-verification/에 저장)
./scripts/screenshot.sh android [default|large-text]
./scripts/screenshot.sh ios [default|large-text]
```

- 화면을 바꾸면 큰 글씨(`large-text`)에서도 양 플랫폼을 확인한다. 스크린샷은 커밋하지 않는다.
- 화면을 일부러 바꿨으면 골든 이미지를 `flutter test --update-goldens test/widget`로 갱신한다. 비교는 픽셀 차이를 2%까지 허용하지만(`test/flutter_test_config.dart`) 갱신은 허용 범위 안의 이미지도 다시 쓰므로, 의도한 화면의 이미지만 커밋한다.
- Android 네이티브 코드를 고치면 `android/`에서 `./gradlew :app:testDebugUnitTest`를 돌린다. CI는 돌리지만 `scripts/test.sh`에는 없다. `gradlew`는 커밋하지 않는 파일이라 없으면 `flutter build apk --debug`로 먼저 만들고, Java 버전 때문에 실패하면 `JAVA_HOME`을 `flutter doctor -v`에 나오는 Java로 맞춘다.
- Flutter 버전을 올릴 때는 다섯 곳을 함께 고친다: `.github/workflows/flutter-ci.yml`, `ios/ci_scripts/ci_post_clone.sh`, `README.md`, `CLAUDE.md`, `.claude/skills/release/deployment.md`.
- drift 스키마나 `pigeons/`를 고치면 생성물을 다시 만들어 함께 커밋한다: `dart run build_runner build`, `dart run pigeon --input pigeons/<파일>.dart`.
- 정적 분석 기준 `analysis_options.base.yaml`은 marcorable-squad `fields/flutter/lint/`의 사본이다. 기준을 바꾸려면 squad에서 고치고 `sync.sh`로 복사한다. 이 저장소만의 예외는 `analysis_options.yaml`에 둔다.
- `ios/`의 `.swiftlint.base.yml`, `.swiftformat`, `.editorconfig`는 marcorable-squad `fields/ios/lint/`의 사본이다. `sync.sh`에 `--dir ios`를 붙여 복사한다. 이 저장소만의 예외는 `ios/.swiftlint.yml`에 둔다. 도구는 `mise install`로 설치한다.
- `.claude/settings.json`은 marcorable-squad `fields/claude-settings.json`의 사본이다. 두 분야의 `sync.sh`가 함께 복사한다.

## 꼭 지킬 제약

이 저장소는 커밋 이력까지 공개된다.

- 사용자 텍스트와 음성은 기기 밖으로 나가지 않는다. 네트워크 전송, 애널리틱스·로그에 대본 본문이나 전사문을 넣지 않는다.
- 음성을 녹음 파일로 저장하지 않는다.
- 기도문·경전·가사·시 같은 제3자 텍스트를 코드, 테스트, 프리뷰, 문서, 스크린샷에 넣지 않는다. 테스트와 프리뷰에는 직접 쓴 더미 문장만 쓴다.
- 시크릿(서명 인증서, 스토어 API 키, `.env`, 시크릿 xcconfig)은 저장소 밖에 둔다. 읽거나 만들거나 커밋하지 않고, `.gitignore`의 패턴을 우회하지 않는다. CI 값은 GitHub Actions Secrets로만 주입하고 로그에 출력하지 않는다.
- 낭독 세션과 매칭의 판단 기준은 `.claude/rules/reading.md`에 있다.

## 결정 근거와 절차

- 구조와 기술 선택의 근거는 `docs/decisions/`의 ADR에 있다. 결정을 바꾸면 기존 ADR을 고치지 않고 새 ADR로 대체한다.
- 배포와 심사 제출은 `release` 스킬, 실기기 개인정보·장시간 낭독 진단은 `device-diagnostics` 스킬을 따른다.
