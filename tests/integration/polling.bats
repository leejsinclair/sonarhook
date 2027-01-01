load ../helpers/common

setup() { setup_project; start_server up; mkdir -p src; printf 'x = 1\n' >src/a.py; }
teardown() { stop_server; }

@test "VO-005: the hook checks the task repeatedly and reads results only after it completes" {
  printf 'PENDING\nPENDING\nIN_PROGRESS\nSUCCESS\n' >"$FAKE_DIR/ce_sequence"
  echo '[]' >"$FAKE_DIR/issues.json"
  record_edit src/a.py
  run_hook sonar-review-stop
  [ "$status" -eq 0 ]
  [ "$(grep -c 'api get /api/ce/task?id=fake-task-1' "$FAKE_DIR/sonar.log")" -eq 4 ]
  last_check=$(grep -n 'api get /api/ce/task' "$FAKE_DIR/sonar.log" | tail -1 | cut -d: -f1)
  first_read=$(grep -n 'list issues' "$FAKE_DIR/sonar.log" | head -1 | cut -d: -f1)
  [ "$first_read" -gt "$last_check" ]
}
