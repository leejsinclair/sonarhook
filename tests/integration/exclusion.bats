load ../helpers/common

setup() { setup_project; start_server up; }
teardown() { stop_server; }

@test "VO-029: editing only the tech debt register starts no review" {
  mkdir -p docs/.sonar-review && printf '# Tech debt register\n' >docs/.sonar-review/tech-debt.md
  record_edit docs/.sonar-review/tech-debt.md
  run_hook sonar-review-stop
  [ "$status" -eq 0 ]
  [ -z "$output" ]
  [ ! -s "$FAKE_DIR/docker.log" ]
  [ ! -s "$FAKE_DIR/sonar.log" ]
}

@test "VO-029: editing only a file in the feedback folder starts no review" {
  mkdir -p docs/.sonar-review/feedback && printf '# r\n' >docs/.sonar-review/feedback/20261016-120000.md
  record_edit docs/.sonar-review/feedback/20261016-120000.md
  run_hook sonar-review-stop
  [ -z "$output" ]
  [ ! -s "$FAKE_DIR/docker.log" ]
}
