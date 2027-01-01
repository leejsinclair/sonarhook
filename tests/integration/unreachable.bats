load ../helpers/common

setup() { setup_project; mkdir -p src; printf 'x = 1\n' >src/a.py; export SONAR_REVIEW_FORCE_CONTAINER=0; }
teardown() { stop_server; }

check_skipped_quickly() {
  record_edit src/a.py
  local t0=$SECONDS
  run_hook sonar-review-stop
  [ "$status" -eq 0 ]
  [ $(( SECONDS - t0 )) -le 4 ]                    # probe time is 1 s in tests
  [ "$(jq -r '.decision // "none"' <<<"$output")" = none ]
  msg=$(jq -r .systemMessage <<<"$output")
  [[ $msg == *skipped* ]]
  [[ $msg == *"could not be reached"* ]]
  [ ! -s "$FAKE_DIR/docker.log" ]
}

@test "VO-021: server down (connection refused)" {
  export SONAR_REVIEW_HOST_URL="http://127.0.0.1:$(unused_port)"
  check_skipped_quickly
}

@test "VO-021: packets silently dropped" {
  start_server drop
  check_skipped_quickly
}

@test "VO-021: a proxy answers with something that is not SonarQube" {
  start_server other
  check_skipped_quickly
}
