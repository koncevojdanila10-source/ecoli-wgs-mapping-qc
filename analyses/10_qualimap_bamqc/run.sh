#!/usr/bin/env bash
# Анализ 10 — Qualimap bamqc.  Вход: 04/*.bam + аннотация GFF (data/U00096.gff)
# Выход: results/qualimapReport.html
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; ROOT="$(cd "$HERE/../.." && pwd)"
source "$ROOT/config.sh"; source "$ROOT/lib/common.sh"
mkdir -p "$RES_BAMQC"
if [[ ! -s "$REF_GFF" ]]; then warn "Нет $REF_GFF — пропускаю qualimap bamqc"; exit 0; fi
skip_if_exists "$RES_BAMQC/qualimapReport.html" && exit 0
activate_env "$ENV_MAPPING"; need_tool qualimap
log "Qualimap bamqc"
qualimap bamqc -bam "$MARKDUP_BAM" -gff "$REF_GFF" \
  -outdir "$RES_BAMQC" --java-mem-size="$JAVA_MEM" -c
ok "10_qualimap_bamqc готов -> $RES_BAMQC"
