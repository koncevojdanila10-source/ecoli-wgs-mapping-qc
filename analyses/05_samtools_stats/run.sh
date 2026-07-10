#!/usr/bin/env bash
# Анализ 05 — samtools stats.  Вход: 04/ecoli_MarkDuplicates.bam  Выход: results/samtools.stats
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; ROOT="$(cd "$HERE/../.." && pwd)"
source "$ROOT/config.sh"; source "$ROOT/lib/common.sh"
mkdir -p "$RES_STATS"
skip_if_exists "$RES_STATS/samtools.stats" && exit 0
activate_env "$ENV_MAPPING"; need_tool samtools
log "samtools stats"
samtools stats "$MARKDUP_BAM" > "$RES_STATS/samtools.stats"
ok "05_samtools_stats готов -> $RES_STATS"
