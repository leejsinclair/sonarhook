load ../helpers/common

setup() {
  setup_project
  mkdir -p src; printf 'x = 1\n' >src/a.py; echo OK >"$FAKE_DIR/gate"; echo '[]' >"$FAKE_DIR/issues.json"
  export SONAR_REVIEW_FORCE_CONTAINER=0
}

@test "VO-017: outside a container with nothing configured the local address is used, with no probing of others" {
  use_fake_curl localhost:9000
  record_edit src/a.py
  run_hook sonar-review-stop
  [ "$status" -eq 0 ]
  [ "$(sort -u "$FAKE_DIR/curl.log")" = "http://localhost:9000/api/system/status" ]
  grep -q -- '-Dsonar.host.url=http://localhost:9000' "$FAKE_DIR/docker.log"
  grep -q -- '- Server: http://localhost:9000 (source: default)' docs/.sonar-review/feedback/*.md
}
