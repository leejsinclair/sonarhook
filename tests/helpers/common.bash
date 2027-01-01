# Shared bats helpers. Load with: load ../helpers/common

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
HELPERS="$REPO_ROOT/tests/helpers"

# Create a throwaway target project and put the fakes first on PATH.
setup_project() {
  PROJECT="$BATS_TEST_TMPDIR/project"
  mkdir -p "$PROJECT" "$BATS_TEST_TMPDIR/bin" "$BATS_TEST_TMPDIR/fake"
  ln -sf "$HELPERS/fake-sonar" "$BATS_TEST_TMPDIR/bin/sonar"
  ln -sf "$HELPERS/fake-docker" "$BATS_TEST_TMPDIR/bin/docker"
  export FAKE_DIR="$BATS_TEST_TMPDIR/fake"
  export PATH="$BATS_TEST_TMPDIR/bin:$PATH"
  export CLAUDE_PROJECT_DIR="$PROJECT"
  export SONAR_REVIEW_PROBE_TIMEOUT=1 SONAR_REVIEW_POLL_INTERVAL=0 SONAR_REVIEW_MAX_WAIT=5
  export SONAR_TOKEN="test-token-$RANDOM-$RANDOM"
  unset SONAR_REVIEW_HOST_URL SONAR_HOST_URL SONAR_REVIEW_DISABLE SONAR_REVIEW_HOST_WORKSPACE
  touch "$FAKE_DIR/sonar.log" "$FAKE_DIR/docker.log"
  cd "$PROJECT" || return 1
}

# Start the fake SonarQube endpoint; sets SONAR_REVIEW_HOST_URL. MODE: up|other|drop
start_server() {
  local mode=${1:-up} pf="$BATS_TEST_TMPDIR/port"; rm -f "$pf"
  python3 -I "$HELPERS/fake-sonarqube.py" "$mode" "$pf" &
  SERVER_PID=$!
  local i; for i in $(seq 1 50); do [[ -s $pf ]] && break; sleep 0.1; done
  export SONAR_REVIEW_HOST_URL="http://127.0.0.1:$(cat "$pf")"
}
stop_server() { [[ -n "${SERVER_PID:-}" ]] && kill "$SERVER_PID" 2>/dev/null || true; }

# A TCP port nothing listens on, for the "connection refused" case.
unused_port() { python3 -I -c 'import socket;s=socket.socket();s.bind(("127.0.0.1",0));print(s.getsockname()[1])'; }

# Build hook input JSON: base fields plus an optional extra JSON object.
# usage: hook_json ['{"tool_name":"Edit"}']
hook_json() {
  jq -n --arg sid "${SESSION_ID:-s1}" --arg cwd "$PROJECT" --argjson extra "${1:-{\}}" \
    '{session_id:$sid,cwd:$cwd} + $extra'
}

# Record an agent edit of FILE (relative to the project) through the record hook.
record_edit() {
  hook_json "$(jq -nc --arg f "$PROJECT/$1" '{tool_name:"Edit",tool_input:{file_path:$f}}')" \
    | "$REPO_ROOT/bin/sonar-review-record"
}

# Run a bin/ entry point with hook JSON on stdin (bats `run`: sets $status and $output).
# usage: run_hook sonar-review-stop ['{"stop_hook_active":false}']
run_hook() { local name=$1; shift; run "$REPO_ROOT/bin/$name" <<<"$(hook_json "$@")"; }

# Replace curl by the fake that answers UP only for the hosts listed in $FAKE_DIR/up_hosts.
# usage: use_fake_curl host:port...
use_fake_curl() {
  ln -sf "$HELPERS/fake-curl" "$BATS_TEST_TMPDIR/bin/curl"
  : >"$FAKE_DIR/up_hosts"; local h; for h in "$@"; do echo "$h" >>"$FAKE_DIR/up_hosts"; done
  : >"$FAKE_DIR/curl.log"
}

# A PATH with the tools the hooks need but no docker, to simulate a missing Docker.
path_without_docker() {
  local d="$BATS_TEST_TMPDIR/nodocker" t p
  mkdir -p "$d"
  for t in bash env jq curl sed tr sort cat date mkdir rm cut head tail grep tar dirname basename readlink git awk sleep seq ls wc comm md5sum python3 mktemp ln hostname uniq tee printf cp mv touch find xargs; do
    p=$(PATH=${ORIG_PATH:-$PATH} command -v "$t") && ln -sf "$p" "$d/$t"
  done
  ln -sf "$BATS_TEST_TMPDIR/bin/sonar" "$d/sonar"
  export PATH="$d"
}
