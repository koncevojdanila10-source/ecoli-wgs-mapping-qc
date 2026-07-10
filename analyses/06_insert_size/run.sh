#!/usr/bin/env bash
# Анализ 06 — Picard CollectInsertSizeMetrics.  Вход: 04/*.bam
# Выход: results/insert_size_metrics.txt + insert_size_histogram.pdf
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; ROOT="$(cd "$HERE/../.." && pwd)"
source "$ROOT/config.sh"; source "$ROOT/lib/common.sh"
mkdir -p "$RES_INSERT"
skip_if_exists "$RES_INSERT/insert_size_metrics.txt" && exit 0
activate_env "$ENV_MAPPING"; need_tool picard
log "Picard CollectInsertSizeMetrics"
picard CollectInsertSizeMetrics \
  I="$MARKDUP_BAM" \
  O="$RES_INSERT/insert_size_metrics.txt" \
  H="$RES_INSERT/insert_size_histogram.pdf"
ok "06_insert_size готов -> $RES_INSERT"
