load ../helpers/common

setup() {
  setup_project; start_server up
  mkdir -p src; printf 'password = "hunter2hunter2"\n' >src/a.py; printf 'x = 1\n' >src/other.py
  cat >"$FAKE_DIR/issues.json" <<'JSON'
[{"key":"K1","project":"project","rule":"python:S2068","severity":"MAJOR","component":"project:src/a.py","line":3,"message":"hard-coded password found","status":"OPEN"},
 {"key":"K2","project":"project","rule":"python:S1481","severity":"MINOR","component":"project:src/other.py","line":9,"message":"unused variable elsewhere","status":"OPEN"}]
JSON
}
teardown() { stop_server; }

@test "VO-002: a changed file with a known issue is analysed alone and the agent is told the issue" {
  record_edit src/a.py
  run_hook sonar-review-stop
  [ "$status" -eq 0 ]
  grep -q -- '-Dsonar.inclusions=src/a.py$' "$FAKE_DIR/docker.log"
  [ "$(grep -c '^run ' "$FAKE_DIR/docker.log")" -eq 1 ]
  [[ $output == *MAJOR* ]]
  [[ $output == *src/a.py* ]]
  [[ $output == *3* ]]
  [[ $output == *"hard-coded password found"* ]]
}

@test "VO-003: issues in files the agent did not change are not reported" {
  record_edit src/a.py
  run_hook sonar-review-stop
  [[ $output == *"hard-coded password found"* ]]
  [[ $output != *"unused variable elsewhere"* ]]
  [[ $output != *src/other.py* ]]
}
