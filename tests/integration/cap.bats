load ../helpers/common

setup() {
  setup_project; start_server up
  mkdir -p src; printf 'x = 1\n' >src/a.py; echo ERROR >"$FAKE_DIR/gate"
  # 200 issues: 185 LOW first in the server's order, then 10 MAJOR and 5 BLOCKER
  jq -nc '[ (range(0;185)|{key:"L\(.)",severity:"LOW"}), (range(0;10)|{key:"H\(.)",severity:"MAJOR"}), (range(0;5)|{key:"C\(.)",severity:"BLOCKER"}) ]
    | map(. + {project:"project",rule:"python:S1",component:"project:src/a.py",line:3,message:"a fairly long description of the problem that takes space",status:"OPEN"})' >"$FAKE_DIR/issues.json"
}
teardown() { stop_server; }

@test "VO-015: the message is capped, most severe first, names the file; the report keeps all 200" {
  record_edit src/a.py
  run_hook sonar-review-stop
  [ "$status" -eq 0 ]
  reason=$(jq -r .reason <<<"$output")
  [ "${#reason}" -le 6000 ]
  first=$(grep -m1 '^\[' <<<"$reason")
  [[ $first == "[critical BLOCKER]"* ]]
  [[ $reason == *"more issue"* ]]
  report=$(ls docs/.sonar-review/feedback/*.md)
  [[ $reason == *"$(basename "$report")"* ]]
  [ "$(grep -c '^| \(critical\|high\|low\) |' "$report")" -eq 200 ]
}

@test "VO-015: the cap is configurable" {
  export SONAR_REVIEW_MAX_MESSAGE_CHARS=1500
  record_edit src/a.py
  run_hook sonar-review-stop
  [ "$(jq -r '.reason|length' <<<"$output")" -le 1500 ]
}
