load ../helpers/common

setup() {
  setup_project; start_server up
  mkdir -p src; printf 'x = 1\n' >src/a.py; echo OK >"$FAKE_DIR/gate"
  cat >"$FAKE_DIR/issues.json" <<'JSON'
[{"key":"C1","project":"project","rule":"python:S1","severity":"BLOCKER","component":"project:src/a.py","line":4,"message":"never fixed","status":"OPEN"}]
JSON
}
teardown() { stop_server; }

review() { record_edit src/a.py; run_hook sonar-review-stop; }
decision() { jq -r '.decision // "none"' <<<"$output"; }

@test "VO-011: after the last allowed round the agent may stop and the unresolved issue is registered" {
  review; [ "$(decision)" = block ]; [[ $(jq -r .reason <<<"$output") == *"round 1 of 3"* ]]
  review; [ "$(decision)" = block ]; [[ $(jq -r .reason <<<"$output") == *"round 2 of 3"* ]]
  review; [ "$(decision)" = block ]; [[ $(jq -r .reason <<<"$output") == *"round 3 of 3"* ]]
  review
  [ "$(decision)" = none ]
  [[ $(jq -r .systemMessage <<<"$output") == *"round limit"* ]]
  grep -q '^| C1 | BLOCKER ' docs/.sonar-review/tech-debt.md
}

@test "VO-011: the limit is configurable" {
  export SONAR_REVIEW_MAX_ROUNDS=1
  review; [ "$(decision)" = block ]
  review; [ "$(decision)" = none ]
}
