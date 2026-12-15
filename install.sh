#!/usr/bin/env bash
# Cài subq-cli: venv LiteLLM riêng, file .env, thư mục cấu hình Claude riêng, lệnh `subq`
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="${SUBQ_BIN_DIR:-$HOME/.local/bin}"
cd "$ROOT"

need() { command -v "$1" >/dev/null 2>&1 || { echo "Thiếu '$1'. $2"; exit 1; }; }
need claude "Cài Claude Code trước: https://code.claude.com/docs/en/setup"
need curl   "Cài curl."
need lsof   "Cài lsof."
need openssl "Cài openssl."

echo "1/4 Tạo môi trường Python riêng và cài LiteLLM proxy ..."
if command -v uv >/dev/null 2>&1; then
  [[ -d .venv ]] || uv venv -q .venv --python 3.12
  uv pip install -q --python .venv/bin/python 'litellm[proxy]>=1.113'
else
  need python3 "Cài Python 3.10+ hoặc uv (https://docs.astral.sh/uv/)."
  [[ -d .venv ]] || python3 -m venv .venv
  .venv/bin/pip install -q --upgrade pip 'litellm[proxy]>=1.113'
fi

echo "2/4 Tạo file .env ..."
if [[ ! -f .env ]]; then
  ( umask 077; printf 'SUBQ_API_KEY=\nPROXY_MASTER_KEY=sk-subq-local-%s\n' "$(openssl rand -hex 12)" > .env )
else
  echo "    .env đã có, giữ nguyên."
fi

echo "3/4 Tạo thư mục cấu hình Claude riêng (claude-home/) ..."
mkdir -p claude-home logs
[[ -f claude-home/settings.json ]] || cp templates/settings.json claude-home/settings.json
[[ -f claude-home/.claude.json ]]  || printf '{"hasCompletedOnboarding": true, "theme": "dark"}\n' > claude-home/.claude.json

echo "4/4 Tạo lệnh subq trong $BIN_DIR ..."
chmod +x bin/subq
mkdir -p "$BIN_DIR"
ln -sf "$ROOT/bin/subq" "$BIN_DIR/subq"
case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) echo "    Lưu ý: $BIN_DIR chưa có trong PATH. Thêm dòng sau vào ~/.zshrc hoặc ~/.bashrc:"
     echo "    export PATH=\"$BIN_DIR:\$PATH\"" ;;
esac

echo
echo "Xong. Tiếp theo:"
echo "  subq key    # dán SubQ API key"
echo "  subq test   # kiểm tra key"
echo "  subq        # mở Claude Code chạy bằng SubQ"
