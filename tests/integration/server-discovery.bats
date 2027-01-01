load ../helpers/common

setup() {
  setup_project
  mkdir -p src; printf 'x = 1\n' >src/a.py; echo OK >"$FAKE_DIR/gate"; echo '[]' >"$FAKE_DIR/issues.json"
  export SONAR_REVIEW_FORCE_CONTAINER=1
}

@test "VO-018: in a container with nothing configured the one answering host address is selected and reported" {
  use_fake_curl 172.17.0.1:9000
  record_edit src/a.py
  run_hook sonar-review-stop
  [ "$status" -eq 0 ]
  grep -q -- '-Dsonar.host.url=http://172.17.0.1:9000' "$FAKE_DIR/docker.log"
  grep -q -- '- Server: http://172.17.0.1:9000 (source: discovery:172.17.0.1)' docs/.sonar-review/feedback/*.md
  # the well-known candidates were tried before it, and localhost was never tried
  grep -q 'host.docker.internal:9000' "$FAKE_DIR/curl.log"
  ! grep -q 'localhost:9000' "$FAKE_DIR/curl.log"
}

@test "VO-018: another candidate (the compose service name) can be the one that answers" {
  use_fake_curl sonarqube:9000
  record_edit src/a.py
  run_hook sonar-review-stop
  grep -q -- '(source: discovery:sonarqube)' docs/.sonar-review/feedback/*.md
}
