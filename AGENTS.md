# lockpub — 작업 규칙

AI 에이전트가 만든 HTML을 사용자 자신의 Cloudflare 계정(Pages + Access)에 비공개로 올리는 오픈소스 CLI `pub`.
사용자 개인 도구 `~/bin/pub`에서 떼어 내 공개용으로 일반화한 것이다.

## 꼭 지킬 것

- **개인 정보를 넣지 않는다.** 이 저장소는 공개될 예정이다. 사용자 도메인, Pages 프로젝트 이름, 이메일, 맥 경로를 코드·문서·테스트·커밋 메시지에 쓰지 않는다. 예시는 `docs.example.com`, `my-docs`를 쓴다.
- **사용자의 실제 문서함을 건드리지 않는다.** 테스트는 `tests/run.sh`처럼 `--dry-run`과 임시 폴더(`PUB_DIR`, `PUB_CONFIG`)로만 돌린다. 실제 배포가 필요하면 사용자에게 먼저 묻는다.
- **`~/bin/pub`은 그대로 둔다.** 사용자가 바꾸자고 하기 전까지 기존 도구를 교체하거나 `install.sh`를 이 맥에서 실행하지 않는다(같은 이름 `pub`이 충돌한다).
- 잠금 확인(`check_locked`, `verify_after_deploy`)을 약하게 만드는 변경은 하지 않는다. 이 도구의 핵심 약속이다.
- 의존성은 bash, python3 표준 라이브러리, curl, rsync, git, wrangler로 유지한다.

## 구조

- `bin/pub` — CLI 본체 (설정 로드, 잠금 확인, 복사, 배포, init/doctor/mv)
- `lib/pub_index.py` — 저장소·폴더별 목차 페이지 생성 (`PUB_LANG=en|ko`)
- `lib/pub_redirect.py` — `pub mv` 때 `_redirects`에 301 규칙 추가, 이전 규칙 재지정
- `skills/pub-publish/SKILL.md` — Claude Code·Codex용 스킬
- `tests/run.sh` — 오프라인 테스트. 고친 뒤 꼭 돌린다.
- `docs/PROGRESS.md` — 진행 상황과 다음 할 일. 이어서 작업할 때 먼저 읽는다.

## 대화

사용자와는 한국어로 대화한다. 코드 주석과 공개 문서(README.md, docs/)는 영어, README.ko.md는 한국어.
