# agent-rules

> **Public repo.** 사내 정책상 Internal 가시성 사용 불가해 Public으로 둠. 시크릿·고객사 정보 없음(확인 완료) — 그래도 fragment 추가할 때마다 커밋 전에 한 번 더 훑어볼 것.

개인 Claude Code·OpenCode·omp·Crush 세팅(WSL2, gsjung)의 source of truth. 네 harness가 같은 규칙·스킬·Three Man Team 맥락을 쓰도록 맞춘다. 다른 머신에 옮기거나 급하게 복붙할 때 여기서 가져온다.

**전제:** caveman·three-man-team 설치(각 repo의 기본 설치법)는 새 머신에서 직접 수행. 이 repo는 설치 이후의 설정만 다룬다.

## 구조

| 경로 | 용도 |
|---|---|
| `install-skills.sh` | `agent-skills.txt`의 스킬을 `npx skills add`로 `~/.agents/skills/`에 설치 |
| `install-skills.ps1` | `pwsh` 7용 동일 스크립트 (Windows PowerShell 5 미지원) |
| `skills/` | 이 repo에 둔 로컬 스킬. `install-skills`가 매니페스트 설치 뒤 `~/.agents/skills/<name>/`으로 덮어써 복사한다 (`pstacked` 브랜치: pstack에서 다시 쓴 스킬, 출처는 `skills/NOTICE.md`) |
| `agent-skills.txt` | `install-skills`가 `~/.agents/skills`에 설치하는 스킬 매니페스트 (repo·고정 ref·스킬 이름). Claude 플러그인 버전과 맞춰 둔다 |
| `opencode.json.example` | OpenCode V1 global config 참고본. Ponytail npm plugin. 실제 파일명은 `opencode.json`/`opencode.jsonc` |
| `opencode.v2.json.example` | OpenCode V2 global config 참고본. 로컬 플러그인 폴더(`./plugins/caveman`, `./plugins/ponytail`) 지정 |
| `opencode-plugins/ponytail-v2/` | ponytail OpenCode V2 임시 패치 (upstream V2 지원까지만 유지, 철수 조건은 내부 README). `index.js` + 설치·확인 절차 |
| `opencode-v2-migration.md` | OpenCode V1→V2 전환 절차·머신별 상태·RAM 실측 |
| `claude-settings.md` | 다른 머신에 옮길 때 참고 가이드 |
| `settings.json.example` | `~/.claude/settings.json` 참고본 (플레이스홀더 포함) |
| `statusline.sh` / `statusline.ps1` | 상태줄 스크립트 |
| `omp/hooks/pre/openai-personal-warning.ts` | 머신 선택 참고본 (설치 스크립트 대상 아님). omp에서 OpenAI 계열 모델 첫 요청 시 "개인 작업이 맞나요?" Y/N 확인 — 아니오는 취소 후 재질문, 화면 없는 실행(`-p`)은 취소. 개인 OpenAI 로그인을 쓰는 머신만 `~/.omp/agent/hooks/pre/`로 복사 |
| `templates/` | harness와 무관한 프로젝트 bootstrap 템플릿 |
| `templates/project-rules.md` | 프로젝트 `CLAUDE.md`·`AGENTS.md` 공통 router 템플릿. dev-base `prompts/tmt-setup.md`·`tmt-project-sync.md`가 이 파일에서 직접 복사한다 |
| `machine-context/` | `~/.config/machine-context/`(`exec.md`·`local.md`) 안내와 환경별 예시 |
| `prompts/` | 필요할 때 다른 모델에 붙여 넣는 일회성 프롬프트 (`translation-review.md`: 번역 교차검증). 머신 이전·업데이트·프로젝트 셋업·동기화 절차는 dev-base(`MIGRATE.md`·`UPDATE.md`·`prompts/tmt-setup.md`·`prompts/tmt-project-sync.md`)에 있다 |
| `three-man-team-model-allocation.md` | 역할별 모델 기준·등급 시나리오·판정 원칙·리처드 벤더 실험 (모델명 미고정) |

## 사용법

**전역 규칙 없음 (2026-12-10~):** harness 전역 지침 파일(`~/.claude/CLAUDE.md`, `~/.config/opencode/AGENTS.md`, `~/.omp/agent/AGENTS.md`, `~/.config/crush/CRUSH.md`)은 배포하지 않는다. 역할 규칙은 프로젝트의 역할 파일(dev-base 형제 폴더 `three-man-team/templates/`)과 router(`templates/project-rules.md`)에, 머신 제약은 `~/.config/machine-context/`에 있다. 세팅·동기화는 dev-base 세션에서 clone의 템플릿을 직접 복사한다.

**스킬 설치:** `./install-skills.sh`(Windows `pwsh -File .\install-skills.ps1`). `agent-skills.txt`의 스킬(caveman·ponytail·karpathy, 고정 ref)을 `npx skills add`로 `~/.agents/skills/`에 설치한다 — OpenCode V2·omp·Crush가 기본으로 읽고, 역할 파일이 스킬을 읽는 경로. node·네트워크 필요, Claude 불필요. ref를 올리면 모든 머신에서 재실행.

**다른 머신에 세팅할 때:** dev-base(`github.com/dreamwayjgs/dev-base`)를 clone하고 `MIGRATE.md`(처음)·`UPDATE.md`(이후)를 따른다. 항목별 배경은 `claude-settings.md` 참고. 설치 여부(caveman/three-man-team)는 파일 존재로 확인하고, 없으면 임의 설치하지 말고 사용자에게 확인.

**원격 머신에서 omp·Crush 로그인할 때:** 일부 도구(omp, Crush 등)는 OAuth 인증을 `localhost` 콜백 서버로 받는다. 원격에서 돌리면 브라우저(내 PC)의 `localhost`와 달라 콜백이 실패하므로, 내 PC에서 포트를 터널링해 둔 채 로그인한다. 포트는 도구마다 다르니 로그인 출력의 redirect URI에서 확인. Windows는 PowerShell에서 같은 명령(OpenSSH 클라이언트 필요).

```bash
ssh -N -L <PORT>:localhost:<PORT> <user>@<remote-host>
```
