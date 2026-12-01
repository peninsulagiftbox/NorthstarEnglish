#!/bin/zsh
set -eu
SCRIPT_DIR="${0:A:h}"
read -r 'BACKUP_FOLDER?请输入备份目录完整路径（只恢复到独立新资源）: '
exec python3 "$SCRIPT_DIR/personal-beta.py" restore --backup-folder "$BACKUP_FOLDER"
