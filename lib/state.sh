# Per-session state under $SR_OUT_DIR/.state/ (git-ignored).
#   <session>.touched   one absolute path per line, appended by the record hook
#   <session>.round     the consecutive review round counter

sr_state_dir() { printf '%s/.state' "$SR_OUT_DIR"; }

# sr_touched_add PATH: remember an agent-edited file. Appends one line (atomic for short lines).
sr_touched_add() {
  mkdir -p "$(sr_state_dir)" || return 1
  printf '%s\n' "$1" >>"$(sr_state_dir)/$SR_SESSION.touched"
}

# sr_touched_list: absolute paths touched this turn, de-duplicated, one per line.
sr_touched_list() {
  local f; f="$(sr_state_dir)/$SR_SESSION.touched"
  [[ -s $f ]] && sort -u "$f"
  return 0
}

sr_touched_clear() { rm -f "$(sr_state_dir)/$SR_SESSION.touched"; }

sr_round_get() { cat "$(sr_state_dir)/$SR_SESSION.round" 2>/dev/null || echo 0; }
sr_round_set() { mkdir -p "$(sr_state_dir)" && printf '%s\n' "$1" >"$(sr_state_dir)/$SR_SESSION.round"; }

# sr_path_excluded PATH: true for anything under the output folder (never reviewed, DC-01).
sr_path_excluded() { [[ $1 == "$SR_OUT_DIR"/* ]]; }

# Issue keys reported by the previous review of this session (to spot issues that stay unfixed).
sr_reported_get() { cat "$(sr_state_dir)/$SR_SESSION.reported" 2>/dev/null; return 0; }
sr_reported_set() { mkdir -p "$(sr_state_dir)" && printf '%s\n' "$1" >"$(sr_state_dir)/$SR_SESSION.reported"; }

# Per-project lock: $state/locks/<key>.lock/ created with mkdir (atomic); holds pid and start time.
sr_lock_dir() { printf '%s/locks/%s.lock' "$(sr_state_dir)" "$1"; }

# sr_lock_acquire KEY: 0 when acquired. A lock older than twice the maximum wait is stale and replaced.
sr_lock_acquire() {
  local d; d=$(sr_lock_dir "$1")
  # if the state folder cannot be written there is nothing to coordinate with: go ahead without a lock
  mkdir -p "$(dirname "$d")" 2>/dev/null || return 0
  if ! mkdir "$d" 2>/dev/null; then
    [[ -d $d ]] || return 0
    local started; started=$(cat "$d/started" 2>/dev/null || echo 0)
    if (( $(date +%s) - started > 2 * SR_MAX_WAIT )); then
      rm -rf "$d"; mkdir "$d" 2>/dev/null || return 1
    else
      return 1
    fi
  fi
  echo $$ >"$d/pid"; date +%s >"$d/started"
}

sr_lock_release() { rm -rf "$(sr_lock_dir "$1")"; }
