load ../helpers/common

setup() {
  setup_project; start_server up
  mkdir -p src; printf 'x = 1\n' >src/a.py; echo OK >"$FAKE_DIR/gate"
  cat >"$FAKE_DIR/issues.json" <<'JSON'
[{"key":"L1","project":"project","rule":"python:S1","severity":"LOW","component":"project:src/a.py","line":2,"message":"style nit","status":"OPEN"},
 {"key":"L2","project":"project","rule":"python:S2","severity":"INFO","component":"project:src/a.py","line":5,"message":"just so you know","status":"OPEN"}]
JSON
}
teardown() { stop_server; }

@test "VO-010: only Low and Info issues let the agent stop and go to the report and register" {
  record_edit src/a.py
  run_hook sonar-review-stop
  [ "$status" -eq 0 ]
  [ "$(jq -r '.decision // "none"' <<<"$output")" = none ]
  [[ $(jq -r .systemMessage <<<"$output") == *"2 low issues recorded"* ]]
  grep -q 'style nit' docs/.sonar-review/feedback/*.md
  grep -q 'just so you know' docs/.sonar-review/feedback/*.md
  grep -q '^| L1 | LOW | src/a.py | 2 |' docs/.sonar-review/tech-debt.md
  grep -q '^| L2 | INFO | src/a.py | 5 |' docs/.sonar-review/tech-debt.md
  grep -q 'Low severity, recorded without action' docs/.sonar-review/tech-debt.md
}
