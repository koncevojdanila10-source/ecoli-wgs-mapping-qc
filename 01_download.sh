#!/usr/bin/env bash
# 01_download.sh — downloads the reference and the paired reads into data/.
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/config.sh"; source "$HERE/lib/common.sh"

mkdir -p "$DATA_DIR"
fetch "$REF_URL" "$REF_FASTA"
fetch "$R1_URL"  "$R1"
fetch "$R2_URL"  "$R2"

# GFF annotation for 10_qualimap_bamqc: download the .gff.gz and unpack it into $REF_GFF.
if [[ -s "$REF_GFF" ]]; then
  ok "Already done, skipping: $REF_GFF"
else
  gz="$DATA_DIR/U00096.gff.gz"
  fetch "$REF_GFF_URL" "$gz"
  log "Unpacking annotation -> $REF_GFF"
  gunzip -c "$gz" > "$REF_GFF" && rm -f "$gz" || die "Failed to unpack the GFF"
  ok "GFF ready: $REF_GFF"
fi
ok "E. coli data is in $DATA_DIR"
