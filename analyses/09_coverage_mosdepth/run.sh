#!/usr/bin/env bash
# Анализ 09 — mosdepth (покрытие, дубликаты исключены -F 1024).  Вход: 04/*.bam
# Выход: results/ecoli.mosdepth.*.txt
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; ROOT="$(cd "$HERE/../.." && pwd)"
source "$ROOT/config.sh"; source "$ROOT/lib/common.sh"
mkdir -p "$RES_COVERAGE"
skip_if_exists "$RES_COVERAGE/ecoli.mosdepth.summary.txt" && exit 0
activate_env "$ENV_MAPPING"; need_tool mosdepth
log "mosdepth"
( cd "$RES_COVERAGE" && mosdepth -n --fast-mode -F 1024 ecoli "$MARKDUP_BAM" )
ok "09_coverage_mosdepth готов -> $RES_COVERAGE"
