load ../helpers/common

setup() {
  setup_project; start_server up
  mkdir -p src; printf 'x = 1\n' >src/a.py; echo OK >"$FAKE_DIR/gate"
  cat >"$FAKE_DIR/issues.json" <<'JSON'
[{"key":"K1","project":"project","rule":"python:S1","severity":"MAJOR","component":"project:src/a.py","line":4,"message":"fix this","status":"OPEN"}]
JSON
}
teardown() { stop_server; }

review() { record_edit src/a.py; run_hook sonar-review-stop; }

@test "VO-027: feedback and state are ignored, the register is not, and repeats add no duplicates" {
  git init -q .
  review; review; review
  [ -d docs/.sonar-review/feedback ]
  [ -f docs/.sonar-review/tech-debt.md ]
  git check-ignore -q docs/.sonar-review/feedback/anything.md
  git check-ignore -q docs/.sonar-review/.state/s1.round
  ! git check-ignore -q docs/.sonar-review/tech-debt.md
  [ "$(grep -c -x 'docs/.sonar-review/feedback/' .gitignore)" -eq 1 ]
  [ "$(grep -c -x 'docs/.sonar-review/.state/' .gitignore)" -eq 1 ]
}

@test "VO-027: existing ignore rules are preserved" {
  git init -q .; printf 'node_modules/\n' >.gitignore
  review
  grep -q -x 'node_modules/' .gitignore
  grep -q -x 'docs/.sonar-review/feedback/' .gitignore
}

@test "VO-027: outside a git project no ignore file is created" {
  review
  [ ! -e .gitignore ]
  [ -d docs/.sonar-review/feedback ]
}
