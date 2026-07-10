#!/usr/bin/env bash
# 01_download.sh — скачивает референс и парные риды в data/.
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/config.sh"; source "$HERE/lib/common.sh"

mkdir -p "$DATA_DIR"
fetch "$REF_URL" "$REF_FASTA"
fetch "$R1_URL"  "$R1"
fetch "$R2_URL"  "$R2"
[[ -s "$REF_GFF" ]] || warn "Нет $REF_GFF — анализ 10_qualimap_bamqc будет пропущен (доложи GFF вручную)."
ok "E. coli данные в $DATA_DIR"
