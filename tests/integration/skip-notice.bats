load ../helpers/common

setup() {
  setup_project; mkdir -p src; printf 'x = 1\n' >src/a.py; export SONAR_REVIEW_FORCE_CONTAINER=0
  export SONAR_REVIEW_HOST_URL="http://127.0.0.1:$(unused_port)"
}
teardown() { stop_server; }

turn() { record_edit src/a.py; run_hook sonar-review-stop; [ "$status" -eq 0 ]; }

@test "an unreachable server is reported once per session" {
  turn
  [[ $(jq -r .systemMessage <<<"$output") == *"could not be reached"* ]]
  turn
  [ -z "$output" ]
}

@test "a missing sonar CLI is named, not reported as a failed login" {
  start_server up
  mkdir -p "$BATS_TEST_TMPDIR/nosonar"
  local c p
  for c in bash env sh jq git curl cat date basename dirname readlink mkdir rm tr sed awk grep sort head tail mktemp mv cp flock timeout; do
    p=$(command -v "$c") && ln -sf "$p" "$BATS_TEST_TMPDIR/nosonar/$c"
  done
  PATH="$BATS_TEST_TMPDIR/nosonar" turn
  [[ $(jq -r .systemMessage <<<"$output") == *"is not installed"* ]]
}
