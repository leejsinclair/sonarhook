load ../helpers/common

setup() {
  setup_project; start_server up
  echo OK >"$FAKE_DIR/gate"; echo '[]' >"$FAKE_DIR/issues.json"
  mkdir -p src; printf 'x = 1\n' >src/a.py; printf 'y = 2\n' >src/b.py; printf 'build/\n' >.gitignore
  git init -q; git add -A; git -c user.name=t -c user.email=t@t commit -qm start
}
teardown() { stop_server; }

after_shell() { hook_json '{"tool_name":"Bash","tool_input":{"command":"x"}}' | "$REPO_ROOT/bin/sonar-review-record"; }
new_prompt() { run_hook sonar-review-reset '{"prompt":"go"}'; [ "$status" -eq 0 ]; [ -z "$output" ]; }
scans() { grep -c '^run ' "$FAKE_DIR/docker.log" || true; }
included() { grep '^run ' "$FAKE_DIR/docker.log" | tail -1 | grep -o 'sonar.inclusions=.*'; }

@test "VO-032: files changed by a shell command are reviewed" {
  new_prompt
  printf 'x = 10\n' >src/a.py; printf 'n = 1\n' >"src/new file.py"
  run after_shell
  [ "$status" -eq 0 ]; [ -z "$output" ]
  run_hook sonar-review-stop
  [ "$(included)" = "sonar.inclusions=src/a.py,src/new file.py" ]
}

@test "VO-032: a shell command that changes nothing starts no review" {
  new_prompt; after_shell
  run_hook sonar-review-stop
  [ -z "$output" ]; [ "$(scans)" -eq 0 ]
}

@test "VO-032: changes made before the prompt, ignored files and deleted files are left out" {
  printf 'mine = 1\n' >src/b.py
  new_prompt
  mkdir build; printf 'z\n' >build/out.py; rm src/a.py
  after_shell
  run_hook sonar-review-stop
  [ "$(scans)" -eq 0 ]
}

@test "VO-032: an already changed file is reviewed when a command changes it again" {
  printf 'mine = 1\n' >src/b.py
  new_prompt
  printf 'mine = 1234\n' >src/b.py
  after_shell
  run_hook sonar-review-stop
  [ "$(included)" = "sonar.inclusions=src/b.py" ]
}

@test "VO-032: the hook's own .gitignore change is not taken for a shell edit" {
  new_prompt
  printf 'x = 10\n' >src/a.py; after_shell
  run_hook sonar-review-stop
  grep -q sonar-review .gitignore
  after_shell
  run_hook sonar-review-stop
  [ "$(scans)" -eq 1 ]
}

@test "VO-032: outside a git repository shell commands are ignored quietly" {
  rm -rf .git
  new_prompt; printf 'x = 10\n' >src/a.py
  run after_shell
  [ "$status" -eq 0 ]; [ -z "$output" ]
  run_hook sonar-review-stop
  [ "$(scans)" -eq 0 ]
}

@test "VO-032: both installation routes register the record hook for Bash" {
  jq -e '.hooks.PostToolUse[0].matcher | split("|") | index("Bash")' "$REPO_ROOT/hooks/hooks.json"
  mkdir -p "$BATS_TEST_TMPDIR/t/.claude"
  # an installation from before this change gets its matcher updated, not a second hook
  echo '{"hooks":{"PostToolUse":[{"matcher":"Edit|Write|MultiEdit|NotebookEdit","hooks":[{"type":"command","command":"$CLAUDE_PROJECT_DIR/.claude/hooks/sonar-review/bin/sonar-review-record"}]}]}}' >"$BATS_TEST_TMPDIR/t/.claude/settings.json"
  "$REPO_ROOT/install.sh" "$BATS_TEST_TMPDIR/t"
  run jq -r '.hooks.PostToolUse | length, .[0].matcher' "$BATS_TEST_TMPDIR/t/.claude/settings.json"
  [ "$output" = "$(printf '1\nEdit|Write|MultiEdit|NotebookEdit|Bash')" ]
}
