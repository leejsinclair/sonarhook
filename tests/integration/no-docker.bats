load ../helpers/common

setup() {
  setup_project; start_server up
  mkdir -p src; printf 'x = 1\n' >src/a.py; echo OK >"$FAKE_DIR/gate"; echo '[]' >"$FAKE_DIR/issues.json"
}
teardown() { stop_server; }

@test "VO-031: Docker not installed skips the review with the reason" {
  ORIG_PATH=$PATH path_without_docker
  record_edit src/a.py
  run_hook sonar-review-stop
  [ "$status" -eq 0 ]
  [ "$(jq -r '.decision // "none"' <<<"$output")" = none ]
  msg=$(jq -r .systemMessage <<<"$output")
  [[ $msg == *skipped* ]]
  [[ $msg == *Docker* ]]
  [[ $msg == *"scanner image"* ]]
}

@test "VO-031: a scanner image that cannot be obtained skips the review with the reason" {
  export FAKE_DOCKER_FAIL=1
  record_edit src/a.py
  run_hook sonar-review-stop
  [ "$status" -eq 0 ]
  [ "$(jq -r '.decision // "none"' <<<"$output")" = none ]
  msg=$(jq -r .systemMessage <<<"$output")
  [[ $msg == *skipped* ]]
  [[ $msg == *Docker* ]]
  [[ $msg == *"scanner image"* ]]
}
