#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIGS_DIR="$(cd "${SCRIPT_DIR}/../configs" && pwd)"

CHECK_ONLY=0
FORCE_RUST=0
FORCE_HUSKY=0
TARGET=""

usage() {
  cat <<'EOF'
Usage: sync-standards.sh [--check] [--rust] [--husky] <target-repo-dir>

Synchronizes (or checks for drift against) canonical pokax organization files:
  Always:       .editorconfig, LICENSE, commitlint.config.mjs
  If Rust repo: rustfmt.toml (auto-detected via Cargo.toml, or --rust)
  If Husky:     .husky/commit-msg (auto-detected via .husky/ or package.json, or --husky)

Options:
  --check   Do not modify files; exit non-zero if any managed file is missing or differs
  --rust    Include rustfmt.toml even if Cargo.toml is absent
  --husky   Include .husky/commit-msg even if .husky/ and package.json are absent
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --check) CHECK_ONLY=1; shift ;;
    --rust)  FORCE_RUST=1; shift ;;
    --husky) FORCE_HUSKY=1; shift ;;
    -h|--help) usage; exit 0 ;;
    -*) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
    *)
      if [[ -n "$TARGET" ]]; then
        echo "Multiple target directories provided" >&2
        usage >&2
        exit 2
      fi
      TARGET="$1"
      shift
      ;;
  esac
done

if [[ -z "$TARGET" || ! -d "$TARGET" ]]; then
  echo "Error: target directory is required and must exist." >&2
  usage >&2
  exit 2
fi

TARGET="$(cd "$TARGET" && pwd)"
DRIFT=0

sync_file() {
  local rel_src="$1"
  local rel_dst="$2"
  local exec_bit="${3:-0}"
  local src="${CONFIGS_DIR}/${rel_src}"
  local dst="${TARGET}/${rel_dst}"

  if [[ "$CHECK_ONLY" -eq 1 ]]; then
    if [[ ! -f "$dst" ]]; then
      echo "[DRIFT] Missing org standard file: ${rel_dst}" >&2
      DRIFT=$((DRIFT + 1))
      return
    fi
    if ! cmp -s "$src" "$dst"; then
      echo "[DRIFT] File differs from pokax/.github/configs/${rel_src}: ${rel_dst}" >&2
      diff -u "$src" "$dst" || true
      DRIFT=$((DRIFT + 1))
      return
    fi
    if [[ "$exec_bit" -eq 1 && ! -x "$dst" ]]; then
      echo "[DRIFT] Missing executable bit on: ${rel_dst}" >&2
      DRIFT=$((DRIFT + 1))
      return
    fi
    echo "[OK] ${rel_dst}"
  else
    mkdir -p "$(dirname "$dst")"
    cp "$src" "$dst"
    if [[ "$exec_bit" -eq 1 ]]; then
      chmod +x "$dst"
    fi
    echo "[SYNCED] ${rel_dst}"
  fi
}

sync_file ".editorconfig" ".editorconfig" 0
sync_file "LICENSE" "LICENSE" 0
sync_file "commitlint.config.mjs" "commitlint.config.mjs" 0

if [[ "$FORCE_RUST" -eq 1 || -f "${TARGET}/Cargo.toml" ]]; then
  sync_file "rustfmt.toml" "rustfmt.toml" 0
fi

if [[ "$FORCE_HUSKY" -eq 1 || -d "${TARGET}/.husky" || -f "${TARGET}/package.json" ]]; then
  sync_file "husky/commit-msg" ".husky/commit-msg" 1
fi

if [[ "$CHECK_ONLY" -eq 1 && "$DRIFT" -gt 0 ]]; then
  echo "" >&2
  echo "Found ${DRIFT} standards drift issue(s). Run pokax/.github/scripts/sync-standards.sh to reconcile." >&2
  exit 1
fi
