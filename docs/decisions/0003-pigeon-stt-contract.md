# 0003. 네이티브 브리지는 Pigeon, STT는 공통 Dart 계약 하나

- 상태: 채택 (2026-10-26, GitHub #23)

## 맥락

STT는 단발 호출이 아니다. 권한·모델 준비 상태, 세션 시작과 취소, 부분·최종 결과, 구조화된 오류를 Dart와 Swift, Kotlin 사이에서 양방향으로 주고받는다. iOS와 Android는 결과·오류·취소의 의미가 서로 다르다.

| 기준 | MethodChannel 직접 사용 | Pigeon |
| --- | --- | --- |
| 계약 표현 | 채널·메서드 이름 문자열, `Map` 키, 수동 cast | Dart 스키마 하나에서 세 언어 타입 생성 |
| 불일치 발견 | 런타임 | 생성 시점과 컴파일 시점 |
| 유지 비용 | 세 플랫폼 코드를 손으로 맞춤 | 생성물 관리가 필요하지만 계약 변경을 한곳에서 시작 |

## 결정

- 안정된 platform-channel 방식의 Pigeon을 쓴다. 실험적인 FFI/JNI interop은 쓰지 않는다.
- `pigeons/`의 선언 파일이 전송 계약의 원본이다. Pigeon 버전을 고정하고 세 언어의 생성물을 함께 다시 만든다.
- 앱이 의존하는 것은 Pigeon과 독립된 Dart `SttService` 하나다. 준비 상태(`SttPreparation`)와 오류(`SttFailureCode`)는 원인을 잃지 않게 경우를 나누고, 이벤트(`ready`, `partial`, `finalResult`, `ended`, `failure`, `cancelled`)는 모두 `sessionId`, `generation`, 단조 증가 `sequence`를 가진다.
- 대본은 네이티브로 넘기지 않는다.

## 결과

- 세 언어 사이의 계약 어긋남이 줄어든다. codegen 비용이 그보다 작다고 판단했다.
- Pigeon도 내부적으로 platform channel을 쓰므로 비동기 경계와 늦게 도착하는 결과는 여전히 `sessionId`·`generation`으로 걸러야 한다.
