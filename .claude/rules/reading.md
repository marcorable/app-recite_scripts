---
paths:
  - "lib/src/features/reading/**/*.dart"
  - "lib/src/infrastructure/stt/**/*.dart"
  - "pigeons/stt_api.dart"
  - "test/features/reading/**/*.dart"
  - "test/infrastructure/stt/**/*.dart"
  - "ios/Runner/*Speech*.swift"
  - "android/app/src/main/kotlin/**/*Speech*.kt"
  - "android/app/src/main/kotlin/**/*Recognition*.kt"
---

# 낭독 세션과 매칭

말또의 핵심인 "목소리를 따라가는 커서"의 기준이다. Flutter 공통 기준(squad `fields/flutter/rules/`) 위에 이 앱에만 있는 것을 둔다. 결정의 근거는 `docs/decisions/`의 STT ADR에 있다.

## 커서

- 커서는 음성 인식 결과로만 앞으로 간다. 부분 결과가 수정되어 내용이 줄어도 자동 진행 커서는 줄지 않는다. 회차 안에서 커서를 줄이는 것은 사용자의 "한 어절 뒤로" 명령뿐이다. 회차가 끝나고 다음 회차가 남아 있으면 커서와 앵커가 0으로 돌아간다.
- 인식 결과 중 부분 결과는 커서만 옮기고, 앵커는 확정 결과만 옮긴다. 뒤로 가기와 인식 재시작은 앵커를 현재 커서에 맞춘다.
- 매칭은 현재 확정 앵커 이후의 제한된 구간에서만 한다. 전체 대본이나 누적 전사문에서 위치를 검색하지 않는다. 같은 대본을 반복해서 읽으면 앞 회차의 위치로 잘못 붙기 때문이다.
- 비교 전에 공백과 문장부호를 지운다. 하이라이트 단위는 어절이다.
- 매칭 임계값은 `MatchingPolicy`(`domain/cursor_matcher.dart`)가 소유한다. ViewModel이나 View에 임계값을 두지 않는다.

## 세션과 STT 이벤트

- 활성 세션의 유일한 소유자는 `ReadingSessionRepository`다. 낭독 진행은 저장하지 않는다.
- STT 이벤트는 `sessionId`와 `generation`이 지금 세션과 모두 같을 때만 적용한다. `generation`은 인식 재시작, 뒤로 가기, 회차 끝, 세션 끝(완료·나가기·실패)에서 올리고, 그 전 구간의 전사는 버린다. 다음 회차를 시작할 때는 다시 올리지 않는다. 같은 `sequence`는 두 번 적용하지 않는다.
- 나가기, 완료, background 전환에서는 먼저 세션을 종료 상태로 바꾸고 `generation`을 무효화한 뒤, STT를 취소하고 구독을 닫는다. 그 뒤 도착한 이벤트는 조용히 버린다.
- 세션 중 STT를 시작·취소·정리하는 작업은 `_enqueueResourceOperation`으로 한 번에 하나씩 차례로 실행한다. 다시 시작하는 작업은 차례가 왔을 때 세션 상태와 `generation`을 다시 확인하고, 바뀌었으면 시작하지 않는다. 세션 시작과 나가기는 앞선 작업이 끝나기를 기다린다.
- stream이 끝난 것만으로 완료를 추론하지 않는다. `ended`는 입력 구간의 끝이고, 다시 시작할지는 Repository가 정한다.

## 플랫폼 STT

- iOS는 `SpeechAnalyzer` + `SpeechTranscriber`, Android는 온디바이스 `SpeechRecognizer`만 쓴다. 서버 인식이나 외부 STT SDK로 폴백하지 않는다.
- 시작 전에 마이크 권한, `ko-KR` 지원, 온디바이스 인식과 모델 준비 상태를 확인하고, 원인을 잃지 않게 공통 타입(`SttPreparation`, `SttFailureCode`)으로 나눠 돌려준다.
- 모델 다운로드는 사용자가 고른 경우에만 시작한다.
- 대본은 네이티브로 넘기지 않는다. 대본 본문과 전사문은 로그, 진단, 오류 메시지에 남기지 않는다. 진단에는 코드와 수치만 남긴다.
- 부분 결과·최종 결과·오류·취소의 의미를 두 플랫폼에서 같게 맞춘다. `cancel()`은 여러 번 불러도 안전하다.
