load ../helpers/common

setup() { setup_project; start_server up; mkdir -p src; printf 'x = 1\n' >src/a.py; }
teardown() { stop_server; }

@test "VO-004: no issues and a passing gate gives a one-line passed message and no continuation" {
  echo '[]' >"$FAKE_DIR/issues.json"; echo OK >"$FAKE_DIR/gate"
  record_edit src/a.py
  run_hook sonar-review-stop
  [ "$status" -eq 0 ]
  [ "$(jq -r 'keys|join(",")' <<<"$output")" = "systemMessage" ]
  msg=$(jq -r .systemMessage <<<"$output")
  [[ $msg == *"review passed"* ]]
  [ "$(wc -l <<<"$msg")" -eq 1 ]
  grep -q 'quality-gate status -p project' "$FAKE_DIR/sonar.log"
}
