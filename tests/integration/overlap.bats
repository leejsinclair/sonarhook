load ../helpers/common

setup() {
  setup_project; start_server up
  mkdir -p src; printf 'x = 1\n' >src/a.py; echo OK >"$FAKE_DIR/gate"; echo '[]' >"$FAKE_DIR/issues.json"
  LOCK=docs/.sonar-review/.state/locks/project.lock
  sleep 60 & HOLDER=$!
}
teardown() { kill "$HOLDER" 2>/dev/null || true; stop_server; }

hold_lock() { mkdir -p "$LOCK"; echo "$HOLDER" >"$LOCK/pid"; echo "$1" >"$LOCK/started"; }

@test "VO-026: a second review for the same project makes no analysis and says why" {
  hold_lock "$(date +%s)"
  record_edit src/a.py
  run_hook sonar-review-stop
  [ "$status" -eq 0 ]
  [ ! -s "$FAKE_DIR/docker.log" ]
  [[ $(jq -r .systemMessage <<<"$output") == *"already in progress"* ]]
  # the first review's lock is untouched
  [ -d "$LOCK" ]; [ "$(cat "$LOCK/pid")" = "$HOLDER" ]
}

@test "VO-026: the lock is released when a review finishes" {
  record_edit src/a.py
  run_hook sonar-review-stop
  [ ! -e "$LOCK" ]
  [ "$(grep -c '^run ' "$FAKE_DIR/docker.log")" -eq 1 ]
}

@test "VO-026: a stale lock (older than twice the maximum wait) is replaced" {
  kill "$HOLDER"; wait "$HOLDER" 2>/dev/null || true
  hold_lock "$(( $(date +%s) - 100 ))"      # max wait is 5 s in tests, so 100 s is stale
  record_edit src/a.py
  run_hook sonar-review-stop
  [ "$(grep -c '^run ' "$FAKE_DIR/docker.log")" -eq 1 ]
  [ ! -e "$LOCK" ]
}
