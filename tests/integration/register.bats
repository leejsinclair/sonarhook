load ../helpers/common

setup() { setup_project; start_server up; mkdir -p src; printf 'x = 1\n' >src/a.py; echo OK >"$FAKE_DIR/gate"; REG=docs/.sonar-review/tech-debt.md; }
teardown() { stop_server; }

review() { record_edit src/a.py; run_hook sonar-review-stop; }

@test "VO-014: an issue reported again is recorded once, with all required columns" {
  cat >"$FAKE_DIR/issues.json" <<'JSON'
[{"key":"K1","project":"project","rule":"python:S1","severity":"MAJOR","component":"project:src/a.py","line":4,"message":"fix | this problem","status":"OPEN"}]
JSON
  review                                  # round 1: reported, not yet debt
  [ ! -f "$REG" ] || ! grep -q K1 "$REG"
  review                                  # round 2: still there -> unfixed
  review                                  # round 3: still there -> no second row
  [ "$(grep -c '^| K1 ' "$REG")" -eq 1 ]
  row=$(grep '^| K1 ' "$REG")
  [[ $row == *MAJOR* ]]
  [[ $row == *"src/a.py"* ]]
  [[ $row == *"| 4 |"* ]]
  [[ $row == *"fix \\| this problem"* ]]
  [[ $row == *"Not fixed after review round"* ]]
  [[ $row == *"$(date -u +%Y-%m-%d)"* ]]
  head -1 "$REG" | grep -q '^# Tech debt register'
  grep -q '^| Issue key | Severity | File | Line | Description | Reason not fixed | First recorded |' "$REG"
}

@test "VO-014: existing rows written by the agent are kept and never duplicated" {
  mkdir -p docs/.sonar-review
  cat >"$REG" <<'MD'
# Tech debt register

Issues found by the SonarQube review that were not fixed. One row per issue key.

| Issue key | Severity | File | Line | Description | Reason not fixed | First recorded |
|-----------|----------|------|------|-------------|------------------|----------------|
| K1 | MAJOR | src/a.py | 4 | fix this | Risky to change | 2026-01-01 |
MD
  cat >"$FAKE_DIR/issues.json" <<'JSON'
[{"key":"K1","project":"project","rule":"python:S1","severity":"MAJOR","component":"project:src/a.py","line":4,"message":"fix this","status":"OPEN"}]
JSON
  review; review
  [ "$(grep -c '^| K1 ' "$REG")" -eq 1 ]
  grep -q 'Risky to change' "$REG"
  grep -q '2026-01-01' "$REG"
}
