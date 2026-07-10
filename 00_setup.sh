#!/usr/bin/env bash
# 00_setup.sh — создаёт conda-окружения 'mapping' и 'QC_fastq'. Один раз.
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HERE/config.sh"; source "$HERE/lib/common.sh"

CONDA_BIN="conda"; command -v mamba >/dev/null 2>&1 && CONDA_BIN="mamba"
log "Менеджер окружений: $CONDA_BIN"

create_env() {
  local name="$1" yml="$2"
  if conda env list | awk '{print $1}' | grep -qx "$name"; then
    ok "Окружение '$name' уже есть."
  else
    log "Создаю '$name' из $yml"; "$CONDA_BIN" env create -f "$yml" || die "Не создалось '$name'"
    ok "Создано: $name"
  fi
}
create_env "$ENV_MAPPING" "$HERE/envs/mapping.yml"
create_env "$ENV_QC"      "$HERE/envs/qc_fastq.yml"
ok "Установка готова. Дальше: bash 01_download.sh"
