#!/usr/bin/env bash
# Анализ 02 — индекс bwa-mem2.  Вход: data/U00096.fasta  Выход: results/ecoli_ref.*
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; ROOT="$(cd "$HERE/../.." && pwd)"
source "$ROOT/config.sh"; source "$ROOT/lib/common.sh"
mkdir -p "$RES_INDEX"
skip_if_exists "${REF_INDEX_PREFIX}.bwt.2bit.64" && exit 0
activate_env "$ENV_MAPPING"; need_tool bwa-mem2
log "bwa-mem2 index"
bwa-mem2 index -p "$REF_INDEX_PREFIX" "$REF_FASTA"
ok "02_index готов -> $RES_INDEX"
