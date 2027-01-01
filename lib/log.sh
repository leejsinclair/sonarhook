# Plain logger. Writes to $SR_OUT_DIR/.state/hook.log, never to stdout.
# Everything logged passes through sr_redact.

# sr_redact TEXT: TEXT with the access token (if known) replaced.
sr_redact() {
  local t=$1
  [[ -n ${SR_TOKEN:-} ]] && t=${t//"$SR_TOKEN"/[redacted]}
  printf '%s' "$t"
}

sr_log() {
  local level=$1; shift
  [[ -n ${SR_OUT_DIR:-} ]] || return 0
  mkdir -p "$SR_OUT_DIR/.state" 2>/dev/null || return 0
  printf '%s %s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$level" "$(sr_redact "$*")" >>"$SR_OUT_DIR/.state/hook.log" 2>/dev/null || true
}
sr_log_info() { sr_log INFO "$@"; }
sr_log_warn() { sr_log WARN "$@"; }
