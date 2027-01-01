load ../helpers/common

setup() { setup_project; start_server up; mkdir -p src; printf 'x = 1\n' >src/a.py; echo OK >"$FAKE_DIR/gate"; }
teardown() { stop_server; }

issue() { # issue KEY SEVERITY
  jq -nc --arg k "$1" --arg s "$2" '[{key:$k,project:"project",rule:"python:S1",severity:$s,component:"project:src/a.py",line:4,message:"fix this problem",status:"OPEN"}]'
}

@test "VO-009: a critical issue makes the agent continue and the continuation carries the findings" {
  issue K1 BLOCKER >"$FAKE_DIR/issues.json"
  record_edit src/a.py
  run_hook sonar-review-stop
  [ "$status" -eq 0 ]
  [ "$(jq -r .decision <<<"$output")" = block ]
  reason=$(jq -r .reason <<<"$output")
  [[ $reason == *"SonarQube review round 1 of 3"* ]]
  [[ $reason == *"src/a.py:4"* ]]
  [[ $reason == *"fix this problem"* ]]
  [[ $reason == *BLOCKER* ]]
}

@test "VO-009: a high issue also makes the agent continue" {
  issue K2 MAJOR >"$FAKE_DIR/issues.json"
  record_edit src/a.py
  run_hook sonar-review-stop
  [ "$(jq -r .decision <<<"$output")" = block ]
}
