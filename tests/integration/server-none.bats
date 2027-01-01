load ../helpers/common

setup() {
  setup_project
  mkdir -p src; printf 'x = 1\n' >src/a.py
  export SONAR_REVIEW_FORCE_CONTAINER=1
  use_fake_curl          # nothing answers
}

@test "VO-020: in a container with no configuration and no answering candidate the review is skipped with advice" {
  record_edit src/a.py
  run_hook sonar-review-stop
  [ "$status" -eq 0 ]
  [ "$(jq -r '.decision // "none"' <<<"$output")" = none ]
  msg=$(jq -r .systemMessage <<<"$output")
  [[ $msg == *skipped* ]]
  [[ $msg == *SONAR_REVIEW_HOST_URL* ]]
  [[ $msg == *remoteEnv* ]]
  [ ! -s "$FAKE_DIR/docker.log" ]
}
