# lockpub

**AI 에이전트가 만든 HTML 문서를 내 Cloudflare 계정에 비공개로 쌓아 두는 문서함**

[English README](README.md)

Claude Code, Codex, Cursor가 보고서·계획서·대시보드를 HTML로 많이 만듭니다. 그런데 공유하기가 애매합니다. 저장소에 넣어 두면 아무도 안 열어 보고, 공개 링크는 불안하고, 외부 호스팅 서비스에 올리면 사내 문서가 남의 서버에 쌓입니다.

`pub`은 명령 하나로 올립니다.

```console
$ pub reports/q4-latency.html
https://docs.example.com/my-repo/reports/q4-latency
```

![lockpub 데모](docs/demo/demo.gif)

<sub>게시 → 잠기지 않은 주소가 있으면 배포 거부 → 리다이렉트를 남기고 이동. Cloudflare 호출을 흉내 낸 환경에서 녹화했습니다([docs/demo](docs/demo)).</sub>

- **내 클라우드에 올라갑니다.** 문서는 내 계정의 Cloudflare Pages 프로젝트에, 내 Cloudflare Access 정책 뒤에 올라갑니다. lockpub 서버는 따로 없습니다. 무료 요금제로 충분합니다.
- **새면 배포하지 않습니다.** 배포할 때마다 커스텀 도메인, `<프로젝트>.pages.dev`, 미리보기 주소가 모두 Access 로그인으로 잠겨 있는지 확인합니다. 하나라도 공개 상태면 배포하지 않습니다.
- **저장소별로 정리됩니다.** `my-repo/reports/x.html`은 `/my-repo/reports/x`에 올라갑니다. Git 워크트리는 원래 저장소 이름 아래로 모입니다. 첫 페이지는 저장소·폴더별 목차와 검색입니다.
- **옮겨도 링크가 살아 있습니다.** `pub mv 이전.html 새.html`은 301 리다이렉트를 남기고, 예전 리다이렉트도 새 위치로 고쳐서 몇 달 전에 공유한 링크도 열립니다.
- **에이전트용 스킬이 들어 있습니다.** Claude Code나 Codex가 "문서함에 올려줘"라고 할 때만 올리고 링크를 돌려줍니다.

Bash 스크립트 하나와 작은 Python 파일 두 개가 전부이고, `python3`, `curl`, `rsync`, `git`, `wrangler` 말고는 의존성이 없습니다.

## 시작하기

```bash
git clone https://github.com/freedomchurl/lockpub && cd lockpub
./install.sh
wrangler login
pub init --project my-docs --site https://docs.example.com --lang ko --title "작업 문서함"
```

그다음 Cloudflare Access로 사이트를 잠그고([docs/SETUP.md](docs/SETUP.md), 대시보드에서 5분 정도) `pub doctor`로 확인합니다.

## 명령

| 명령 | 하는 일 |
|---|---|
| `pub 파일.html` | `<저장소>/<저장소 안 경로>/`에 올림. 저장소 밖이면 오늘 날짜 폴더 |
| `pub 파일.html 주제` | `<저장소>/주제/`에 올림 |
| `pub 폴더/ [주제]` | 이미지·CSS가 딸린 폴더를 통째로 올림 (점 파일 제외) |
| `pub mv 이전/a.html 새/b.html` | 문서를 옮기고 이전 주소도 계속 열리게 함 |
| `pub` | 목차를 다시 만들고 재배포 |
| `pub --list` | 올린 문서 목록 |
| `pub doctor` | 설정과 모든 주소의 잠금 상태 점검 |
| `--dry-run` | 복사와 목차 생성만 하고 배포는 안 함 |

설정 값과 비교표, 보안 주의사항은 [영문 README](README.md)를 참고하세요.

## 라이선스

MIT
