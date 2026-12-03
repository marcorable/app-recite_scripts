# 결정 기록 (ADR)

말또의 구조와 기술 선택을 왜 그렇게 했는지 남긴다. 결정 하나에 파일 하나다.

- 이미 받아들인 ADR은 고치지 않는다. 결정이 바뀌면 새 ADR을 쓰고, 새 ADR의 `대체` 항목과 옛 ADR의 `상태`에 서로를 적는다.
- 파일 이름은 `NNNN-짧은-제목.md`이고 번호는 이어서 붙인다.
- 지금 코드가 어떻게 생겼는지는 적지 않는다. 그것은 코드가 답한다.

| 번호 | 결정 | 상태 |
| --- | --- | --- |
| [0001](0001-feature-first-structure.md) | feature-first 구조와 `View → ViewModel → Repository → Service` 의존 방향 | 채택 |
| [0002](0002-drift-sqlite.md) | 로컬 저장은 drift + SQLite | 채택 |
| [0003](0003-pigeon-stt-contract.md) | 네이티브 브리지는 Pigeon, STT는 공통 Dart 계약 하나 | 채택 |
| [0004](0004-ios-speech-analyzer.md) | iOS STT는 SpeechAnalyzer + `.fastResults`, 하이라이트는 어절 단위 | 채택 |
| [0005](0005-android-on-device-recognizer.md) | Android STT는 시스템 온디바이스 SpeechRecognizer만 쓴다 | 채택 |
| [0006](0006-app-name.md) | 앱 이름은 말또 | 채택 |
