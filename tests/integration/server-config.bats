load ../helpers/common

setup() {
  setup_project
  mkdir -p src; printf 'x = 1\n' >src/a.py; echo OK >"$FAKE_DIR/gate"; echo '[]' >"$FAKE_DIR/issues.json"
}

check_configured() { # check_configured URL
  record_edit src/a.py
  run_hook sonar-review-stop
  [ "$status" -eq 0 ]
  # only the configured address was ever probed: no candidate list, no localhost
  [ "$(sort -u "$FAKE_DIR/curl.log")" = "$1/api/system/status" ]
  grep -q -- "- Server: $1 (source: config)" docs/.sonar-review/feedback/*.md
}

@test "VO-019: an explicit address is used outside a container with no detection" {
  export SONAR_REVIEW_FORCE_CONTAINER=0 SONAR_REVIEW_HOST_URL=http://sonar.example:9000
  use_fake_curl sonar.example:9000
  check_configured http://sonar.example:9000
}

@test "VO-019: an explicit address is used inside a container with no detection" {
  export SONAR_REVIEW_FORCE_CONTAINER=1 SONAR_REVIEW_HOST_URL=http://host.docker.internal:9000
  use_fake_curl host.docker.internal:9000 172.17.0.1:9000
  check_configured http://host.docker.internal:9000
}

@test "VO-019: the SONAR_HOST_URL alias works too" {
  export SONAR_REVIEW_FORCE_CONTAINER=1 SONAR_HOST_URL=http://alias.example:9000
  use_fake_curl alias.example:9000
  check_configured http://alias.example:9000
}
