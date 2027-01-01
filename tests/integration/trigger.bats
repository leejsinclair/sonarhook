load ../helpers/common

setup() { setup_project; start_server up; }
teardown() { stop_server; }

scans() { grep -c '^run ' "$FAKE_DIR/docker.log" || true; }

@test "VO-001: a turn with no edits starts no analysis and prints nothing" {
  run_hook sonar-review-stop
  [ "$status" -eq 0 ]
  [ -z "$output" ]
  [ "$(scans)" -eq 0 ]
  [ ! -s "$FAKE_DIR/sonar.log" ]
}

@test "VO-001: three edits across several tool calls give exactly one review at the end of the turn" {
  mkdir -p src && printf 'x = 1\n' >src/a.py && printf 'y = 2\n' >src/b.py && printf 'z = 3\n' >src/c.py
  record_edit src/a.py
  record_edit src/b.py
  record_edit src/c.py
  record_edit src/a.py
  [ "$(scans)" -eq 0 ]            # recording alone never starts a review
  run_hook sonar-review-stop
  [ "$status" -eq 0 ]
  [ "$(scans)" -eq 1 ]            # one project, one scan, started by Stop
  run_hook sonar-review-stop      # touched list was cleared: nothing more to review
  [ "$(scans)" -eq 1 ]
}
