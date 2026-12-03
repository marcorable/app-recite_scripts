# 0001. feature-first 구조와 단방향 의존

- 상태: 채택 (2026-10-26, GitHub #23)

## 맥락

말또는 대본 관리와 낭독 두 기능으로 시작하지만, 낭독에는 음성 인식 결과를 대본 위치에 맞추는 상태 전이와 매칭이 들어간다. 이 로직이 UI나 플랫폼 STT에 섞이면 테스트할 수 없고, 플랫폼마다 동작이 갈린다.

## 결정

- Flutter 공식 App Architecture Guide를 따른다. `lib/src/features/<기능>/` 아래에 `presentation`, `domain`, `model`, `data`를 두는 feature-first 구조다.
- 의존은 `View → ViewModel → Repository → Service` 한 방향이다.
- 낭독 세션의 상태 전이와 매칭은 Flutter, 저장, 플랫폼을 모르는 순수 Dart `domain/`에 두고 Repository가 조합한다.
- 활성 낭독 세션의 단일 진실 공급원은 `ReadingSessionRepository`다. ViewModel은 네이티브 핸들, drift 행, 매칭 엔진을 직접 다루지 않는다.

## 결과

- 매칭과 세션 로직을 Flutter 없이 유닛 테스트한다.
- 저장 기술과 플랫폼 STT를 경계 뒤에서 바꿀 수 있다. 출시 뒤 낮은 OS 버전용 어댑터를 추가할 자리도 이 경계다.
- 계층이 늘어 단순한 화면에도 Repository를 거친다. 모든 호출을 형식적인 use-case로 감싸지는 않고, ViewModel에서 조합한다.
