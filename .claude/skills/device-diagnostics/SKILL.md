---
name: device-diagnostics
description: 말또의 출시 전 실기기 검증을 할 때 쓴다. 사용자 텍스트·음성이 기기 밖으로 나가지 않는지 확인하는 개인정보 검증과, 5분 이상 연속 낭독의 안정성(크래시, 마이크 종료, 메모리)을 보는 장시간 낭독 진단을 실행하고 결과를 이슈에 기록할 때 사용한다.
---

# 실기기 개인정보·장시간 낭독 진단

출시 후보 빌드나 STT·세션·저장 경계를 바꾼 빌드를 확인하는 절차다. 케이스마다 문서가 정한 기기(실기기, 시뮬레이터)에서 실행하고, 다른 환경에서 돌린 결과를 통과로 적지 않는다.

## 공통 원칙

- 검증에는 직접 쓴 중립 대본만 쓴다. 긴 대본은 `./scripts/generate_long_reading_fixture.sh`로 만든다.
- 대본 본문, 전사문, 음성, 토큰, 설치 ID, 로컬 사용자 경로는 증거에 남기지 않는다.
- 결과 파일과 스크린샷은 저장소에 커밋하지 않는다. 결과는 [evidence-template.md](evidence-template.md) 형식으로 작업 이슈 댓글에 적는다.
- 실행하지 못한 케이스는 통과가 아니라 `차단` 또는 `해당 없음`으로 적고 이유를 남긴다.

## 절차

| 검증 | 언제 | 문서 | 스크립트 |
| --- | --- | --- | --- |
| 개인정보 (PRIV) | 네트워크·SDK·저장·로그·백업 설정을 바꿨을 때, 출시 후보마다 | [privacy-verification.md](privacy-verification.md) | `scripts/verify_privacy.sh` |
| 장시간 낭독 (STAB) | 세션·STT·매칭을 바꿨을 때, 출시 후보마다 | [long-reading-diagnostics.md](long-reading-diagnostics.md) | `scripts/collect_reading_diagnostics.sh` |

1. 자동 검사(`./scripts/verify_privacy.sh`)를 먼저 돌린다. 실패하면 실기기 검증으로 넘어가지 않는다.
2. 문서의 케이스를 양 플랫폼 실기기에서 실행한다.
3. 케이스마다 결과를 템플릿으로 적는다. 실패하면 정제된 재현 정보만 남기고 원본 캡처는 올리지 않는다.
