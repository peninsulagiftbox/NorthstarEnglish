#!/bin/zsh
set -eu
SCRIPT_DIR="${0:A:h}"
# Run only after separate installation approval and signed content/rights review.
exec python3 "$SCRIPT_DIR/personal-beta.py" install --execute-approved-install --initialize-reviewed-demo --candidate /Users/wangshiqi/.codex/worktrees/northstar-r3-rel-g2/NorthstarEnglish
