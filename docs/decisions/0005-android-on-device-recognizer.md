# 0005. Android STT는 시스템 온디바이스 SpeechRecognizer만 쓴다

- 상태: 채택 (2026-10-31, GitHub #12 스파이크, #27 어댑터)

## 맥락

Android 13(API 33)부터 시스템 `SpeechRecognizer`가 온디바이스 인식과 언어 모델 설치 확인(`checkRecognitionSupport`, `triggerModelDownload`)을 제공한다. 일반 `createSpeechRecognizer`는 네트워크 인식을 쓸 수 있어, 사용자 음성이 기기 밖으로 나갈 수 있다. 대안은 Vosk 같은 다운로드형 모델이다.

- 에뮬레이터(API 36)에서 `ko-KR` 모델 설치, 비행기 모드 세션 시작, 마이크 입력, 취소·종료 생명주기를 확인했다. 에뮬레이터에서는 한국어 전사가 나오지 않아 품질은 판정하지 못했다.
- Samsung 실기기(API 37)에서 비행기 모드로 한국어 부분 결과를 받았다.
- 확인 콜백이 오지 않는 경우가 있었다.

## 결정

- `isOnDeviceRecognitionAvailable`이 참일 때만 `createOnDeviceSpeechRecognizer`를 쓴다. 일반 인식기나 외부 STT SDK로 폴백하지 않는다.
- 모델 다운로드는 사용자가 고른 경우에만 시작한다.
- 지원 확인 콜백이 10초 안에 오지 않으면 미지원으로 끝낸다.
- 마이크 입력은 앱의 `AudioRecord`를 메모리 파이프로 `EXTRA_AUDIO_SOURCE`에 넘긴다. 원시 오디오와 RMS는 Dart로 보내거나 저장하지 않는다.
- 다운로드형 모델 비교는 시스템 STT가 실기기 출시 게이트를 통과하지 못한다는 근거가 생길 때만 새 작업으로 한다.

## 결과

- 사용자 음성이 기기 밖으로 나갈 경로가 없다.
- 제조사별 인식 서비스가 부분 결과를 보내지 않을 수 있다. Repository는 부분 결과 횟수를 가정하지 않는다.
- 온디바이스 인식을 지원하지 않는 기기에서는 낭독을 쓸 수 없다.
