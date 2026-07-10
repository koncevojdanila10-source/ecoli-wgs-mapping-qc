#!/usr/bin/env bash
# ssh/run_remote.sh — залить ЭТОТ эксперимент на сервер и запустить там в tmux.
#   REMOTE=user@host   REMOTE_DIR=~/wd/ecoli_dna   (по умолчанию)
# Примеры:
#   REMOTE=prep07@biocalc.site bash ssh/run_remote.sh
#   REMOTE=prep07@biocalc.site bash ssh/run_remote.sh --pull-results
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REMOTE="${REMOTE:?Задай REMOTE=user@host}"
REMOTE_DIR="${REMOTE_DIR:-~/wd/ecoli_dna}"
SSH_OPTS="${SSH_OPTS:--o ServerAliveInterval=60}"
MODE="${1:-run}"
log() { printf '\033[1;34m[remote]\033[0m %s\n' "$*"; }

sync_up() {
  log "rsync -> $REMOTE:$REMOTE_DIR"
  rsync -avz --delete --exclude 'data/' --exclude '*/results/' --exclude '.git/' \
    -e "ssh $SSH_OPTS" "$HERE/" "$REMOTE:$REMOTE_DIR/"
}
pull_results() {
  log "Забираю results/ и отчёты"
  mkdir -p "$HERE/_results_from_server"
  rsync -avz -e "ssh $SSH_OPTS" \
    --include '*/' --include 'results/***' --exclude '*' \
    "$REMOTE:$REMOTE_DIR/analyses/" "$HERE/_results_from_server/"
}
case "$MODE" in
  --sync-only)    sync_up ;;
  --pull-results) pull_results ;;
  run) sync_up
       log "Запуск в tmux-сессии 'ecoli' на сервере"
       ssh $SSH_OPTS "$REMOTE" \
         "cd $REMOTE_DIR && tmux new-session -d -s ecoli 'bash run_all.sh 2>&1 | tee run.log'" \
       && log "Прогресс: ssh $REMOTE 'tmux attach -t ecoli'  или  tail -f $REMOTE_DIR/run.log" ;;
  *) echo "Режимы: run | --sync-only | --pull-results"; exit 1 ;;
esac
