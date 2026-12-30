# Machine context

TS 헤드풀 v3.2 시험판은 dev-base `prompts/machine-context.md`로 정리한다. `templates/project-rules-v3.2.md`의 Local execution policy가 읽기 책임을 맡는다. 이전 Session Start 문구 유무로 판본을 판단하지 않는다. 아래 예시는 이 머신에 확인된 사실만 골라 쓰며 다른 머신의 계정·주소·권한을 가져오지 않는다.

머신마다 다른 맥락은 레포 밖 `~/.config/machine-context/`에 두 파일로 기록합니다. 둘 다 선택 사항이고 형식은 자유입니다. Windows에서도 `~`는 현재 사용자의 `$HOME`입니다. 비밀값은 넣지 마세요.

| 파일 | 담는 것 | 읽는 세션 |
|---|---|---|
| `exec.md` | 명령을 실행할 때 지켜야 하는 실행 제약 | 모든 역할(앨리스·밥·리처드·로저·오즈), 역할 없는 dev-base 절차, 관리자 세션 |
| `local.md` | 그 밖의 머신 맥락: 세션 간 협업, harness 계정·과금 구분, dev-base 기록 | 헤드풀 앨리스·오즈(tmt-cli·`tmt headless` 턴 제외), 역할 없는 dev-base 절차, 관리자 세션 |

harness 전역 지침은 배포하지 않습니다(2026-12-10~). 두 파일을 읽으라는 지시는 router(`templates/project-rules.md`의 Machine Context, 첫 턴 안전장치), 역할 파일 Session Start, dev-base 절차 문서의 0단계, 관리자 세션의 프로젝트 지침에 있습니다. 파일이 없으면 건너뜁니다.

## `exec.md`

워커(밥·리처드·로저, headless 턴 포함)는 이 파일만 읽습니다. 턴마다 읽으므로 명령 실행에 필요한 것만 짧게 둡니다.

넣는 것 — 명령을 실행할 때 어기면 깨지거나 느려지거나 위험한 것:
- OS·셸과 경로 규칙 (예: WSL이면 Windows 경로를 `/mnt/...`로 바꾼다, Windows는 pwsh 7만)
- 실행하면 안 되는 도구 (예: WSL에서 `*.exe`, headless Windows에서 `wsl.exe`)
- 작업·임시 디렉터리 위치 (예: repo·venv를 `/mnt` 아래 두지 않는다)
- 자원 상한 (테스트 워커 수, 동시 실행 금지, 전체 테스트 전 승인)
- 런타임·패키지 관리자 (uv, Docker 등)

넣지 않는 것: 세션 간 협업·관리자 위치, harness 계정·과금 구분, dev-base 기록, 비밀값. 이것들은 `local.md`에 둡니다.

예시:

```markdown
# 이 머신의 실행 환경

- RAM이 적으므로 테스트 워커는 1개로 제한한다.
- 테스트 명령을 동시에 실행하지 않는다. 전체 테스트는 사용자 승인 후 실행한다.
- 임시 파일은 /path/to/scratch에 둔다.
```

환경·도구별 제안은 `suggestions-*.md`(`suggestions-windows.md`, `suggestions-macos.md`, `suggestions-python.md`, `suggestions-lowend.md`)에 있습니다. 위 내용은 예시이며 이 머신에 자동 적용되는 기본값이 아닙니다. 필요한 항목만 실제 환경에 맞게 작성하세요.

## `local.md`

세션 간 협업 규칙(관리자 위치, 소통 경로, postie 등록), harness 계정 구분, dev-base 위치와 기록(마지막 UPDATE, 시험 중인 브랜치 등)을 둡니다.

예시 (`<...>`는 그 머신의 값으로 바꾸고, 쓰지 않는 항목은 뺍니다):

```markdown
# 이 머신 (<머신 별칭>)

## dev-base 기록

- dev-base 위치: `<dev-base 절대 경로>`
- 마지막 UPDATE: <날짜> — 즉시 게이트 PASS, 행동 검증 NOT RUN (dev-base <해시>, agent-rules <해시>, three-man-team <해시>, tmt-cli <해시>)

## 대상 프로젝트

- <프로젝트>: `<절대 경로>`

## 세션 간 협업

- postie 등록: `mcp__postie__*` 도구가 있으면 새 세션(`/clear`·`/new` 포함)의 첫 턴에 작업보다 먼저 `register(<이름>)`을 한다. 응답에 `Required next step`이 있으면 같은 턴에 끝내고, 이어서 `inbox`를 한 번 확인한다.
  - 이름: 헤드풀 앨리스 `alice`, 오즈 `oz`

## harness 계정

- Claude Code: <회사|개인> 계정, 구독
- opencode의 OpenAI: <회사|개인> 계정, <구독|API key 과금>
```

## 설정·이전

최초 설정과 이전은 dev-base의 `MIGRATE.md`를, 기존 `local.md`에서 `exec.md`를 나누는 일회성 이전은 `UPDATE.md`를 따릅니다. 내용은 사용자와 확인하며, 다른 머신의 수치·경로를 그대로 복사하지 않습니다. 설치 스크립트는 이 파일들을 만들거나 덮어쓰지 않습니다.

이 폴더는 안내만 보관합니다. 예전 위치인 레포의 `machine-context/local.md`는 이전 중 노출을 막기 위해 계속 Git에서 제외합니다.
