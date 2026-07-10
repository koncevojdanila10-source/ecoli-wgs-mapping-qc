#!/usr/bin/env bash
# Анализ 08 — preseq lc_extrap (кривая насыщения библиотеки).  Вход: 04/*.bam
# Выход: results/complexity_curve.txt
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; ROOT="$(cd "$HERE/../.." && pwd)"
source "$ROOT/config.sh"; source "$ROOT/lib/common.sh"
mkdir -p "$RES_COMPLEXITY"
skip_if_exists "$RES_COMPLEXITY/complexity_curve.txt" && exit 0
activate_env "$ENV_MAPPING"; need_tool preseq
log "preseq lc_extrap"
preseq lc_extrap -pe -seg_len 100000 -B "$MARKDUP_BAM" -o "$RES_COMPLEXITY/complexity_curve.txt" \
  || warn "preseq упал (часто на малой/насыщенной библиотеке) — пропускаю"
ok "08_complexity готов -> $RES_COMPLEXITY"
