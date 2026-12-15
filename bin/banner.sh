#!/usr/bin/env bash
# Logo DAIDE CODE (màu gradient cyan -> tím). Dùng: source banner.sh; daide_banner
daide_banner() {
  local colors=(51 45 39 33 63 99 135 171 177 213 219 225)
  local lines=(
    "██████╗  █████╗ ██╗██████╗ ███████╗"
    "██╔══██╗██╔══██╗██║██╔══██╗██╔════╝"
    "██║  ██║███████║██║██║  ██║█████╗  "
    "██║  ██║██╔══██║██║██║  ██║██╔══╝  "
    "██████╔╝██║  ██║██║██████╔╝███████╗"
    "╚═════╝ ╚═╝  ╚═╝╚═╝╚═════╝ ╚══════╝"
    "   ██████╗ ██████╗ ██████╗ ███████╗"
    "  ██╔════╝██╔═══██╗██╔══██╗██╔════╝"
    "  ██║     ██║   ██║██║  ██║█████╗  "
    "  ██║     ██║   ██║██║  ██║██╔══╝  "
    "  ╚██████╗╚██████╔╝██████╔╝███████╗"
    "   ╚═════╝ ╚═════╝ ╚═════╝ ╚══════╝"
  )
  local i
  if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
    echo
    for i in "${!lines[@]}"; do printf '  \033[1;38;5;%sm%s\033[0m\n' "${colors[$i]}" "${lines[$i]}"; done
    printf '\n  \033[2m%s\033[0m\n\n' "${1:-model SubQ Savant · chạy trên Claude Code}"
  else
    echo; for i in "${!lines[@]}"; do echo "  ${lines[$i]}"; done; echo; echo "  ${1:-model SubQ Savant · chạy trên Claude Code}"; echo
  fi
}
