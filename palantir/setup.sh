#!/bin/bash
# =============================================================================
# AI Blueprint 2030 — 검색 엔진 설치 스크립트
# =============================================================================
# 하는 일 셋:
#   1. 검색 서버(Python)를 ~/obsidian-mcp-server/ 에 설치하고 Claude Code에 등록한다
#   2. 볼트에 VS Code 색인 작업 파일(.vscode/tasks.json) 하나를 넣는다 — 이미 있으면 건드리지 않는다
#   3. 첫 색인을 돌린다 (한국어 검색 모델 KURE-v1 약 2GB를 한 번 받는다)
# 볼트 틀은 여기서 깔지 않는다. 그건 START.md가 한다.
#
# 필요한 것: 맥 · 파이썬 3.11 이상 · 빈 디스크 6GB쯤(깔고 나면 약 4GB를 쓴다)
#
# 쓰는 법 (저장소 루트에서):
#   bash palantir/setup.sh "$HOME/Documents/내 볼트"  # 볼트 경로를 첫 인자로 — 보통 이것
#   VAULT_PATH="$HOME/Documents/내 볼트" bash palantir/setup.sh   # 환경 변수로
#   bash palantir/setup.sh                          # 볼트 경로를 묻는다 (터미널에서 직접 돌릴 때)
#   키보드 입력이 없으면(Claude Code가 돌릴 때) 묻지 않는다. 인자도 환경 변수도 없으면
#   ~/Documents/Obsidian Vault 를 쓰고, 그 폴더가 없으면 멈춘다. 볼트를 새로 만들지 않는다.
#   OVERWRITE_SERVER=1 이면 이미 있는 검색 서버 파일을 묻지 않고 덮어쓴다(.bak_날짜 를 남김).
#
# Claude Code 등록은 claude mcp add --scope user 로 한다(설정은 ~/.claude.json 에 들어간다).
# 끝까지 다 됐을 때만 '설치 끝'을 찍고 0으로 끝난다. 남은 것이 있으면 무엇이 남았는지 찍고 1로 끝난다.
#
# 만들지 않는 것: 상주 작업(launchd · cron). 색인은 VSCode로 볼트를 열 때 한 번 돈다.
# =============================================================================

set -euo pipefail

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; BLUE='\033[0;34m'; BOLD='\033[1m'; NC='\033[0m'
info()    { echo -e "${BLUE}[정보]${NC}  $1"; }
success() { echo -e "${GREEN}[완료]${NC}  $1"; }
warn()    { echo -e "${YELLOW}[주의]${NC}  $1"; }
error()   { echo -e "${RED}[오류]${NC}  $1"; }
step()    { echo -e "\n${BOLD}==> $1${NC}"; }
die()     { error "$1"; exit 1; }

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
REPO_MCP_DIR="${SCRIPT_DIR}/obsidian-mcp-server"
REPO_TEMPLATE_DIR="${REPO_DIR}/vault-template"
HOME_DIR="$HOME"

# ---------------------------------------------------------------------------
# 0. 볼트 경로
# ---------------------------------------------------------------------------
step "0. 볼트 경로"
DEFAULT_VAULT="${HOME_DIR}/Documents/Obsidian Vault"
INPUT_VAULT="${1:-${VAULT_PATH:-}}"
if [ -z "$INPUT_VAULT" ]; then
    if [ -t 0 ]; then
        read -r -p "Obsidian 볼트 경로 [${DEFAULT_VAULT}]: " INPUT_VAULT || INPUT_VAULT=""
    else
        info "키보드 입력이 없어서 묻지 않는다. 볼트 경로를 바꾸려면 첫 인자나 VAULT_PATH 로 준다."
    fi
fi
VAULT_PATH="${INPUT_VAULT:-$DEFAULT_VAULT}"
VAULT_PATH="${VAULT_PATH/#\~/$HOME_DIR}"
if [ ! -d "$VAULT_PATH" ]; then
    error "볼트 폴더가 없다: ${VAULT_PATH}"
    echo "    새로 만들지 않고 멈춘다. 볼트의 전체 경로를 첫 인자로 준다:"
    echo "    bash palantir/setup.sh \"/Users/…/내 볼트\""
    exit 1
fi
VAULT_PATH="$(cd "$VAULT_PATH" && pwd)"
success "볼트 폴더: ${VAULT_PATH}"

# ---------------------------------------------------------------------------
# 1. 맥 · 빈 디스크
# ---------------------------------------------------------------------------
step "1. 맥 · 빈 디스크 확인"
[ "$(uname -s)" = "Darwin" ] || die "맥 전용이다. 이 컴퓨터에서는 돌지 않는다."
MCP_DEST="${HOME_DIR}/obsidian-mcp-server"
MODEL_DIR="${HF_HOME:-${HOME_DIR}/.cache/huggingface}/hub/models--nlpai-lab--KURE-v1"
FREE_GB=$(( $(df -Pk "$HOME_DIR" | awk 'NR==2 {print $4}') / 1048576 ))
if [ -d "${MCP_DEST}/venv" ] && [ -d "$MODEL_DIR" ]; then
    success "빈 디스크 ${FREE_GB}GB (전에 받아 둔 것이 있다)"
