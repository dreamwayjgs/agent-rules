# Windows 머신 제안

Windows 머신의 `~/.config/machine-context/exec.md`에 넣을 만한 항목과 셋업 중 겪은 함정이다. 그대로 복사하지 말고 그 머신에서 확인한 것만 옮긴다.

## 추천 도구

| 구분 | 도구 | 설치 | 업데이트 |
|---|---|---|---|
| 필수 | git, nodejs-lts, gh | scoop | `scoop update <이름>` |
| 필수 | PowerShell 7 | winget `Microsoft.PowerShell` | winget |
| 선택 (harness) | Claude Code | 공식 설치본 | 자동 |
| 선택 (harness) | omp | 공식 설치본 (`irm https://omp.sh/install.ps1 \| iex`) | 자동 (`omp config set update.auto true`) |
| 선택 (harness) | OpenCode V2 | scoop `versions/opencode2` | 서비스를 멈춘 뒤 `scoop update opencode2` (아래 함정) |
| 선택 | uv(Python), glab(GitLab), bun, go, neovim, herdr | scoop | `scoop update <이름>` |
| 선택 | AutoHotkey v2 (herdr + 한글 IME, 아래 함정) | scoop `extras/autohotkey` | `scoop update autohotkey` |
| 시스템 앱 | Docker Desktop, Tailscale, VS Code | winget 또는 공식 설치본 | 각 앱 |

- 세팅할 때 "선택"과 "시스템 앱" 항목(herdr 포함)은 목록을 보여주고 사용자가 고르게 한다. 고르지 않은 것은 깔지 않는다.
- Claude Code와 omp도 scoop에 있지만(`main/claude-code`, `main/oh-my-pi`) 쓰지 않는다. 릴리즈가 잦은데 scoop은 그 앱이 실행 중이면 업데이트를 건너뛰므로, 세션을 자주 띄워 두는 머신에서는 계속 밀린다. 공식 설치본은 세션이 떠 있어도 스스로 올라간다. 버전을 고정하려는 머신이면 scoop이 낫다.
- 한 도구를 두 방식으로 깔지 않는다. PATH 앞쪽 것이 실행된다.

## exec.md 예시

```markdown
## 셸

- 기본 셸은 pwsh (PowerShell 7)다. Windows PowerShell 5는 쓰지 않는다.
- 사용자 승인 없이 wsl.exe 또는 WSL 리소스에 접근하지 않는다. Linux 검증은 Linux 머신에서 한다. (WSL이 있는 머신만)

## 패키지 관리

- 패키지·의존성 관리는 scoop을 우선한다 (uv 자체는 scoop으로 설치하고, Python은 uv가 관리한다). scoop에 없는 패키지는 다른 소스를 쓰기 전에 소유자에게 묻는다.
- scoop으로 깐 도구는 `scoop update <이름>`으로만 올린다. 자체 업데이터(`opencode upgrade`, `bun upgrade`, `uv self update`)는 쓰지 않는다. claude와 omp는 예외다: 공식 설치본이고 스스로 업데이트한다.
- node는 scoop `nodejs-lts`다. npm 전역 패키지는 `~/scoop/persist/nodejs-lts/bin`에 있다. 메이저 버전이 바뀌면 tmt를 다시 설치한다.
```

## local.md 예시

실행 제약이 아닌 머신 기록은 `local.md`에 둔다(구분 기준은 [`README.md`](README.md)).

```markdown
## OpenCode

- OpenCode TUI 탭은 off다 (`~/.config/opencode/cli.json`, build가 건드리지 않으므로 수동 유지).
```

## 선택 사항: `$PROFILE`에 watch 넣기

pwsh에는 Linux의 `watch`가 없다. 세팅할 때 원하는지 묻고, 원하면 `$PROFILE`에 추가한다(파일이 없으면 만들고, 있으면 기존 내용은 그대로 둔다).

```powershell
function Watch {
  $sec = 2; $cmd = $args
  if ($args[0] -eq '-n') { $sec = [double]$args[1]; $cmd = $args | Select-Object -Skip 2 }
  if (-not $cmd) { 'usage: watch [-n seconds] command'; return }
  while ($true) {
    Clear-Host
    Write-Host "every ${sec}s: $cmd - $(Get-Date)" -ForegroundColor Cyan
    Invoke-Expression "$cmd"
    Start-Sleep -Seconds $sec
  }
}
```

