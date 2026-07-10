#!/usr/bin/env bash
# 01_download.sh — скачивает референс и парные риды в data/.
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/config.sh"; source "$HERE/lib/common.sh"

mkdir -p "$DATA_DIR"
fetch "$REF_URL" "$REF_FASTA"
fetch "$R1_URL"  "$R1"
fetch "$R2_URL"  "$R2"

# GFF-аннотация для 10_qualimap_bamqc: качаем .gff.gz и распаковываем в $REF_GFF.
if [[ -s "$REF_GFF" ]]; then
  ok "Уже готово, пропускаю: $REF_GFF"
else
  gz="$DATA_DIR/U00096.gff.gz"
  fetch "$REF_GFF_URL" "$gz"
  log "Распаковываю аннотацию -> $REF_GFF"
  gunzip -c "$gz" > "$REF_GFF" && rm -f "$gz" || die "Не удалось распаковать GFF"
  ok "GFF готов: $REF_GFF"
fi
ok "E. coli данные в $DATA_DIR"