elif [ "$FREE_GB" -lt 4 ]; then
    die "빈 디스크가 모자란다. 약 4GB(패키지 1.6GB + 모델 2.1GB)를 쓰는데 지금 ${FREE_GB}GB 남았다. 자리를 비우고 다시 돌린다."
elif [ "$FREE_GB" -lt 6 ]; then
    warn "빈 디스크가 ${FREE_GB}GB다. 약 4GB를 쓰니 빠듯하다. 그대로 진행한다."
else
    success "빈 디스크 ${FREE_GB}GB (약 4GB를 쓴다)"
fi

# ---------------------------------------------------------------------------
# 2. 파이썬 · Claude Code
# ---------------------------------------------------------------------------
step "2. 파이썬 3.11 이상 찾기"
# 3.11 이상이고 가상환경을 만들 수 있으면 0
python_ok() {
    "$1" -c "import sys, venv, ensurepip; sys.exit(0 if sys.version_info >= (3, 11) else 1)" &>/dev/null
}
# python3 하나만 보지 않는다. 맥에 딸린 python3는 3.9라서, 따로 깐 새 판이 있어도 가려질 수 있다.
find_python() {
    local name dir path
    for name in python3.13 python3.12 python3.14 python3.11 python3; do
        for dir in "" /opt/homebrew/bin /usr/local/bin "/Library/Frameworks/Python.framework/Versions/${name#python}/bin"; do
            if [ -z "$dir" ]; then
                path="$(command -v "$name" 2>/dev/null || true)"
            else
                path="${dir}/${name}"
            fi
            [ -n "$path" ] && [ -x "$path" ] || continue
            # 개발 도구가 없는 맥에서 /usr/bin/python3 를 부르면 설치 창이 뜬다 — 부르지 않는다
            if [ "$path" = "/usr/bin/python3" ] && ! xcode-select -p &>/dev/null; then continue; fi
            if python_ok "$path"; then echo "$path"; return 0; fi
        done
    done
    return 1
}
if ! PYTHON="$(find_python)"; then
    error "파이썬 3.11 이상이 없다. 맥에 딸린 python3는 3.9라서 쓸 수 없다. 깐 뒤 이 스크립트를 다시 돌린다."
    if command -v brew &>/dev/null || [ -x /opt/homebrew/bin/brew ] || [ -x /usr/local/bin/brew ]; then
        echo "    Homebrew가 있다. 이 한 줄이면 된다:  brew install python@3.13"
    else
        echo "    https://www.python.org/downloads/ 에서 맥용(macOS) 파이썬 3.13을 내려받아 설치 창을 끝까지 누른다."
    fi
    exit 1
fi
success "파이썬 $("$PYTHON" -c 'import platform; print(platform.python_version())') — ${PYTHON}"
if [ "$("$PYTHON" -c 'import platform; print(platform.machine())')" = "x86_64" ]; then
    warn "인텔용 파이썬이다. 인텔 맥에서는 시험해 보지 않았다. 안 되면 아래에서 알리고 멈춘다."
fi
if command -v claude &>/dev/null; then
    success "claude 명령: $(command -v claude)"
else
    warn "claude 명령이 없다. 검색 서버는 깔 수 있지만 Claude Code에 등록하지 못한다: https://code.claude.com/docs/ko/setup"
fi

# ---------------------------------------------------------------------------
# 3. 검색 서버 설치
# ---------------------------------------------------------------------------
step "3. 검색 서버 설치 → ~/obsidian-mcp-server/"
[ -d "$REPO_MCP_DIR" ] || die "소스 폴더가 없다: ${REPO_MCP_DIR}"
mkdir -p "$MCP_DEST"
# 이미 검색 서버가 있으면(= 전에 설치했거나 직접 고쳐 쓰는 중) 덮어쓰기 전에 묻고, 덮어쓸 때는 백업을 남긴다
# 색인이 한 번도 만들어지지 않았으면 전에 하다가 멈춘 것이니, 묻지 않고 저장소 판으로 바꾼다(백업은 남긴다)
if [ -f "${MCP_DEST}/server.py" ] && [ ! -d "${MCP_DEST}/vault.lancedb" ]; then
    info "전에 설치하다가 멈춘 흔적이 있다. 저장소 판으로 다시 놓고 이어 간다."
