#!/usr/bin/env bash
set -euo pipefail

SKILL_NAME="vibe"
DEFAULT_INSTALL_ROOT="${HOME}/.config/opencode/skills"
RAW_BASE_DEFAULT="https://raw.githubusercontent.com/Nosenzor/vibe-plugin/main"

INSTALL_ROOT="${INSTALL_ROOT:-$DEFAULT_INSTALL_ROOT}"
RAW_BASE="${RAW_BASE:-$RAW_BASE_DEFAULT}"
MODE="copy"

usage() {
  cat <<'EOF'
Install the Vibe skill for OpenCode.

Usage:
  ./install.sh [--symlink] [--install-root PATH]

Options:
  --symlink            Symlink the local repository skill instead of copying it
  --install-root PATH  Override destination root (default: ~/.config/opencode/skills)
  -h, --help           Show this help

Environment overrides:
  INSTALL_ROOT         Destination root
  RAW_BASE             Raw GitHub base for remote installs

Examples:
  curl -fsSL https://raw.githubusercontent.com/Nosenzor/vibe-plugin/main/install.sh | bash
  ./install.sh --symlink
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --symlink)
      MODE="symlink"
      shift
      ;;
    --install-root)
      if [[ $# -lt 2 ]]; then
        printf '%s\n\n' '--install-root requires a path' >&2
        usage >&2
        exit 1
      fi
      INSTALL_ROOT="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'Unknown argument: %s\n\n' "$1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

DEST_DIR="${INSTALL_ROOT}/${SKILL_NAME}"
DEST_FILE="${DEST_DIR}/SKILL.md"
TMP_FILE="${DEST_DIR}/.SKILL.md.tmp"

SCRIPT_PATH="${BASH_SOURCE[0]-}"
LOCAL_SOURCE=""

if [[ -n "$SCRIPT_PATH" && "$SCRIPT_PATH" != "bash" && -f "$SCRIPT_PATH" ]]; then
  SCRIPT_DIR="$(cd "$(dirname "$SCRIPT_PATH")" && pwd)"
  LOCAL_SOURCE="${SCRIPT_DIR}/.opencode/skills/${SKILL_NAME}/SKILL.md"
fi

REMOTE_SOURCE="${RAW_BASE}/.opencode/skills/${SKILL_NAME}/SKILL.md"

mkdir -p "$DEST_DIR"

if [[ "$MODE" == "symlink" ]]; then
  if [[ -z "$LOCAL_SOURCE" || ! -f "$LOCAL_SOURCE" ]]; then
    printf 'Symlink mode requires a local clone of the repository.\n' >&2
    exit 1
  fi
  ln -sfn "$LOCAL_SOURCE" "$DEST_FILE"
  printf 'Symlinked %s -> %s\n' "$LOCAL_SOURCE" "$DEST_FILE"
  exit 0
fi

if [[ -n "$LOCAL_SOURCE" && -f "$LOCAL_SOURCE" ]]; then
  cp "$LOCAL_SOURCE" "$TMP_FILE"
  mv "$TMP_FILE" "$DEST_FILE"
  printf 'Installed %s to %s\n' "$LOCAL_SOURCE" "$DEST_FILE"
  exit 0
fi

if command -v curl >/dev/null 2>&1; then
  curl -fsSL "$REMOTE_SOURCE" -o "$TMP_FILE"
  mv "$TMP_FILE" "$DEST_FILE"
  printf 'Downloaded %s to %s\n' "$REMOTE_SOURCE" "$DEST_FILE"
  exit 0
fi

printf 'curl is required for remote installation. Clone the repo and run ./install.sh instead.\n' >&2
exit 1
