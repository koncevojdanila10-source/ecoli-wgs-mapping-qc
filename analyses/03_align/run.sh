#!/usr/bin/env bash
# Анализ 03 — выравнивание bwa-mem2 mem (paired-end) + sort/index.
# Вход: индекс (02) + риды (data)  Выход: results/ecoli_sorted.bam(.bai)
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; ROOT="$(cd "$HERE/../.." && pwd)"
source "$ROOT/config.sh"; source "$ROOT/lib/common.sh"
mkdir -p "$RES_ALIGN"
skip_if_exists "$SORTED_BAM" && exit 0
activate_env "$ENV_MAPPING"; need_tool bwa-mem2; need_tool samtools
log "bwa-mem2 mem -> samtools sort"
bwa-mem2 mem -M -Y -t "$THREADS" \
  -R "@RG\tID:${SRR}\tSM:${SAMPLE}\tLB:lib1\tPL:ILLUMINA" \
  "$REF_INDEX_PREFIX" "$R1" "$R2" \
  | samtools sort -@ "$THREADS" -o "$SORTED_BAM" -
samtools index "$SORTED_BAM"
ok "03_align готов -> $SORTED_BAM"
