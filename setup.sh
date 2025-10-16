#!/usr/bin/env bash
set -euo pipefail

DISKS_DIR="$HOME/Disks"
LOG_DMG="$DISKS_DIR/LOG.dmg"
BKP_DMG="$DISKS_DIR/BACKUP.dmg"

LOG_MNT="$HOME/LOG"
BKP_MNT="$HOME/BACKUP"

SIZE="1g"

mkdir -p "$DISKS_DIR" "$LOG_MNT" "$BKP_MNT"

cmd="${1:-attach}"  # attach, detach , recreate

case "$cmd" in
  attach)
    [[ -f "$LOG_DMG" ]] || hdiutil create -size "$SIZE" -fs HFS+ -volname LOG "$LOG_DMG" >/dev/null
    [[ -f "$BKP_DMG" ]] || hdiutil create -size "$SIZE" -fs HFS+ -volname BACKUP "$BKP_DMG" >/dev/null

    hdiutil attach "$LOG_DMG" -mountpoint "$LOG_MNT" >/dev/null
    hdiutil attach "$BKP_DMG" -mountpoint "$BKP_MNT" >/dev/null

    echo "Смонтировано:"
    df -h "$LOG_MNT" "$BKP_MNT"
    ;;

  detach)
    hdiutil detach "$LOG_MNT" >/dev/null || true
    hdiutil detach "$BKP_MNT" >/dev/null || true
    echo "Отмонтировано."
    ;;

  recreate)
    hdiutil detach "$LOG_MNT" >/dev/null || true
    hdiutil detach "$BKP_MNT" >/dev/null || true
    rm -f "$LOG_DMG" "$BKP_DMG"

    hdiutil create -size "$SIZE" -fs HFS+ -volname LOG "$LOG_DMG" >/dev/null
    hdiutil create -size "$SIZE" -fs HFS+ -volname BACKUP "$BKP_DMG" >/dev/null
    hdiutil attach "$LOG_DMG" -mountpoint "$LOG_MNT" >/dev/null
    hdiutil attach "$BKP_DMG" -mountpoint "$BKP_MNT" >/dev/null

    echo "Пересоздано и смонтировано заново."
    df -h "$LOG_MNT" "$BKP_MNT"
    ;;

  *)
    echo "Использование: $0 [attach|detach|recreate]"; exit 1;;
esac

