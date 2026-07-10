#!/usr/bin/env bash
# Анализ 11 — MultiQC: собирает результаты всех анализов эксперимента в один отчёт.
# Вход: analyses/*/results  Выход: results/multiqc_report.html
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; ROOT="$(cd "$HERE/../.." && pwd)"
source "$ROOT/config.sh"; source "$ROOT/lib/common.sh"
mkdir -p "$RES_MULTIQC"
activate_env "$ENV_QC"; need_tool multiqc
log "MultiQC по $ANALYSES (кроме самого 11_multiqc)"
multiqc --force -o "$RES_MULTIQC" -n multiqc_report \
  --ignore "$RES_MULTIQC" "$ANALYSES"
ok "11_multiqc готов -> $RES_MULTIQC/multiqc_report.html"
