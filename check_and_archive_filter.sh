#!/usr/bin/env bash
set -euo pipefail

THRESHOLD="${1:-70}"

KEEP_N="${2:-5}"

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

[[ -d "$LOG_DIR" ]] || { echo "Папки $LOG_DIR не существует."; exit 1; }
mkdir -p "$BACKUP_DIR"

USAGE="$(df -P "$LOG_DIR" | awk 'NR==2 {gsub("%","",$5); print $5}')"
echo "$LOG_DIR заполнен на ${USAGE}%. Порог: ${THRESHOLD}%."

if (( USAGE <= THRESHOLD )); then
  echo "Порог не превышен."
  exit 0
fi

echo "Порог превышен — архивирование с фильтрацией (сохранено $KEEP_N последних файлов)"

ALL_FILES=$(ls -t "$LOG_DIR")

TOTAL_FILES=$(echo "$ALL_FILES" | wc -l | tr -d ' ')
if (( TOTAL_FILES <= KEEP_N )); then
  echo "Файлов всего $TOTAL_FILES — нечего архивировать."
  exit 0
fi

TO_ARCHIVE=$(echo "$ALL_FILES" | tail -n +$((KEEP_N + 1)))

STAMP=$(date +%Y%m%d_%H%M%S)
ARCHIVE="${BACKUP_DIR}/log_backup_filtered_${STAMP}.tar.gz"

echo "$TO_ARCHIVE" | tar -czf "$ARCHIVE" -C "$LOG_DIR" -T -
echo "Архив создан: $ARCHIVE"
echo "$TO_ARCHIVE" | xargs -I {} rm -f "$LOG_DIR/{}"

echo "Старые файлы удалены. Оставлены только $KEEP_N последних."

if [[ -f "./check_and_archive.sh" ]]; then
  echo "Финальная проверка"
  ./check_and_archive.sh "$THRESHOLD"
else
  echo "Скрипт check_and_archive.sh не найден "
fi

