load ../helpers/common

setup() {
  setup_project; start_server up
  mkdir -p src; printf 'x = 1\n' >src/a.py; echo OK >"$FAKE_DIR/gate"
  echo '[{"key":"C1","project":"project","rule":"python:S1","severity":"BLOCKER","component":"project:src/a.py","line":4,"message":"must fix me","status":"OPEN"}]' >"$FAKE_DIR/issues.json"
}
teardown() { chmod -R u+w "$PROJECT/docs" 2>/dev/null || true; stop_server; }

@test "VO-028: when nothing can be saved the agent still gets the findings, with a note" {
  record_edit src/a.py                              # creates docs/.sonar-review/.state
  mkdir -p docs/.sonar-review/feedback
  chmod -R a-w docs/.sonar-review
  run_hook sonar-review-stop
  [ "$status" -eq 0 ]
  [ "$(jq -r .decision <<<"$output")" = block ]
  reason=$(jq -r .reason <<<"$output")
  [[ $reason == *"must fix me"* ]]
  [[ $reason == *"could not be saved"* ]]
  [ -z "$(ls docs/.sonar-review/feedback)" ]
}
