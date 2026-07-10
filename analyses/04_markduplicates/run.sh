#!/usr/bin/env bash
# Анализ 04 — Picard MarkDuplicates.  Вход: 03/ecoli_sorted.bam
# Выход: results/ecoli_MarkDuplicates.bam(.bai) + dup_metrics.txt
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; ROOT="$(cd "$HERE/../.." && pwd)"
source "$ROOT/config.sh"; source "$ROOT/lib/common.sh"
mkdir -p "$RES_MARKDUP"
skip_if_exists "$MARKDUP_BAM" && exit 0
activate_env "$ENV_MAPPING"; need_tool picard; need_tool samtools
log "Picard MarkDuplicates"
picard MarkDuplicates I="$SORTED_BAM" O="$MARKDUP_BAM" M="$RES_MARKDUP/dup_metrics.txt"
samtools index "$MARKDUP_BAM"
ok "04_markduplicates готов -> $MARKDUP_BAM"
