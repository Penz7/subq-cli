#!/usr/bin/env bash
# Thanh trạng thái của DAIDE CODE. Claude Code gửi JSON phiên qua stdin.
input="$(cat)"
dir="$(printf '%s' "$input" | sed -n 's/.*"current_dir"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -1)"
model="${DAIDE_MODEL_LABEL:-subq-savant}"
printf '\033[1;38;5;45m◆ DAIDE CODE\033[0m \033[2m│ %s │ %s\033[0m' "$model" "${dir/#$HOME/~}"
