load ../helpers/common

setup() {
  setup_project
  mkdir -p src; printf 'x = 1\n' >src/a.py; printf 'y = 2\n' >src/b.py; printf 'z = 3\n' >src/untouched.py
  echo OK >"$FAKE_DIR/gate"; echo '[]' >"$FAKE_DIR/issues.json"
}

review() { record_edit src/a.py; record_edit src/b.py; run_hook sonar-review-stop; [ "$status" -eq 0 ]; }
no_token_on_command_line() { ! grep -q -- "$SONAR_TOKEN" "$FAKE_DIR/docker.log"; grep -q -- '-e SONAR_TOKEN ' "$FAKE_DIR/docker.log"; }

@test "VO-030: outside a container the project root is mounted and only changed files are included" {
  export SONAR_REVIEW_FORCE_CONTAINER=0; use_fake_curl localhost:9000
  review
  run=$(grep '^run ' "$FAKE_DIR/docker.log")
  [[ $run == *"-v $PROJECT:/usr/src"* ]]
  [[ $run == *"--network host"* ]]
  [[ $run == *"-Dsonar.inclusions=src/a.py,src/b.py"* ]]
  [[ $run != *untouched* ]]
  no_token_on_command_line
}

@test "VO-030: in a container with the host workspace configured that host path is mounted" {
  export SONAR_REVIEW_FORCE_CONTAINER=1 SONAR_REVIEW_HOST_URL=http://host.docker.internal:9000 SONAR_REVIEW_HOST_WORKSPACE=/home/dev/proj
  use_fake_curl host.docker.internal:9000
  review
  run=$(grep '^run ' "$FAKE_DIR/docker.log")
  [[ $run == *"-v /home/dev/proj:/usr/src"* ]]
  [[ $run == *"--network container:$(hostname)"* ]]
  [[ $run == *"-Dsonar.host.url=http://host.docker.internal:9000"* ]]
  no_token_on_command_line
}

@test "VO-030: in a container without the host workspace only the changed files are copied in" {
  export SONAR_REVIEW_FORCE_CONTAINER=1 SONAR_REVIEW_HOST_URL=http://host.docker.internal:9000
  use_fake_curl host.docker.internal:9000
  review
  ! grep -q '^run ' "$FAKE_DIR/docker.log"
  grep -q '^create ' "$FAKE_DIR/docker.log"
  grep -q '^cp - fakecontainer123:/usr/src' "$FAKE_DIR/docker.log"
  grep -q '^start -a fakecontainer123' "$FAKE_DIR/docker.log"
  [ "$(sort "$FAKE_DIR/cp-files.log")" = "$(printf 'src/a.py\nsrc/b.py')" ]
  grep '^create ' "$FAKE_DIR/docker.log" | grep -q -- "--network container:$(hostname)"
  grep -q '^rm ' "$FAKE_DIR/docker.log"          # the scanner container is removed afterwards
  no_token_on_command_line
}
