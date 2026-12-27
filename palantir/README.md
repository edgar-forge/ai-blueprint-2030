# palantir/ — 검색 엔진 소스와 설치 스크립트

`setup.sh` 하나가 검색 엔진을 붙입니다. 검색 서버 설치와 Claude Code 등록 → 볼트에 색인 작업 파일(`.vscode/tasks.json`) 하나 → 첫 색인. [START.md](../START.md)로 세팅할 때는 돌지 않고, 1주쯤 뒤에 볼트에서 `검색 엔진 붙여 줘`라고 하면 Claude가 돌립니다. 직접 돌리려면:

```bash
bash palantir/setup.sh "<볼트 경로>"       # 환경 변수 VAULT_PATH 도 된다
```

볼트 경로는 첫 인자 → `VAULT_PATH` → 질문 순서로 정합니다. 키보드 입력이 없으면(Claude Code가 돌릴 때) 묻지 않고 `~/Documents/Obsidian Vault`를 쓰고, 그 폴더가 없으면 새로 만들지 않고 멈춥니다. 맥(macOS) 전용이고 윈도우에서는 돌지 않습니다. 설명은 [검색/README.md](../검색/README.md).

## 필요한 것

| 것 | 확인 |
|---|---|
| Python 3.11+ | `python3 --version` — 맥에 딸린 것은 3.9입니다. 따로 깐 판은 스크립트가 찾아 씁니다 |
| 빈 디스크 5GB쯤 | `df -h ~` — 깔고 나면 약 4GB를 씁니다 |
| Claude Code | `claude --version` — 검색 서버를 쓰는 쪽입니다 |
| 볼트 | START.md로 먼저 만듭니다 |

Node.js · git · macOS LaunchAgents는 더 이상 필요 없습니다.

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

볼트를 GitHub에 올려 백업하고 싶은 사람만 씁니다. `sync_from_github.sh`는 볼트 전체를 자동으로 커밋해 올리니, 받는 저장소는 반드시 **비공개(Private)**로 만듭니다. 공개 저장소에 걸면 일기와 메모가 그대로 공개됩니다. `backup_vault.sh`는 볼트를 압축해 두고 7일 지난 압축본을 지웁니다.

`backup/`의 두 스크립트는 설치되지 않습니다. 쓰려면 `~/ObsidianBackup/`에 복사해 안의 경로를 고치고, VSCode `.vscode/tasks.json`의 folderOpen 작업으로 겁니다(`vault-template/.vscode/tasks.json`에 색인 작업이 같은 방식으로 들어 있으니 그 옆에 하나 더 두면 됩니다). 30분 주기 상주 작업은 두지 않습니다 — 2026년 4월 색인 사고와 2026년 9월 성능 문제로 만든 사람 본인도 걷어냈습니다([CHANGELOG](../CHANGELOG.md)).

## 막히면

[검색/README.md](../검색/README.md)의 「막히면」 표, 그래도 안 되면 [Issues](../../../issues/new?template=%EC%A7%88%EB%AC%B8.md).
