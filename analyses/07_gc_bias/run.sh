#!/usr/bin/env bash
# Анализ 07 — Picard CollectGcBiasMetrics.  Вход: 04/*.bam + референс
# Выход: results/gc_bias_metrics.txt + gc_bias_chart.pdf + gc_summary_metrics.txt
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; ROOT="$(cd "$HERE/../.." && pwd)"
source "$ROOT/config.sh"; source "$ROOT/lib/common.sh"
mkdir -p "$RES_GC"
skip_if_exists "$RES_GC/gc_bias_metrics.txt" && exit 0
activate_env "$ENV_MAPPING"; need_tool picard
log "Picard CollectGcBiasMetrics"
picard CollectGcBiasMetrics \
  I="$MARKDUP_BAM" \
  O="$RES_GC/gc_bias_metrics.txt" \
  CHART="$RES_GC/gc_bias_chart.pdf" \
  S="$RES_GC/gc_summary_metrics.txt" \
  R="$REF_FASTA"
ok "07_gc_bias готов -> $RES_GC"