사용법은 Linux와 같다: `watch git status -s`(2초마다), `watch -n 5 git status -s`(5초마다). 파이프가 있거나 인자에 공백이 있으면 명령 전체를 따옴표로 묶는다: `watch -n 5 'git log --oneline | Select-Object -First 5'`. Ctrl+C로 끝낸다.

## 선택 사항: `$PROFILE`에 vi alias 넣기

pwsh에는 `vi` 명령이 없다. neovim (`scoop install neovim`)을 깐 경우 `$PROFILE`에 함수를 추가하면 `vi`로 nvim을 연다:

```powershell
function vi { nvim @args }
```

`vi 파일명`, `vi +12 파일명`처럼 인자가 그대로 넘어간다. pwsh 대화형 세션 전용이다(Git Bash 등 다른 셸에는 적용되지 않는다).

## 선택 사항: `$PROFILE`에 모델 단축 함수 넣기

자주 쓰는 모델을 짧은 이름으로 띄우는 함수도 `$PROFILE`에 둘 수 있다. omp 예:

```powershell
function omps { omp --model <모델 ID> @args }
```

이름과 모델은 예시다. ID는 `omp models`에서 확인한다. omp·Claude·OpenCode의 전체 예제는 [`claude-settings.md`](../claude-settings.md) 8절에 있다.

## 함정

- **PATH가 오래된 값으로 남음:** 세션을 시작한 뒤 설치한 도구(gh·glab 등)는 에이전트 셸에 보이지 않는다. 없다고 판단하기 전에 PATH를 다시 읽는다.
  `$env:PATH = [Environment]::GetEnvironmentVariable('PATH','Machine') + ';' + [Environment]::GetEnvironmentVariable('PATH','User')`
