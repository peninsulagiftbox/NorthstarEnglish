#!/bin/zsh
set -eu
SCRIPT_DIR="${0:A:h}"
read -r 'APPROVAL?请输入独立确认的安装审批JSON完整路径: '
read -r 'REVIEW?请输入真人课程审校及使用权JSON完整路径: '
exec python3 "$SCRIPT_DIR/personal-beta.py" install --approval-record "$APPROVAL" --content-signoff "$REVIEW" --candidate /Users/wangshiqi/.codex/worktrees/northstar-r3-rel-g2/NorthstarEnglish
