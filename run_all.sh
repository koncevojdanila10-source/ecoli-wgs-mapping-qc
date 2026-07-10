#!/usr/bin/env bash
# run_all.sh — весь эксперимент E. coli по порядку.
#   setup -> download -> все analyses/NN_*/run.sh (по возрастанию номера)
# Запуск:
#   bash run_all.sh              # всё
#   SKIP_SETUP=1 bash run_all.sh # окружения уже есть
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/config.sh"; source "$HERE/lib/common.sh"

if [[ "${SKIP_SETUP:-0}" != "1" ]]; then bash "$HERE/00_setup.sh"; fi
bash "$HERE/01_download.sh"

for step in "$ANALYSES"/[0-9]*/run.sh; do
  log "### Анализ: $(basename "$(dirname "$step")")"
  bash "$step"
done
ok "Эксперимент E. coli завершён. Отчёт: $RES_MULTIQC/multiqc_report.html"