elif [ -f "${MCP_DEST}/server.py" ]; then
    warn "~/obsidian-mcp-server/ 에 이미 서버 파일이 있다. 직접 고쳐 쓰는 중이면 덮어쓰지 않는 게 맞다."
    OVERWRITE="${OVERWRITE_SERVER:-}"
    [ "$OVERWRITE" = "1" ] && OVERWRITE="y"
    if [ -z "$OVERWRITE" ] && [ -t 0 ]; then
        read -r -p "저장소 판으로 덮어쓸까? 덮어쓰면 기존 파일은 .bak_날짜 로 남긴다 (y/N): " OVERWRITE || OVERWRITE=""
    fi
    if [[ ! "$OVERWRITE" =~ ^[Yy]$ ]]; then
        info "서버 파일은 그대로 두고, 패키지 · 등록 · 색인만 진행한다."
        SKIP_COPY=1
        if ! grep -qF "$VAULT_PATH" "${MCP_DEST}/indexer.py" 2>/dev/null; then
            warn "그대로 둔 서버 파일은 다른 볼트를 가리킨다. 이 볼트로 바꾸려면 앞에 OVERWRITE_SERVER=1 을 붙여 다시 돌린다."
        fi
    fi
fi
STAMP=$(date +%Y%m%d_%H%M%S)
VAULT_SED=$(printf '%s' "$VAULT_PATH" | sed -e 's/[\\|&]/\\&/g')
for f in "$REPO_MCP_DIR"/*.py "$REPO_MCP_DIR"/*.sh; do
    [ -f "$f" ] || continue
    [ "${SKIP_COPY:-0}" = "1" ] && break
    base=$(basename "$f")
    [ -f "${MCP_DEST}/${base}" ] && cp "${MCP_DEST}/${base}" "${MCP_DEST}/${base}.bak_${STAMP}"
    sed -e "s|/path/to/your/obsidian-vault|${VAULT_SED}|g" "$f" > "${MCP_DEST}/${base}"
    [ "${base##*.}" = "sh" ] && chmod +x "${MCP_DEST}/${base}"
    success "복사 ${base}"
done
MCP_PY="${MCP_DEST}/venv/bin/python"
MCP_SERVER="${MCP_DEST}/server.py"
if [ -d "${MCP_DEST}/venv" ] && ! python_ok "$MCP_PY"; then
    warn "전에 만든 가상환경의 파이썬이 3.11보다 낮거나 깨졌다 — 지우고 다시 만든다"
    rm -rf "${MCP_DEST}/venv"
fi
if [ ! -d "${MCP_DEST}/venv" ]; then
    info "Python 가상환경을 만든다..."
    "$PYTHON" -m venv "${MCP_DEST}/venv" || die "가상환경을 만들지 못했다. 위 오류를 본다. 쓴 파이썬: ${PYTHON}"
    success "가상환경 생성"
else
    success "가상환경이 이미 있다 — 그대로 쓴다"
fi
info "Python 패키지를 설치한다 (약 1.6GB, 몇 분 걸린다)..."
"$MCP_PY" -m pip install --upgrade pip --quiet || die "pip를 새로 받지 못했다. 인터넷 연결을 보고 다시 돌린다."
# mcp 는 2부터 server.py 가 쓰는 mcp.server.fastmcp 가 없어서 2 아래로 묶는다.
# pandas 는 indexer.py 가 바뀐 노트만 색인할 때 쓴다.
"$MCP_PY" -m pip install --quiet sentence-transformers lancedb langchain-text-splitters "mcp[cli]<2" pandas \
    || die "패키지를 설치하지 못했다. 위 오류를 본다. 인터넷 연결이나 빈 디스크 때문이면 고친 뒤 다시 돌린다."
success "패키지 설치"

info "검색 서버가 불러와지는지 본다 (처음에는 조금 걸린다)..."
if ! (cd "$MCP_DEST" && VAULT_PATH="$VAULT_PATH" "$MCP_PY" -c "import pandas, server, indexer"); then
    error "검색 서버가 불러와지지 않는다. 까닭은 바로 위 오류의 마지막 줄이다. 등록하지 않고 멈춘다."
    [ "${SKIP_COPY:-0}" = "1" ] && echo "    서버 파일을 그대로 두었다. 저장소 판으로 바꾸려면 앞에 OVERWRITE_SERVER=1 을 붙여 다시 돌린다."
    exit 1
fi
success "검색 서버 확인"

# ---------------------------------------------------------------------------
# 4. Claude Code에 등록
# ---------------------------------------------------------------------------
step "4. Claude Code에 검색 서버 등록 (claude mcp add, 사용자 범위)"
REGISTER_CMD="claude mcp add -e VAULT_PATH=\"${VAULT_PATH}\" --scope user --transport stdio obsidian-search -- \"${MCP_PY}\" \"${MCP_SERVER}\""
REGISTERED="안 함"
if command -v claude &>/dev/null; then
    if CURRENT="$(claude mcp get obsidian-search 2>/dev/null)"; then
        success "obsidian-search 가 이미 등록돼 있다 — 건드리지 않는다"
        if [[ "$CURRENT" != *"$VAULT_PATH"* ]]; then
            warn "등록된 볼트가 이 볼트와 다른 것 같다. 이 볼트로 다시 등록하려면:"
            echo "    claude mcp remove obsidian-search --scope user"
            echo "    ${REGISTER_CMD}"
        fi
        REGISTERED="이미 있음"
    elif claude mcp add -e VAULT_PATH="${VAULT_PATH}" --scope user --transport stdio obsidian-search -- "${MCP_PY}" "${MCP_SERVER}"; then
        success "등록: obsidian-search (사용자 범위, ~/.claude.json)"
        REGISTERED="함"
    else
        warn "등록이 실패했다. 터미널에 이 한 줄을 붙여 넣는다:"
        echo "    ${REGISTER_CMD}"
    fi
else
    warn "claude 명령이 없어서 등록하지 않았다. 터미널용 Claude Code를 설치한 뒤 터미널에 이 한 줄을 붙여 넣는다:"
    echo "    ${REGISTER_CMD}"
fi

# ---------------------------------------------------------------------------
# 5. 볼트를 열 때 도는 색인 작업 — 파일 하나, 없을 때만
# ---------------------------------------------------------------------------
step "5. VS Code 색인 작업 파일"
TASKS_SRC="${REPO_TEMPLATE_DIR}/.vscode/tasks.json"
TASKS_DST="${VAULT_PATH}/.vscode/tasks.json"
if [ ! -f "$TASKS_DST" ]; then
    mkdir -p "${VAULT_PATH}/.vscode"
    cp "$TASKS_SRC" "$TASKS_DST"
    success "넣음: .vscode/tasks.json"
elif grep -q "auto_index.sh" "$TASKS_DST"; then
    success "이미 들어 있다: .vscode/tasks.json"
else
    warn ".vscode/tasks.json 이 이미 있어서 건드리지 않았다. 색인 작업은 들어 있지 않다. 옮겨 넣을 것: ${TASKS_SRC}"
fi

# ---------------------------------------------------------------------------
# 6. 첫 색인
# ---------------------------------------------------------------------------
step "6. 첫 색인 (한국어 검색 모델 KURE-v1 약 2GB를 한 번 받는다)"
INDEXED="안 됨"
INDEX_CMD="cd ~/obsidian-mcp-server && VAULT_PATH=\"${VAULT_PATH}\" ./venv/bin/python indexer.py --full"
if VAULT_PATH="$VAULT_PATH" "$MCP_PY" "${MCP_DEST}/indexer.py" --full && [ -d "${MCP_DEST}/vault.lancedb" ]; then
    success "첫 색인 완료"
    INDEXED="됨"
else
    warn "색인이 끝나지 않았다. 까닭은 바로 위에 있다. 고친 뒤 이 한 줄만 다시 돌린다:"
    echo "    ${INDEX_CMD}"
fi

# ---------------------------------------------------------------------------
# 끝
# ---------------------------------------------------------------------------
DONE=1
[ "$REGISTERED" = "안 함" ] && DONE=0
[ "$INDEXED" = "안 됨" ] && DONE=0
echo ""
echo -e "${BOLD}============================================${NC}"
if [ "$DONE" = "1" ]; then
    echo -e "${GREEN}${BOLD}  설치 끝${NC}"
else
    echo -e "${YELLOW}${BOLD}  아직 안 끝났다 — 아래에 남은 것이 있다${NC}"
fi
echo -e "${BOLD}============================================${NC}"
echo ""
echo "  볼트            ${VAULT_PATH}"
echo "  검색 서버       ~/obsidian-mcp-server/"
echo "  Claude 등록     ${REGISTERED}"
echo "  첫 색인         ${INDEXED}"
echo ""
if [ "$DONE" = "0" ]; then
    [ "$REGISTERED" = "안 함" ] && echo "  남은 등록:  ${REGISTER_CMD}"
    [ "$INDEXED" = "안 됨" ] && echo "  남은 색인:  ${INDEX_CMD}"
    echo ""
    exit 1
fi
echo -e "${BOLD}다음:${NC}"
echo "  1. 확인한다: claude mcp list 에 obsidian-search 가 연결됨(Connected)으로 나온다"
echo "  2. Claude Code를 새로 연다"
echo "  3. 물어 본다: 내 노트에서 결정을 미루는 이유를 찾아줘"
echo "  색인은 VSCode로 볼트를 열 때 한 번 돈다 (손으로: ~/obsidian-mcp-server/auto_index.sh)"
echo ""
