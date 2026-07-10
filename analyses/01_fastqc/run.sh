#!/usr/bin/env bash
# Анализ 01 — FastQC исходных ридов.  Вход: data/*.fastq.gz  Выход: results/
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; ROOT="$(cd "$HERE/../.." && pwd)"
source "$ROOT/config.sh"; source "$ROOT/lib/common.sh"
mkdir -p "$RES_FASTQC"
skip_if_exists "$RES_FASTQC/${SRR}_1_fastqc.zip" && exit 0
activate_env "$ENV_QC"; need_tool fastqc
log "FastQC"
fastqc -t "$THREADS" -o "$RES_FASTQC" "$R1" "$R2"
ok "01_fastqc готов -> $RES_FASTQC"
