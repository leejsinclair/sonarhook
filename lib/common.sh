# Shared start-up for every hook entry point.
# usage in bin/*:  source "$SR_ROOT/lib/common.sh"; sr_run main
# Hooks always exit 0; an unexpected failure prints a systemMessage instead.

SR_ROOT=${SR_ROOT:-$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/.." && pwd)}

for _f in log config; do source "$SR_ROOT/lib/$_f.sh"; done
unset _f

# sr_load_input: read the hook JSON from stdin and resolve the project directory.
sr_load_input() {
  SR_INPUT=$(cat)
  SR_SESSION=$(jq -r '.session_id // "default"' <<<"$SR_INPUT" 2>/dev/null | tr -c 'A-Za-z0-9_.-' '_')
  local cwd; cwd=$(jq -r '.cwd // empty' <<<"$SR_INPUT" 2>/dev/null)
  SR_PROJECT_DIR=${CLAUDE_PROJECT_DIR:-${cwd:-$PWD}}
  sr_config_load
}

# sr_say MESSAGE: print the systemMessage output.
sr_say() { jq -nc --arg m "$(sr_redact "$1")" '{systemMessage:$m}'; }

# sr_run FUNCTION: run FUNCTION guarded; always exit 0.
sr_run() {
  local fn=$1 rc=0
  ( set +e; sr_load_input; sr_review_disabled && exit 0; exec 2>/dev/null; "$fn" ) || rc=$?
  if (( rc != 0 )); then
    sr_log_warn "hook failed with status $rc"
    sr_say "SonarQube review skipped: the review hook hit an unexpected error (see docs/.sonar-review/.state/hook.log)."
  fi
  exit 0
}
