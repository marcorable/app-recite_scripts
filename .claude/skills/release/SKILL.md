---
name: release
description: 말또의 테스트 배포·스토어 제출을 준비하거나 배포 설정을 바꿀 때 쓴다. develop을 release로 올려 TestFlight·Play 내부 테스트로 내보낼 때, 앱 버전을 올릴 때, Firebase·App Check 수집을 확인할 때, 심사 노트를 쓰거나 고칠 때 사용한다.
---

# 배포와 심사 제출

말또의 배포 흐름과 확인 절차다. 서명 인증서, keystore, 스토어 API 키는 저장소 밖에 있다. 이 절차에서 시크릿을 읽거나 만들거나 출력하지 않고, 필요하면 Marco에게 넘긴다.

## 흐름

```text
작업 브랜치 → develop: CI만 실행 (정책 검사, analyze, 테스트, Android Debug APK)
develop → release: iOS는 Xcode Cloud가 TestFlight 내부 테스트로, Android는 GitHub Actions가 Play internal 트랙으로 배포
release → main: 테스트를 마친 정식 출시 후보
```

## 절차

1. **배포 승인.** 배포 실행과 대상 버전은 Marco가 정한다. 사용자에게 보이는 버전을 올릴 때만 `pubspec.yaml`의 `version`에서 `+` 앞부분을 바꾼다. 빌드 번호는 CI가 정하므로 커밋하지 않는다. 자세한 값의 출처는 [deployment.md](deployment.md)에 있다.
2. **release로 올리기 전.** `develop`의 CI가 통과했는지 확인한다. 배포 설정(workflow, `fastlane/Fastfile`, `ios/ci_scripts/`)을 바꿨다면 [deployment.md](deployment.md)의 시크릿·Environment 표와 맞는지 본다.
   - `docs/product/기본기능확인.md`의 항목을 올릴 커밋에서 모두 통과했는지 출시 QA 이슈(Linear)에서 확인한다. 통과하지 않은 항목이 있는데 올릴 커밋을 그대로 출시하기로 한 Marco의 결정이 이슈에 없거나, 확인한 뒤에 커밋이 더 들어갔으면 올리지 않고 Marco에게 묻는다. 이전 커밋에 내린 결정은 쓰지 않는다.
   - 배포가 끝나면 TestFlight와 Play 내부 테스트 빌드를 켜서 짧게 확인해 달라고 Marco에게 알린다.
3. **Firebase 수집 확인.** Analytics, Crashlytics, App Check 경로를 바꿨거나 새 Firebase 프로젝트 설정을 넣었으면 [firebase-verification.md](firebase-verification.md)대로 양 플랫폼에서 확인한다. Debug token은 인증 정보이므로 어디에도 붙여 넣지 않는다.
4. **실기기 게이트.** 출시 후보는 `device-diagnostics` 스킬의 개인정보 검증과 장시간 낭독 진단을 거친다.
5. **심사 제출.** [review-notes.md](review-notes.md)의 재현 순서를 최종 빌드에서 직접 따라 해 보고, 결과를 작업 이슈에 적은 뒤 Notes를 복사한다. 화면이나 흐름이 달라졌으면 Notes부터 고친다.
6. **암호화 선언.** 암호화 관련 기능이나 라이브러리를 추가했으면 `Info.plist`의 `ITSAppUsesNonExemptEncryption`을 그대로 두지 말고 [deployment.md](deployment.md)의 수출 규정 항목을 다시 검토한다.
7. **Figma 버전 기록.** 정식 출시하고 git 태그를 단 뒤, 그 시점의 디자인을 Figma MCP의 `save_file_version`으로 남긴다. `title`은 태그와 같은 값(예: `v0.2.0`), `description`은 이번 버전에서 바뀐 화면의 요약이다. 파일은 `Maltto`이고, 파일 키는 marcorable-squad의 `roles/designer/skills/design-start/figma-conventions.md`에 있다. 도구가 없거나 실패하면 건너뛰지 말고 Marco에게 알린다.

## 하지 않는 것

- 배포 workflow를 Marco의 승인 없이 실행하지 않는다.
- iOS 빌드·배포를 GitHub Actions에 중복으로 넣지 않는다. iOS는 Xcode Cloud가 맡는다.
- 업로드 결과는 artifact 식별자와 성공 여부만 기록한다. 자격 증명은 로그에 남기지 않는다.
