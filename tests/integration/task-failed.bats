load ../helpers/common

setup() {
  setup_project; start_server up
  mkdir -p src; printf 'x = 1\n' >src/a.py; echo OK >"$FAKE_DIR/gate"; echo '[]' >"$FAKE_DIR/issues.json"
}
teardown() { stop_server; }

@test "VO-023: a failed analysis task is reported with the server's reason and the agent may stop" {
  printf 'PENDING\nFAILED\n' >"$FAKE_DIR/ce_sequence"; echo "Report processing failed: out of memory" >"$FAKE_DIR/ce_error"
  record_edit src/a.py
  run_hook sonar-review-stop
  [ "$status" -eq 0 ]
  [ "$(jq -r '.decision // "none"' <<<"$output")" = none ]
  msg=$(jq -r .systemMessage <<<"$output")
  [[ $msg == *"review failed"* ]]
  [[ $msg == *"out of memory"* ]]
  grep -q -- '- Outcome: failed' docs/.sonar-review/feedback/*.md
  [ ! -e docs/.sonar-review/.state/locks/project.lock ]
}

@test "VO-023: a cancelled task is also a failure" {
  echo CANCELED >"$FAKE_DIR/ce_sequence"
  record_edit src/a.py
  run_hook sonar-review-stop
  [[ $(jq -r .systemMessage <<<"$output") == *"review failed"* ]]
}
