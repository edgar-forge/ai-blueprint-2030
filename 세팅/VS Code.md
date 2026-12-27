# VS Code 세팅

VS Code는 볼트의 노트와 Claude Code를 한 창에 나란히 띄워 주는 프로그램입니다. 옵시디언은 노트를 쓰고 읽는 곳, VS Code는 Claude와 같이 일하는 곳입니다.

윈도우에서는 아래의 Cmd를 Ctrl로 읽으면 됩니다.

---

## VS Code가 무엇이고, 왜 쓰나

먼저 Claude Code를 쓰는 까닭부터입니다. 웹에서 쓰는 AI에게는 내 파일을 하나하나 올려 줘야 합니다. Claude Code는 내 컴퓨터에서 돌아서, 볼트 폴더에 직접 들어가 필요한 노트를 알아서 찾아 봅니다. 글쓰기 · 코딩 · 디자인까지 웬만한 일을 다 시킬 수 있다는 것도 까닭입니다. 「뭐 그냥 만능이라서 써요」 (강의 1챕터)

그런데 Claude Code만 깔면 까만 터미널 창에서 써야 합니다. 「이러면 좀 많이 불편하잖아요」 (강의 1챕터) VS Code는 원래 개발자가 코드를 쓰는 프로그램인데, 여기에 Claude Code를 확장으로 붙이면 한쪽에 노트를 띄워 놓고 바로 옆에서 Claude와 이야기할 수 있습니다. 코드를 쓸 줄 몰라도 됩니다.

---

## 1. 설치

https://code.visualstudio.com 에서 내려받아 설치합니다.

---

## 2. 확장 둘

왼쪽 막대의 확장(Extensions) 아이콘을 누르고, 이름으로 찾아 설치(Install)를 누릅니다.

- **Claude Code** (만든 곳 Anthropic, ID `anthropic.claude-code`): VS Code 안에서 Claude를 불러 볼트 파일을 읽고 쓰게 합니다. 처음 쓸 때 Claude 계정 로그인을 묻습니다.
- **Korean Language Pack for Visual Studio Code** (만든 곳 Microsoft, ID `MS-CEINTL.vscode-language-pack-ko`): 메뉴를 한국어로 바꿉니다. 설치 뒤 다시 시작하라는 안내가 뜨면 따릅니다.

START로 세팅할 때 VS Code가 깔려 있으면 Claude가 이 둘을 대신 넣습니다. 직접 넣을 때 터미널이 익숙하면 두 줄로도 됩니다.

```bash
code --install-extension anthropic.claude-code
code --install-extension MS-CEINTL.vscode-language-pack-ko
```

`code` 명령이 없다고 나오면 VS Code에서 명령 팔레트(Cmd+Shift+P)를 열고 Shell Command: Install 'code' command in PATH를 한 번 실행합니다.

---

## 3. 볼트 폴더를 열면 Claude Code가 보입니다

1. 파일 → 폴더 열기(Open Folder)로 볼트 폴더를 엽니다.
2. 이 폴더를 만든 사람을 신뢰하는지 물으면 신뢰한다를 고릅니다. 직접 만든 볼트라서 그렇게 해도 됩니다.
3. 화면에 생긴 Claude 아이콘을 누르거나, 명령 팔레트(Cmd+Shift+P)에 Claude Code를 쳐서 창을 엽니다.

Claude는 볼트에서 일을 시작할 때 볼트의 `CLAUDE.md`를 먼저 읽습니다. 그래서 볼트 폴더를 열고 Claude를 부르는 것이 기본 자세입니다. `CLAUDE.md`가 무엇이고 어떻게 고치는지는 볼트의 `1. Project/세컨브레인 만들기/CLAUDE.md는 라우터다 — 쓰면서 고친다.md`에 있습니다.

Claude와 일할 때는 둘만 기억하면 됩니다.

- **대화창 하나에는 한 가지 맥락만.** Claude는 말을 걸 때마다 그 창의 대화를 처음부터 다시 읽습니다. 다른 일을 섞으면 사용량이 더 들고, Claude도 헷갈립니다. 다른 일은 새 대화로 엽니다.
- **일에 따라 나눠 시킵니다.** 「절차가 명확하면 오토 아직 정리가 되지 않았다면 플랜」 (강의 3챕터) 오토 모드는 하나하나 묻지 않고 쭉 진행하고, 플랜 모드는 바로 진행하지 않고 어떻게 할지 계획부터 보여 줍니다. 볼트를 갓 만들어 Claude가 나를 잘 모를 때는 플랜부터 쓰는 편이 낫습니다.

---

## 4. 검색 엔진을 깐 사람만: 볼트를 열 때 색인

검색 엔진은 세팅하고 1주쯤 뒤에 붙입니다([검색 엔진.md](검색%20엔진.md)). 그때 설치 스크립트가 볼트에 `.vscode/tasks.json`을 넣습니다. 그 전이면 이 절은 넘어가도 됩니다.

이 파일에는 작업이 하나 들어 있습니다. VS Code가 볼트 폴더를 열 때 한 번, 바뀐 노트만 골라 검색 엔진의 찾아보기 목록(색인)을 새로 만듭니다. 컴퓨터에 늘 떠 있는 자동 작업은 만들지 않습니다. 볼트를 열 때 한 번이면 충분합니다.

이 작업이 저절로 돌려면 VS Code에서 자동 작업이 허용돼 있어야 합니다. 설정(Cmd+,)에서 `task.allowAutomaticTasks`를 찾아 `on`으로 둡니다. 사용자 설정 파일(settings.json)에 직접 적는다면 아래 한 줄입니다.

```json
"task.allowAutomaticTasks": "on"
```

START로 세팅할 때는 이 파일을 넣지 않습니다. 그래서 검색 엔진을 붙이기 전에는 이 설정을 건드릴 일이 없습니다.

「」 안은 성원이 온라인 강의에서 한 말 그대로입니다. 나머지 문장은 설명을 위해 정리한 것입니다.
