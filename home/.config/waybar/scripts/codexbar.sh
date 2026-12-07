#!/usr/bin/env bash
# Usage: codexbar.sh [codex|claude]
set -o pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROVIDER="${1:-codex}"

case "$PROVIDER" in
    codex) NAME="Codex" ICON=$'\uec81' ICON_COLOR="#10a37f" ;;  # nf-cod-openai
    claude) NAME="Claude" ICON=$'\uec82' ICON_COLOR="#d97757" ;;  # nf-cod-claude
    *) echo "Unsupported provider: $PROVIDER" >&2; exit 2 ;;
esac

"${CODEXBAR_BIN:-${HOME}/.local/bin/codexbar}" usage --provider "$PROVIDER" --source oauth --format json --no-color 2>/dev/null |
    jq -ce --arg name "$NAME" --arg icon "$ICON" --arg icon_color "$ICON_COLOR" -f "$SCRIPT_DIR/codexbar.jq" ||
    jq -nc --arg name "$NAME" --arg icon "$ICON" --arg icon_color "$ICON_COLOR" \
        '{text: "<span foreground=\"\($icon_color)\">\($icon)</span>  —", tooltip: "\($name) usage unavailable", class: "stale", percentage: 0}'