- **새 머신의 첫 scoop 설치:** git이 없으면 `scoop install`마다 "Scoop uses Git to update itself" 안내가 나올 수 있다. 자기 업데이트만 실패하고 설치는 계속된다. `scoop install -u main/git`으로 git을 먼저 깐다.
- **pwsh 7에서 scoop 다운로드가 느림:** 한 머신에서 기본 다운로더가 0.3MB/s였다(같은 파일이 Windows PowerShell 5.1에서는 44.7MB/s, curl은 39~46MB/s). 원인은 모르고 다른 머신에서는 빠르다. 느리면 설치할 때만 Windows PowerShell 5.1에서 scoop을 실행한다. aria2(`scoop install aria2`)를 깔면 scoop이 그것으로 받지만 속도는 재지 않았다.
- **오래 켜 둔 터미널 서버의 PATH:** herdr 같은 서버는 시작할 때의 PATH를 새 세션에 계속 물려준다. 도구 위치를 옮긴 뒤에는 서버를 끄고(안의 세션이 모두 끊긴다) 터미널 창을 새로 열어 다시 시작한다.
- **herdr와 한글 IME (선택):** 한글 입력 상태에서는 herdr prefix(Ctrl+B) 다음 키가 한글로 들어가 단축키가 먹지 않는다. 불편하면 AutoHotkey v2(scoop `extras/autohotkey`)로 prefix 뒤 한 키만 영문으로 바꿨다가 되돌리는 스크립트를 고려한다. 예제는 [`herdr-ime.ahk`](herdr-ime.ahk)다(Windows Terminal에서만 동작). `~/.config/ahk/`에 복사하고, 로그인할 때 자동 실행하려면 시작프로그램에 바로가기를 만든다:
  ```powershell
  $s = (New-Object -ComObject WScript.Shell).CreateShortcut("$([Environment]::GetFolderPath("Startup"))\herdr-ime.lnk")
  $s.TargetPath = "$HOME\scoop\apps\autohotkey\current\v2\AutoHotkey64.exe"
  $s.Arguments = "`"$HOME\.config\ahk\herdr-ime.ahk`""
  $s.Save()
  ```
  바로 쓰려면 만든 바로가기를 한 번 실행한다. 스크립트가 실행 중이면 `scoop update autohotkey`가 건너뛰므로, 끄고 올린 뒤 다시 실행한다.
- **scoop git과 Claude Code:** Claude Code가 Git Bash를 못 찾으면 훅이 PowerShell로 실행돼 `Out-File: ... 'D:\dev\null'` 같은 오류가 나고 Bash 도구가 없다. 사용자 환경 변수 `CLAUDE_CODE_GIT_BASH_PATH`를 `$HOME\scoop\apps\git\current\bin\bash.exe`로 지정하고 터미널을 새로 연다.
- **git을 옮긴 뒤 omp가 시작하지 않음:** `Custom shell path not found: C:\Program Files\Git\bin\bash.exe`가 나오면 `~/.omp/agent/config.yml`의 `shellPath`가 옛 git을 가리킨다. `<홈>\scoop\apps\git\current\bin\bash.exe`로 바꾼다.
- **omp를 scoop으로 깐 머신:** omp 업데이터는 `~/scoop/shims/omp.exe`(shim)를 본체로 바꿔 버린다. 공식 설치본으로 옮기거나(`scoop uninstall oh-my-pi`, 설정·로그인은 `~/.omp`에 남는다) `update.auto`를 `false`로 둔다.
- **scoop opencode 업데이트가 막힘:** 창을 다 닫아도 백그라운드 서비스(`opencode serve --service`)가 남아 scoop이 업데이트를 건너뛴다(anomalyco/opencode#65942). `opencode service stop`으로 멈추고 올린다. `opencode upgrade`는 scoop 설치를 지원하지 않으므로 `~/.config/opencode/opencode.json`에 `"update": "disable"`을 둔다.
- **mode만 바뀐 diff:** `git diff`가 내용 없이 `old mode 100755`/`new mode 100644`만 보이면 그 repo에 `git config core.fileMode false`를 설정한다. Git for Windows로 clone하면 기본값이 false다. WSL 등 다른 git으로 만든 checkout에서 생긴다. repo 파일의 실행 비트는 바꾸지 않는다.
- **PATH를 영구로 고칠 때:** `[Environment]::SetEnvironmentVariable('PATH', ..., 'Machine'|'User')`는 값을 REG_SZ로 다시 쓴다. 그러면 원래 REG_EXPAND_SZ였던 PATH 안의 `%SystemRoot%` 같은 변수가 풀리지 않는다. 레지스트리에서 펼치지 않은 원래 값을 읽어 형식을 지정해 쓴다:
  `$k='HKCU:\Environment'` (시스템은 `'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Environment'`, 관리자)
  `$v=(Get-Item $k).GetValue('Path',$null,'DoNotExpandEnvironmentNames')` → 수정 → `Set-ItemProperty $k Path $v -Type ExpandString`
- **MSI로 설치된 프로그램:** 소유자가 먼저 설정 > 앱(제어판)에서 제거하고, 에이전트는 그다음 남은 흔적만 확인한다. 에이전트가 `msiexec`·레지스트리로 직접 지우지 않는다.
- **관리자 권한:** 에이전트 셸은 보통 관리자 권한이 아니다. 시스템 전체 설치본(MSI 등 scoop 범위 밖) 제거나 HKLM·시스템 PATH 수정은 명령을 소유자에게 넘겨 관리자 pwsh에서 실행하게 한다.
- **Microsoft Store 별칭:** `%LOCALAPPDATA%\Microsoft\WindowsApps`의 `python.exe`·`python3.exe`는 0바이트 스토어 스텁이다. 파일을 지워도 업데이트 때 다시 생길 수 있으니 설정 > 앱 > 고급 앱 설정 > 앱 실행 별칭에서 끈다.
- **Claude Code PowerShell 도구 오탐:** 한 명령 안에 `Remove-Item`과 경로처럼 보이는 문자열(예: 정규식 `'foo-(a|b)\.js'`)이 함께 있으면 보호 경로 삭제로 오인해 명령 전체를 막는다. 삭제 명령은 따로 실행한다.
- **Claude 프로젝트 slug:** 절대경로의 영숫자가 아닌 문자가 모두 `-`로 바뀐다(`:`·`\`·`_` 포함). 직접 계산하지 말고 `~/.claude*/projects/` 목록에서 찾는다.
