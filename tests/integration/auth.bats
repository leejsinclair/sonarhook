load ../helpers/common

setup() {
  setup_project; start_server up
  mkdir -p src; printf 'x = 1\n' >src/a.py; echo OK >"$FAKE_DIR/gate"; echo '[]' >"$FAKE_DIR/issues.json"
  export SONAR_REVIEW_FORCE_CONTAINER=0
}
teardown() { stop_server; }

md5() { printf %s "$1" | md5sum | cut -c1-32; }

no_leak() { # no_leak SECRET: the value appears nowhere the hook wrote or printed
  [[ $output != *"$1"* ]]
  ! grep -r -F -- "$1" "$PROJECT/docs" 2>/dev/null
  ! grep -F -- "$1" "$FAKE_DIR/docker.log"
}

@test "VO-022: a rejected token skips the review for authentication, with a fix hint, and never appears in output" {
  echo bad >"$FAKE_DIR/auth"
  record_edit src/a.py
  run_hook sonar-review-stop
  [ "$status" -eq 0 ]
  msg=$(jq -r .systemMessage <<<"$output")
  [[ $msg == *skipped* ]]; [[ $msg == *authentication* ]]; [[ $msg == *SONAR_TOKEN* ]]; [[ $msg == *"sonar auth login"* ]]
  [ ! -s "$FAKE_DIR/docker.log" ]
  no_leak "$SONAR_TOKEN"
}

@test "VO-022: no token configured and no usable stored login also skips for authentication" {
  echo bad >"$FAKE_DIR/auth"; unset SONAR_TOKEN
  record_edit src/a.py
  run_hook sonar-review-stop
  msg=$(jq -r .systemMessage <<<"$output")
  [[ $msg == *skipped* ]]; [[ $msg == *authentication* ]]
}

@test "VO-022: the token from API_TOKEN in .env reaches the scanner and the CLI, but is never printed or saved" {
  unset SONAR_TOKEN
  printf 'API_TOKEN="dotenv-secret-value-98765"\n' >.env
  record_edit src/a.py
  run_hook sonar-review-stop
  [ "$status" -eq 0 ]
  h=$(md5 dotenv-secret-value-98765)
  grep -q -x "$h" "$FAKE_DIR/docker.env"
  grep -q "^$h http://127.0.0.1:" "$FAKE_DIR/sonar.env"      # the CLI was pointed at the resolved server
  no_leak dotenv-secret-value-98765
}

@test "VO-022: SONAR_TOKEN wins over API_TOKEN" {
  printf 'API_TOKEN=from-api-token\nSONAR_TOKEN=from-sonar-token\n' >.env; unset SONAR_TOKEN
  record_edit src/a.py
  run_hook sonar-review-stop
  grep -q -x "$(md5 from-sonar-token)" "$FAKE_DIR/docker.env"
}
