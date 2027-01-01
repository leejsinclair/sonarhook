load ../helpers/common

setup() {
  setup_project; start_server up
  git init -q -b trunk . ; mkdir -p src; printf 'x = 1\n' >src/a.py
  echo ERROR >"$FAKE_DIR/gate"
  cat >"$FAKE_DIR/issues.json" <<'JSON'
[{"key":"K1","project":"project","rule":"python:S1","severity":"BLOCKER","component":"project:src/a.py","line":4,"message":"first problem","status":"OPEN"},
 {"key":"K2","project":"project","rule":"python:S2","severity":"LOW","component":"project:src/a.py","line":9,"message":"second problem","status":"OPEN"}]
JSON
}
teardown() { stop_server; }

@test "VO-007: a completed review saves a dated Markdown file with the required content" {
  record_edit src/a.py
  run_hook sonar-review-stop
  [ "$status" -eq 0 ]
  files=(docs/.sonar-review/feedback/*.md)
  [ "${#files[@]}" -eq 1 ]
  [[ $(basename "${files[0]}") =~ ^[0-9]{8}-[0-9]{6}\.md$ ]]
  f=${files[0]}
  grep -q "^# SonarQube review: $(date -u +%Y-%m-%d)" "$f"
  grep -q -- '- Project(s): project' "$f"
  grep -q -- '- Branch: trunk' "$f"
  grep -q -- '- Quality gate: ERROR' "$f"
  grep -q 'K1' "$f"; grep -q 'first problem' "$f"; grep -q 'K2' "$f"; grep -q 'second problem' "$f"
  grep -q '| critical | BLOCKER | src/a.py | 4 |' "$f"
  # what the agent was told points at that very file
  [[ $(jq -r .reason <<<"$output") == *"$(basename "$f")"* ]]
}

@test "VO-007: outside git the branch is n/a" {
  rm -rf .git
  record_edit src/a.py
  run_hook sonar-review-stop
  grep -q -- '- Branch: n/a' docs/.sonar-review/feedback/*.md
}
