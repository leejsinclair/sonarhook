load ../helpers/common

setup() {
  setup_project; start_server up
  echo OK >"$FAKE_DIR/gate"; echo '[]' >"$FAKE_DIR/issues.json"
  MAIN="$BATS_TEST_TMPDIR/main"; mkdir -p "$MAIN/src"; printf 'x = 1\n' >"$MAIN/src/a.py"; echo .env >"$MAIN/.gitignore"
  git -C "$MAIN" init -q; git -C "$MAIN" add -A; git -C "$MAIN" -c user.name=t -c user.email=t@t commit -qm start
  rmdir "$PROJECT"; git -C "$MAIN" worktree add -q --detach "$PROJECT"; cd "$PROJECT"
}
teardown() { stop_server; }

review() { record_edit src/a.py; run_hook sonar-review-stop; [ "$status" -eq 0 ]; run=$(grep '^run ' "$FAKE_DIR/docker.log"); }

@test "VO-033: a worktree is scanned without git data" {
  export SONAR_REVIEW_FORCE_CONTAINER=0
  review
  [[ $run == *"-Dsonar.scm.disabled=true"* ]]
}

@test "VO-033: also in a container with a host workspace" {
  export SONAR_REVIEW_FORCE_CONTAINER=1 SONAR_REVIEW_HOST_WORKSPACE=/home/dev/proj
  review
  [[ $run == *"-Dsonar.scm.disabled=true"* ]]
}

@test "VO-033: files that git ignores are not sent, as the scanner no longer checks" {
  export SONAR_REVIEW_FORCE_CONTAINER=0
  echo SECRET=1 >.env; record_edit .env
  review
  [[ $run == *"-Dsonar.inclusions=src/a.py"* && $run != *.env* ]]
}

@test "VO-033: a normal repository is scanned with git data" {
  cd "$BATS_TEST_TMPDIR"; git -C "$MAIN" worktree remove --force "$PROJECT"
  git clone -q "$MAIN" "$PROJECT"; cd "$PROJECT"
  export SONAR_REVIEW_FORCE_CONTAINER=0
  review
  [[ $run != *scm.disabled* ]]
}
