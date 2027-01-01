load ../helpers/common

setup() {
  setup_project; start_server up
  mkdir -p src; printf 'x = 1\n' >src/a.py; echo OK >"$FAKE_DIR/gate"; echo '[]' >"$FAKE_DIR/issues.json"
  echo PENDING >"$FAKE_DIR/ce_sequence"            # never completes
  export SONAR_REVIEW_MAX_WAIT=2 SONAR_REVIEW_POLL_INTERVAL=1
}
teardown() { stop_server; }

@test "VO-006: an analysis that never completes is abandoned at the maximum wait, and the agent may stop" {
  record_edit src/a.py
  t0=$SECONDS
  run timeout 30 "$REPO_ROOT/bin/sonar-review-stop" <<<"$(hook_json)"     # hard stop so a missing deadline fails instead of hanging
  elapsed=$(( SECONDS - t0 ))
  [ "$status" -eq 0 ]
  [ "$elapsed" -ge 2 ]; [ "$elapsed" -le 6 ]
  [ "$(jq -r '.decision // "none"' <<<"$output")" = none ]
  [[ $(jq -r .systemMessage <<<"$output") == *"timed out"* ]]
  [ ! -e docs/.sonar-review/.state/locks/project.lock ]
  grep -q -- '- Outcome: timed-out' docs/.sonar-review/feedback/*.md
}
