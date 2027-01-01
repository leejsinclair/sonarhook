# Server address resolution (FR-009..FR-011): configuration, then container discovery, then local.

SR_DEFAULT_URL="http://localhost:9000"

# sr_in_container: true inside a container. SONAR_REVIEW_FORCE_CONTAINER=1|0 overrides (used by tests).
sr_in_container() {
  case ${SONAR_REVIEW_FORCE_CONTAINER:-} in 1) return 0 ;; 0) return 1 ;; esac
  [[ -e /.dockerenv || -n ${REMOTE_CONTAINERS:-} || -n ${CODESPACES:-} ]] && return 0
  grep -q -E 'docker|containerd|kubepods' /proc/1/cgroup 2>/dev/null
}

# sr_probe URL: true when URL answers the SonarQube status check with "status":"UP" within the probe time.
sr_probe() {
  local body
  body=$(curl -s --connect-timeout "$SR_PROBE_TIMEOUT" --max-time "$SR_PROBE_TIMEOUT" "${1%/}/api/system/status" 2>/dev/null) || return 1
  [[ $body == *'"status":"UP"'* ]]
}

# sr_gateway_ip: the default gateway from /proc/net/route (the host, on Linux bridge networks).
sr_gateway_ip() {
  local iface dest gw
  while read -r iface dest gw _; do
    [[ $dest == 00000000 ]] || continue
    printf '%d.%d.%d.%d' "0x${gw:6:2}" "0x${gw:4:2}" "0x${gw:2:2}" "0x${gw:0:2}"; return
  done < <(tail -n +2 /proc/net/route 2>/dev/null)
}

# sr_candidates: host addresses to try from inside a container, in order.
sr_candidates() {
  local gw; gw=$(sr_gateway_ip)
  printf '%s\n' host.docker.internal ${gw:+"$gw"} 172.17.0.1 sonarqube
}

# sr_resolve_server: sets SR_SERVER_URL and SR_SERVER_SOURCE; returns 1 (with SR_SERVER_ERROR) when
# no reachable server is found.
sr_resolve_server() {
  SR_SERVER_URL=""; SR_SERVER_SOURCE=""; SR_SERVER_ERROR=""
  if [[ -n $SR_HOST_URL ]]; then
    SR_SERVER_URL=${SR_HOST_URL%/}; SR_SERVER_SOURCE=config
  elif sr_in_container; then
    local c
    while IFS= read -r c; do
      if sr_probe "http://$c:9000"; then SR_SERVER_URL="http://$c:9000"; SR_SERVER_SOURCE="discovery:$c"; return 0; fi
    done < <(sr_candidates | awk '!seen[$0]++')
    SR_SERVER_ERROR="none-found"
    return 1
  else
    SR_SERVER_URL=$SR_DEFAULT_URL; SR_SERVER_SOURCE=default
  fi
  sr_probe "$SR_SERVER_URL" && return 0
  SR_SERVER_ERROR="unreachable"
  return 1
}

# sr_export_credentials: hand the token and resolved server to child processes through the environment
# only (never a command line). The CLI needs SONARQUBE_CLI_SERVER and SONARQUBE_CLI_TOKEN together; without
# a token it keeps using its stored login.
sr_export_credentials() {
  if [[ -n $SR_TOKEN ]]; then
    export SONAR_TOKEN=$SR_TOKEN SONARQUBE_CLI_SERVER=$SR_SERVER_URL SONARQUBE_CLI_TOKEN=$SR_TOKEN
  else
    unset SONAR_TOKEN SONARQUBE_CLI_TOKEN SONARQUBE_CLI_SERVER
  fi
}

# sr_check_auth: true when the credentials are accepted by the server.
sr_check_auth() {
  local out
  if ! out=$(sonar api get /api/authentication/validate 2>&1); then
    sr_log_warn "authentication check failed: $out"; return 1
  fi
  [[ $(sed -n '/^{/,$p' <<<"$out" | jq -r '.valid // false' 2>/dev/null) == true ]]
}
