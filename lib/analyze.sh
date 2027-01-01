# Scan the changed files of one project with the Sonar scanner image and read the results.

# analyze_project KEY BASEDIR FILE...  (FILE paths are relative to BASEDIR)
# Prints a JSON array on stdout with one normalised object per issue found in the given files:
#   {key, severity, file (relative to the project dir), line, rule, message, project}
analyze_project() {
  local key=$1 base=$2; shift 2
  local incl; incl=$(IFS=,; printf '%s' "$*")
  local out task rc
  if ! command -v docker >/dev/null 2>&1; then
    echo "Docker is needed to run the scanner image ($SR_SCANNER_IMAGE) but is not installed or not on PATH"; return 3
  fi
  out=$(analyze_scan "$key" "$base" "$incl" "$@"); rc=$?
  task=$(sed -n 's|.*/api/ce/task?id=\([A-Za-z0-9_-]*\).*|\1|p' <<<"$out" | tail -1)
  if [[ -z $task ]]; then
    echo "Docker or the scanner image ($SR_SCANNER_IMAGE) could not be used: $(sr_sanitise "$(head -c 300 <<<"$out")")"; return 3
  fi
  local why
  why=$(analyze_wait "$task"); rc=$?
  case $rc in
    1) echo "timed out after ${SR_MAX_WAIT}s waiting for the analysis to complete"; return 4 ;;
    2) echo "analysis failed on the server ($why)"; return 5 ;;
  esac

  local prefix=""
  [[ $base == "$SR_PROJECT_DIR"/* ]] && prefix="${base#"$SR_PROJECT_DIR"/}/"
  local files; files=$(printf '%s\n' "$@" | jq -R . | jq -sc .)
  # `sonar list issues` prints a "Using project key" line before the JSON.
  sonar list issues -p "$key" --format json | sed -n '/^{/,$p' | jq -c \
    --arg key "$key" --arg prefix "$prefix" --argjson files "$files" '
      [ .issues[]
        | (.component | sub("^" + $key + ":"; "")) as $path
        | select($files | index($path))
        | { key, severity, file: ($prefix + $path), line, rule, message, project: $key } ]'
}

# analyze_wait TASKID: poll the compute-engine task until it reaches a final status.
# Returns 0 on SUCCESS; 1 when SONAR_REVIEW_MAX_WAIT seconds pass first; 2 when the task FAILED or was
# CANCELED (the server's reason is printed).
analyze_wait() {
  local json st start=$SECONDS
  while :; do
    (( SECONDS - start >= SR_MAX_WAIT )) && return 1
    json=$(sonar api get "/api/ce/task?id=$1" | sed -n '/^{/,$p')
    st=$(jq -r '.task.status' <<<"$json")
    case $st in
      SUCCESS) return 0 ;;
      FAILED|CANCELED) printf '%s' "$(sr_sanitise "$(jq -r '"\(.task.status)" + (if .task.errorMessage then ": " + .task.errorMessage else "" end)' <<<"$json")")"; return 2 ;;
    esac
    sleep "$SR_POLL_INTERVAL"
  done
}

# analyze_gate KEY: prints the quality gate status (OK, ERROR, ...) or "unknown".
analyze_gate() {
  sonar quality-gate status -p "$1" --format json 2>/dev/null | sed -n '/^{/,$p' | jq -r '.qualityGate.status // "unknown"'
}

# analyze_ensure_project KEY: make sure the project exists, creating it if the credentials allow.
# Returns 1 and prints the reason when it cannot be used.
analyze_ensure_project() {
  local key=$1 total
  total=$(sonar api get "/api/projects/search?projects=$key" 2>/dev/null | sed -n '/^{/,$p' | jq -r '.paging.total // 0')
  [[ $total -gt 0 ]] && return 0
  if sonar api post /api/projects/create -d "$(jq -nc --arg k "$key" '{project:$k,name:$k}')" >/dev/null 2>&1; then
    sr_log_info "created project $key"
    return 0
  fi
  echo "project does not exist and the credentials have no permission to create it"
  return 1
}

# analyze_scan KEY BASEDIR INCLUSIONS FILE...: run the scanner image over the changed files; prints its output.
# Outside a container (or with SONAR_REVIEW_HOST_WORKSPACE set) the project folder is bind-mounted;
# otherwise only the changed files are copied into the scanner container (docker-outside-of-docker
# cannot mount a path that exists only inside the dev container).
analyze_scan() {
  local key=$1 base=$2 incl=$3; shift 3
  local scan=("-Dsonar.host.url=$SR_SERVER_URL" "-Dsonar.projectKey=$key" "-Dsonar.inclusions=$incl")
  local net=()
  if sr_in_container; then net=(--network "container:$(hostname)")
  elif [[ $SR_SERVER_URL == http://localhost:* || $SR_SERVER_URL == http://127.0.0.1:* ]]; then net=(--network host); fi

  if sr_in_container && [[ -z $SR_HOST_WORKSPACE ]]; then
    local cid rc
    cid=$(docker create -e SONAR_TOKEN "${net[@]}" "$SR_SCANNER_IMAGE" "${scan[@]}" 2>&1) || { echo "$cid"; return 1; }
    tar -C "$base" -cf - -- "$@" | docker cp - "$cid:/usr/src" >/dev/null 2>&1
    docker start -a "$cid" 2>&1; rc=$?
    docker rm -f "$cid" >/dev/null 2>&1
    return $rc
  fi
  # In a worktree .git is a file that names a folder elsewhere. Without that folder the scanner stops, and with
  # it mounted its git library sees an empty repository, ignores every file and reports a clean result.
  [[ -f $base/.git ]] && scan+=("-Dsonar.scm.disabled=true")
  local mount=$base
  if sr_in_container; then mount="$SR_HOST_WORKSPACE${base#"$SR_PROJECT_DIR"}"; fi
  docker run --rm -e SONAR_TOKEN "${net[@]}" -v "$mount:/usr/src" "$SR_SCANNER_IMAGE" "${scan[@]}" 2>&1
}
