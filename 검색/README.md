# 검색 — 내 노트를 뜻으로 찾습니다

노트가 쌓이면 제목으로는 못 찾습니다. 이 검색 엔진(임베딩 검색)은 노트를 **뜻**으로 찾습니다. 「결정을 미루는 이유」라고 물으면 그 말이 한 글자도 없는 노트도 나옵니다. 전부 내 컴퓨터 안에서 돌고, 노트가 인터넷으로 나가지 않습니다.

## 무엇이 설치되나

| 것 | 자리 | 하는 일 |
|---|---|---|
| 검색 서버 | `~/obsidian-mcp-server/` | 노트를 덩어리(청크)로 쪼개 숫자(임베딩, KURE-v1)로 바꿔 LanceDB에 저장하고, Claude에게 도구 둘을 준다 — 뜻으로 찾기 `search_notes`, 노트 하나 읽기 `get_note` |
| Python 환경 | `~/obsidian-mcp-server/venv/` | 시스템 파이썬과 분리된 설치 자리 |
| 색인 작업 | 볼트의 `.vscode/tasks.json` | VS Code로 볼트를 열 때 색인을 한 번 돌린다. 이미 있으면 건드리지 않는다 |
| Claude 등록 | `~/.claude.json` (`claude mcp add --scope user`로 넣는다) | Claude Code가 어느 폴더에서 열려도 검색 서버를 알게 한다 |

## 설치

세팅한 볼트가 있으면 볼트를 연 Claude Code에 `검색 엔진 붙여 줘`라고 치면 됩니다. Claude가 볼트의 `1. Project/세컨브레인 만들기/검색 엔진 — 1주 뒤에 붙인다.md`에 적힌 걸음대로 아래 명령을 돌립니다.

필요한 것은 맥(macOS), 빈 디스크 5GB쯤, 파이썬 3.11 이상입니다. 깔고 나면 약 4GB를 씁니다(패키지 1.6GB + 모델 2.1GB). 윈도우에서는 이 스크립트가 돌지 않습니다.

직접 돌리려면 저장소 폴더에서 한 명령입니다.

```bash
bash palantir/setup.sh "$HOME/Documents/내 볼트"      # 볼트 경로를 첫 인자로
```

경로를 빼면 환경 변수 `VAULT_PATH`를 보고, 그것도 없으면 터미널에서는 묻습니다. Claude Code가 돌릴 때처럼 키보드 입력이 없으면 `~/Documents/Obsidian Vault`를 씁니다. 볼트 폴더가 없으면 새로 만들지 않고 멈춥니다.

파이썬은 깔려 있는 것 가운데 3.11 이상을 스크립트가 찾아 씁니다. 없으면 까는 법을 알려 주고 멈춥니다. `~/obsidian-mcp-server/`에 전에 깐 검색 서버가 있으면 덮어쓸지 묻고(기본은 아니오), 키보드가 없으면 그대로 둡니다. 묻지 않고 덮어쓰려면 앞에 `OVERWRITE_SERVER=1`을 붙입니다 — 기존 파일은 `.bak_날짜`로 남습니다.

등록은 `claude` 명령으로 합니다. 스크립트가 돌리는 한 줄은 이 꼴입니다.

```bash
claude mcp add -e VAULT_PATH="<볼트 경로>" --scope user --transport stdio obsidian-search -- ~/obsidian-mcp-server/venv/bin/python ~/obsidian-mcp-server/server.py
```

`obsidian-search`가 이미 등록돼 있으면 건드리지 않습니다. `claude` 명령이 없으면 등록하지 않고 이 한 줄을 화면에 보여 줍니다 — Claude Code를 설치한 뒤 터미널에 붙여 넣으면 됩니다. 등록됐는지는 `claude mcp list`로 봅니다.

첫 색인에서 한국어 검색 모델(KURE-v1) 약 2GB를 한 번 받으니 10~20분쯤 걸립니다. `설치 끝`이 나오면 Claude Code를 껐다 켭니다. 그리고 이렇게 물어 보세요.

```
내 노트에서 결정을 미루는 이유를 찾아줘
```

Claude가 `search_notes`를 부르고 내 노트로 답합니다.

## 색인은 언제 갱신되나

VSCode로 볼트 폴더를 열 때 한 번 돕니다 — `vault-template/.vscode/tasks.json`이 `auto_index.sh`를 부릅니다. 바뀐 노트만 다시 읽으니 보통 몇 초입니다. 손으로 돌리려면:

```bash
~/obsidian-mcp-server/auto_index.sh
```

검색 기록은 기본으로 남기지 않습니다. 남기고 싶으면 등록할 때 `-e OBSIDIAN_SEARCH_LOG=1`을 더합니다. 그러면 질문과 상위 5개가 `~/obsidian-mcp-server/logs/query_log.jsonl`에 쌓입니다.

30분마다 도는 상주 작업(launchd)은 일부러 없습니다. 2026년 4월에 그 방식이 색인을 통째로 비운 사고가 있었고(CHANGELOG 참고), 「볼트를 열 때 한 번」이면 충분했습니다.

## 막히면

| 증상 | 보통 원인 | 할 것 |
|---|---|---|
| Claude에 검색 도구가 안 보인다 | 재시작 안 함 · 등록 안 됨 | Claude Code 재시작, `claude mcp list`에 `obsidian-search`가 없으면 위 등록 한 줄 |
| 결과가 0개 | 색인이 한 번도 안 돎 | `cd ~/obsidian-mcp-server && ./venv/bin/python indexer.py --full` |
| 결과가 옛날 것 | 색인이 안 갱신됨 | 위 `auto_index.sh` 한 번 |
| 목록에는 있는데 연결 실패 | 옛 설치 스크립트로 깔았다(`mcp` 패키지가 2 이상) | 저장소를 새로 받아 `palantir/setup.sh`를 다시 돌린다 |
| 파이썬이 없다고 멈춘다 | 맥에 딸린 파이썬은 3.9 | `brew install python@3.13` 또는 [python.org](https://www.python.org/downloads/)에서 3.13을 깔고 다시 돌린다 |
| `아직 안 끝났다`로 끝난다 | 등록이나 색인이 남음 | 화면에 적힌 남은 한 줄을 그대로 돌린다 |

설치는 이 한 장으로 끝입니다. 지금 코드는 [palantir/obsidian-mcp-server/](../palantir/obsidian-mcp-server/)에 있습니다. [guides/03-personal-palantir.md](../guides/03-personal-palantir.md)는 2026년 4월에 쓴 기록이라 코드와 설치 걸음이 지금과 다릅니다. 따라 하지 않고 읽기만 합니다.
