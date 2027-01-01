load ../helpers/common

setup() {
  setup_project; start_server up
  mkdir -p pa pb; printf 'sonar.projectKey=exists-a\n' >pa/sonar-project.properties
  printf 'sonar.projectKey=new-b\n' >pb/sonar-project.properties
  printf 'a = 1\n' >pa/a.py; printf 'b = 2\n' >pb/b.py
  echo OK >"$FAKE_DIR/gate"; echo '[]' >"$FAKE_DIR/issues.json"
  echo exists-a >"$FAKE_DIR/projects"
}
teardown() { stop_server; }

@test "VO-025: a missing project is created when the credentials allow it, then analysed" {
  record_edit pb/b.py
  run_hook sonar-review-stop
  [ "$status" -eq 0 ]
  grep -q 'api post /api/projects/create' "$FAKE_DIR/sonar.log"
  grep -q -x 'new-b' "$FAKE_DIR/projects"
  grep -q -- '-Dsonar.projectKey=new-b' "$FAKE_DIR/docker.log"
}

@test "VO-025: without permission that project is skipped with the reason while others complete" {
  echo 403 >"$FAKE_DIR/project_create"
  record_edit pa/a.py; record_edit pb/b.py
  run_hook sonar-review-stop
  [ "$status" -eq 0 ]
  grep -q -- '-Dsonar.projectKey=exists-a' "$FAKE_DIR/docker.log"
  ! grep -q -- '-Dsonar.projectKey=new-b' "$FAKE_DIR/docker.log"
  report=$(ls docs/.sonar-review/feedback/*.md)
  grep -q '^## Skipped or failed projects' "$report"
  grep -q -- '- new-b: .*permission' "$report"
  [[ $(jq -r '.systemMessage // .reason' <<<"$output") == *new-b* ]]
}

@test "VO-025: an existing project is not created again" {
  record_edit pa/a.py
  run_hook sonar-review-stop
  ! grep -q 'projects/create' "$FAKE_DIR/sonar.log"
}
