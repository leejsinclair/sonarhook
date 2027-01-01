load ../helpers/common

setup() {
  setup_project; start_server up
  mkdir -p src; printf 'x = 1\n' >src/a.py; echo OK >"$FAKE_DIR/gate"
  echo '[{"key":"C1","project":"project","rule":"python:S1","severity":"BLOCKER","component":"project:src/a.py","line":4,"message":"bad","status":"OPEN"}]' >"$FAKE_DIR/with-issue.json"
  cp "$FAKE_DIR/with-issue.json" "$FAKE_DIR/issues.json"
}
teardown() { stop_server; }

review() { record_edit src/a.py; run_hook sonar-review-stop; }
round_of() { jq -r .reason <<<"$output" | head -1; }

@test "VO-012: a clean review gives the next review the full limit" {
  review; review                                     # rounds 1 and 2 with issues
  echo '[]' >"$FAKE_DIR/issues.json"; review         # clean
  cp "$FAKE_DIR/with-issue.json" "$FAKE_DIR/issues.json"
  review
  [[ $(round_of) == *"round 1 of 3"* ]]
}

@test "VO-012: a new prompt gives the next review the full limit" {
  review; review
  run_hook sonar-review-reset '{"prompt":"now do something else"}'
  [ "$status" -eq 0 ]; [ -z "$output" ]
  review
  [[ $(round_of) == *"round 1 of 3"* ]]
}

@test "VO-012: a new prompt also forgets files touched earlier" {
  record_edit src/a.py
  run_hook sonar-review-reset '{"prompt":"hello"}'
  run_hook sonar-review-stop
  [ -z "$output" ]
  [ ! -s "$FAKE_DIR/docker.log" ]
}
