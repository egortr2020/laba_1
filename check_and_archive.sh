#!/usr/bin/env bash
set -euo pipefail

THRESHOLD="${1:-70}"

if [[ -d "/LOG" ]]; then
  LOG_DIR="/LOG"
else
  LOG_DIR="${LOG_DIR:-$HOME/LOG}"
fi

if [[ -d "/BACKUP" ]]; then
  BACKUP_DIR="/BACKUP"
else
  BACKUP_DIR="${BACKUP_DIR:-$HOME/BACKUP}"
fi

[[ -d "$LOG_DIR" ]]    || { echo "Нет каталога $LOG_DIR"; exit 1; }
mkdir -p "$BACKUP_DIR"

USAGE="$(df -P "$LOG_DIR" | awk 'NR==2 {gsub("%","",$5); print $5}')"
TOTAL="$(df -h "$LOG_DIR" | awk 'NR==2 {print $2}')"
USED="$(df -h "$LOG_DIR" | awk 'NR==2 {print $3}')"
AVAIL="$(df -h "$LOG_DIR" | awk 'NR==2 {print $4}')"

echo "$LOG_DIR — всего: $TOTAL | занято: $USED | свободно: $AVAIL | использовано: ${USAGE}%"
echo "   Порог X: ${THRESHOLD}%"

if (( USAGE <= THRESHOLD )); then
  echo "Порог не превышен."
  exit 0
fi

HAS_CONTENT=$(find "$LOG_DIR" -mindepth 1 -maxdepth 1 -print -quit | wc -l | tr -d ' ')
if (( HAS_CONTENT == 0 )); then
  echo "$LOG_DIR пуст."
  exit 0
fi

STAMP="$(date +%Y%m%d_%H%M%S)"
ARCHIVE="${BACKUP_DIR}/log_backup_${STAMP}.tar.gz"

echo "Порог превышен, архивация всего из $LOG_DIR → $ARCHIVE …"
tar -czf "$ARCHIVE" -C "$LOG_DIR" .

ARCH_SIZE="$(du -h "$ARCHIVE" | awk '{print $1}')"
echo "Архив создан: $ARCHIVE (размер: $ARCH_SIZE)"

echo "Очистка $LOG_DIR …"
find "$LOG_DIR" -mindepth 1 -maxdepth 1 -exec rm -rf -- {} +

USAGE2="$(df -P "$LOG_DIR" | awk 'NR==2 {gsub("%","",$5); print $5}')"
USED2="$(df -h "$LOG_DIR" | awk 'NR==2 {print $3}')"
AVAIL2="$(df -h "$LOG_DIR" | awk 'NR==2 {print $4}')"
echo "После очистки — занято: $USED2 | свободно: $AVAIL2 | использовано: ${USAGE2}%"

