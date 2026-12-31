# palantir/ — 검색 엔진 소스와 설치 스크립트

**`setup.sh` 하나가 검색 엔진을 붙입니다.** 검색 서버를 설치해 Claude Code에 등록하고, 볼트에 색인 작업 파일(`.vscode/tasks.json`) 하나를 넣고, 첫 색인을 돌립니다. [START.md](../START.md)로 세팅할 때는 돌지 않고, 1주쯤 뒤에 볼트에서 `검색 엔진 붙여 줘`라고 하면 Claude가 돌립니다. 직접 돌릴 때는 이 한 줄입니다.

```bash
bash palantir/setup.sh "<볼트 경로>"       # 환경 변수 VAULT_PATH 도 된다
```

볼트 경로는 첫 인자 → `VAULT_PATH` → 질문 순서로 정합니다. 키보드 입력이 없으면(Claude Code가 돌릴 때) 묻지 않고 `~/Documents/Obsidian Vault`를 쓰고, 그 폴더가 없으면 새로 만들지 않고 멈춥니다. 맥(macOS) 전용이고 윈도우에서는 돌지 않습니다. 자세한 설명은 [검색/README.md](../검색/README.md)에 있습니다.

## 필요한 것

| 것 | 확인 |
|---|---|
| Python 3.11+ | `python3 --version` — 맥에 딸린 것은 3.9입니다. 따로 깐 판은 스크립트가 찾아 씁니다 |
| 빈 디스크 6GB쯤 | `df -h ~` — 깔고 나면 약 4GB를 씁니다 |
| 터미널용 Claude Code | `claude --version` — 검색 서버를 등록하는 명령(`claude mcp add`)이 여기에 들어 있습니다. VS Code 확장과 따로 깝니다([공식 안내](https://code.claude.com/docs/ko/setup)) |
| 볼트 | START.md로 먼저 만듭니다 |

## 폴더

```
palantir/
  setup.sh                  검색 엔진 설치 스크립트
  install_plugins.sh        옵시디언 커뮤니티 플러그인 셋을 공식 배포 주소에서 받아 볼트에 넣는다(START 3단계)
  README.md                 이 파일
  obsidian-mcp-server/      검색 서버 소스 (indexer.py · search.py · server.py · auto_index.sh · bridge_keywords.py)
  backup/                   백업 · 동기화 스크립트 — 백업하고 싶은 사람만, 비공개 저장소로 (아래)
```

## 백업 · 동기화 — 백업하고 싶은 사람만, 비공개 저장소로

볼트를 GitHub에 올려 백업하고 싶은 사람만 씁니다. `sync_from_github.sh`는 볼트 전체를 자동으로 커밋해 올리니, 받는 저장소는 반드시 **비공개**(Private)로 만듭니다. 공개 저장소에 걸면 일기와 메모가 그대로 공개됩니다. `backup_vault.sh`는 볼트를 압축해 두고 7일 지난 압축본을 지웁니다.

**비밀 열쇠는 볼트에 적지 않습니다.** API 키는 내 계정과 결제카드가 연결된 열쇠라서, 새어 나가면 카드를 비밀번호까지 적어 길에 떨어뜨린 것과 같습니다. `sync_from_github.sh`는 `.env` · `.key` · `.pem`으로 끝나거나 이름에 `secret` · `credentials`가 든 파일을 올리지 않습니다(노트인 `.md` 파일은 이름에 그 낱말이 있어도 올립니다). 다만 파일 이름만 보고 거르는 장치라서 노트 본문에 적은 키는 막지 못합니다. 올리면 안 되는 파일은 올리기 전에 볼트의 `.gitignore`에 먼저 적어 둡니다.

`backup/`의 두 스크립트는 설치되지 않습니다. 쓰려면 `~/ObsidianBackup/`에 복사해 안의 경로를 고치고, VSCode `.vscode/tasks.json`의 folderOpen 작업으로 겁니다(`vault-template/.vscode/tasks.json`에 색인 작업이 같은 방식으로 들어 있으니 그 옆에 하나 더 두면 됩니다). 컴퓨터에 늘 떠서 도는 상주 작업은 두지 않습니다. 볼트를 열 때 한 번이면 충분합니다.

## 막히면

[검색/README.md](../검색/README.md)의 '막히면' 표를 먼저 봅니다. 그래도 안 되면 [Issues](https://github.com/edgar-forge/ai-blueprint-2030/issues/new?template=%EC%A7%88%EB%AC%B8.md)에 올리면 됩니다.
