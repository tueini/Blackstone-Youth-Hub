#!/usr/bin/env bash
# Copy the gitignored public/js/config.js into this Youth tree before a hosting deploy.
# Never prints the file contents. Never commits the file.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEST="$ROOT/public/js/config.js"

log_meta() {
  local path="$1" label="$2"
  local bytes sha
  bytes="$(wc -c < "$path" | tr -d ' ')"
  sha="$(shasum -a 256 "$path" | awk '{print $1}')"
  echo "ensure-youth-config: ${label} (${bytes} bytes, sha256=${sha})"
}

if [[ -s "$DEST" ]]; then
  log_meta "$DEST" "public/js/config.js already present"
  exit 0
fi

SRC=""
if [[ -n "${YOUTH_CONFIG_JS:-}" && -s "${YOUTH_CONFIG_JS}" ]]; then
  SRC="$YOUTH_CONFIG_JS"
  SRC_LABEL="YOUTH_CONFIG_JS"
elif [[ -s "$HOME/Documents/0Church/Blackstone_Ward/zzWeb/BW_Youth/public/js/config.js" ]]; then
  SRC="$HOME/Documents/0Church/Blackstone_Ward/zzWeb/BW_Youth/public/js/config.js"
  SRC_LABEL="zzWeb/BW_Youth/public/js/config.js"
fi

if [[ -z "$SRC" ]]; then
  echo "ensure-youth-config: ERROR: public/js/config.js is missing and is gitignored." >&2
  echo "Copy a known-good config.js into public/js/ (do not commit it), or set YOUTH_CONFIG_JS to that file, then retry the deploy." >&2
  exit 1
fi

mkdir -p "$(dirname "$DEST")"
cp "$SRC" "$DEST"
log_meta "$DEST" "copied config.js from ${SRC_LABEL}"
