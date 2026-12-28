# 검색 엔진 설치

노트를 뜻으로 찾게 해 주는 검색 엔진을 까는 안내입니다. 무엇이고 어떤 부품으로 도는지는 [세팅/검색 엔진.md](../세팅/검색%20엔진.md)에, 안에서 어떻게 도는지는 [가이드 03](../guides/03-personal-palantir.md)에 있습니다.

## 가장 쉬운 길

세팅한 볼트(옵시디언이 여는 내 노트 폴더)가 있으면, 볼트를 연 Claude Code에 이렇게 칩니다. Claude가 아래 명령을 대신 돌립니다.

```text
검색 엔진 붙여 줘
```

## 필요한 것

- 맥(macOS). 윈도우에서는 이 스크립트가 돌지 않습니다.
- 빈 디스크 6GB쯤. 깔고 나면 약 4GB를 씁니다(모델 2.1GB, 파이썬 패키지 1.6GB). 4GB에 못 미치면 스크립트가 멈춥니다.
- 파이썬 3.11 이상. 깔려 있는 것 가운데 맞는 것을 스크립트가 찾아 쓰고, 없으면 까는 법을 알려 주고 멈춥니다.
- 터미널(글자로 명령을 치는 창)용 Claude Code. 검색 서버를 Claude Code에 등록하는 명령(`claude mcp add`)이 여기에 들어 있습니다. VS Code 확장만 깔았다면 [공식 안내](https://code.claude.com/docs/ko/setup)대로 더 깝니다. 없으면 스크립트가 등록을 건너뛰고, 붙여 넣을 한 줄을 알려 줍니다.

## 직접 설치하기

저장소 폴더에서 볼트 경로를 넣어 한 줄을 돌립니다.

```bash
bash palantir/setup.sh "$HOME/Documents/내 볼트"
```

첫 색인에서 한국어 모델 약 2GB를 한 번 받으니 10~20분쯤 걸립니다. `설치 끝`이 나오면 Claude Code를 껐다 켜고 이렇게 물어봅니다.

```text
내 노트에서 결정을 미루는 이유를 찾아줘
```

Claude가 `search_notes`를 부르고 내 노트로 답하면 다 된 것입니다.

**볼트 경로를 빼면** 환경 변수 `VAULT_PATH`를 보고, 그것도 없으면 터미널에서 묻습니다. 키보드 입력을 받을 수 없을 때(Claude Code가 돌릴 때)는 `~/Documents/Obsidian Vault`를 씁니다. 볼트 폴더가 없으면 새로 만들지 않고 멈춥니다.

**전에 깐 검색 서버가 있으면** 덮어쓸지 묻습니다. 기본은 아니오이고, 키보드 입력을 받을 수 없으면 그대로 둡니다. 묻지 않고 덮어쓰려면 명령 앞에 `OVERWRITE_SERVER=1`을 붙입니다. 색인이 한 번도 만들어지지 않은 설치라면 묻지 않고 이 저장소의 판으로 바꿉니다. 덮어쓴 옛 파일은 `.bak_날짜`로 남습니다.

## 무엇이 설치되나

| 것 | 자리 | 하는 일 |
|---|---|---|
| 검색 서버 | `~/obsidian-mcp-server/` | 노트를 색인하고, Claude에게 도구 둘(`search_notes` · `get_note`)을 줍니다 |
| 파이썬 환경 | `~/obsidian-mcp-server/venv/` | 컴퓨터의 다른 파이썬과 섞이지 않게 따로 둔 설치 자리입니다 |
| 색인 작업 | 볼트의 `.vscode/tasks.json` | VS Code에서 자동 작업을 허용해 두었으면 볼트를 열 때 색인을 한 번 돌립니다. 이미 있으면 건드리지 않습니다 |
| Claude 등록 | `~/.claude.json` | Claude Code가 어느 폴더에서 열려도 검색 서버를 알게 합니다 |

등록은 스크립트가 아래 한 줄로 합니다. `obsidian-search`가 이미 등록돼 있으면 건드리지 않습니다. `claude` 명령이 없으면 등록하지 않고 이 줄을 화면에 보여 주니, 터미널용 Claude Code를 설치한 뒤 터미널에 붙여 넣습니다.

```bash
claude mcp add -e VAULT_PATH="<볼트 경로>" --scope user --transport stdio obsidian-search -- ~/obsidian-mcp-server/venv/bin/python ~/obsidian-mcp-server/server.py
```

## 색인은 언제 갱신되나

VS Code에서 자동 작업을 허용해 두었으면 볼트 폴더를 열 때 한 번 돕니다. 그 설정은 [VS Code 세팅](../세팅/VS%20Code.md) 4절에 있습니다. 늘 떠 있는 작업은 만들지 않습니다. 볼트를 열 때 한 번이면 충분합니다.

바뀐 노트만 다시 읽습니다. 바뀐 노트가 몇 장이면 1분 안쪽이고, 수십 장을 한꺼번에 바꿨으면 수십 분이 걸리기도 합니다. 이 저장소를 만든 맥북(메모리 8GB)의 기록으로는 노트 3장에 25초, 80장에 22분쯤이었습니다.

자동 작업을 허용하지 않았거나 지금 바로 돌리고 싶으면 터미널에 한 줄을 칩니다.

```bash
~/obsidian-mcp-server/auto_index.sh
```

검색 기록은 기본으로 남기지 않습니다. 남기고 싶으면 등록할 때 `-e OBSIDIAN_SEARCH_LOG=1`을 더합니다. 이미 등록했으면 터미널에서 `claude mcp remove obsidian-search --scope user`로 먼저 지우고, 위 등록 한 줄의 `claude mcp add` 바로 뒤에 이 값을 넣어 다시 등록합니다. 질문과 상위 5개 결과가 `~/obsidian-mcp-server/logs/query_log.jsonl`에 쌓입니다.

## 막히면

| 증상 | 보통 원인 | 할 것 |
|---|---|---|
| Claude에 검색 도구가 안 보입니다 | 다시 켜지 않았거나 등록이 안 됐습니다 | Claude Code를 껐다 켭니다. `claude mcp list`에 `obsidian-search`가 없으면 위 등록 한 줄을 돌립니다 |
| 결과가 0개입니다 | 색인이 한 번도 안 돌았거나, 모델을 올리지 못했습니다 | 인터넷이 되는지 보고 아래의 전체 색인을 돌립니다 |
| 결과가 옛날 것입니다 | 색인이 갱신되지 않았습니다 | 위 `auto_index.sh`를 한 번 돌립니다 |
| 목록에는 있는데 연결에 실패합니다 | 옛 설치 스크립트로 깔았습니다(`mcp` 패키지가 2 이상) | 저장소를 새로 받아 `palantir/setup.sh`를 다시 돌립니다 |
| 파이썬이 없다고 멈춥니다 | 맥에 딸린 파이썬은 3.9입니다 | `brew install python@3.13` 또는 [python.org](https://www.python.org/downloads/)에서 3.13을 깔고 다시 돌립니다 |
| `아직 안 끝났다`로 끝납니다 | 등록이나 색인이 남았습니다 | 화면에 적힌 남은 한 줄을 그대로 돌립니다 |

전체 색인은 이 한 줄입니다.

```bash
cd ~/obsidian-mcp-server && VAULT_PATH="<볼트 경로>" ./venv/bin/python indexer.py --full
```

## 관련 글

- [세팅/검색 엔진.md](../세팅/검색%20엔진.md) — 뜻으로 찾는 원리와 부품
- [세팅/MCP 서버.md](../세팅/MCP%20서버.md) — Claude Code에 잇는 방법과 메모리
- [palantir/obsidian-mcp-server/](../palantir/obsidian-mcp-server/) — 설치되는 코드
