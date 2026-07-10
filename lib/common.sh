# =============================================================================
# lib/common.sh — общие функции. Подключается после config.sh.
# =============================================================================
set -euo pipefail

log()  { printf '\033[1;34m[%s]\033[0m %s\n' "$(date +'%H:%M:%S')" "$*" >&2; }
ok()   { printf '\033[1;32m[ OK ]\033[0m %s\n' "$*" >&2; }
warn() { printf '\033[1;33m[WARN]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[FAIL]\033[0m %s\n' "$*" >&2; exit 1; }

# Активация conda-окружения внутри неинтерактивного скрипта.
activate_env() {
  local env_name="$1"
  command -v conda >/dev/null 2>&1 || die "conda не найден в PATH."
  # shellcheck disable=SC1090
  source "$(conda info --base)/etc/profile.d/conda.sh"
  conda activate "$env_name" || die "Не удалось активировать окружение '$env_name'"
  log "Активировано conda-окружение: $env_name"
}

need_tool() { command -v "$1" >/dev/null 2>&1 || die "Нет инструмента: $1"; }

# Возвращает 0 (шаг можно пропустить), если файл есть и непустой.
skip_if_exists() {
  if [[ -s "$1" ]]; then ok "Уже готово, пропускаю: $1"; return 0; fi
  return 1
}

# Скачивание с докачкой и повторами.
fetch() {
  local url="$1" out="$2"
  if skip_if_exists "$out"; then return 0; fi
  log "Скачиваю: $url -> $out"
  mkdir -p "$(dirname "$out")"
  wget --continue --tries=3 --timeout=60 -O "$out" "$url" || die "Не удалось скачать: $url"
  ok "Скачано: $out"
}
