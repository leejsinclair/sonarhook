# Configuration: defaults, environment, then .env (parsed, never sourced).
# See specs/001-sonarqube-review-hook/contracts/configuration.md.

# sr_dotenv_get KEY: print the value of KEY from $SR_PROJECT_DIR/.env, if present.
sr_dotenv_get() {
  local key=$1 file="$SR_PROJECT_DIR/.env" line val
  [[ -f $file ]] || return 0
  while IFS= read -r line || [[ -n $line ]]; do
    line=${line#"${line%%[![:space:]]*}"}
    [[ $line == export\ * ]] && line=${line#export }
    [[ $line == "$key="* ]] || continue
    val=${line#*=}
    val=${val%$'\r'}
    if [[ $val == \"*\" || $val == \'*\' ]]; then val=${val:1:${#val}-2}; fi
    printf '%s' "$val"
    return 0
  done <"$file"
}

# sr_setting NAME: environment first, then .env.
sr_setting() {
  local name=$1
  if [[ -n ${!name:-} ]]; then printf '%s' "${!name}"; else sr_dotenv_get "$name"; fi
}

# sr_int NAME DEFAULT: a positive integer setting, else the default (and a note is logged).
sr_int() {
  local name=$1 def=$2 v
  v=$(sr_setting "$name")
  if [[ -z $v ]]; then printf '%s' "$def"; return; fi
  if [[ $v =~ ^[0-9]+$ ]]; then printf '%s' "$v"; else
    sr_log_warn "invalid $name, using default $def"; printf '%s' "$def"
  fi
}

# sr_config_load: sets SR_* variables. SR_PROJECT_DIR must already be set.
sr_config_load() {
  SR_OUT_REL=$(sr_setting SONAR_REVIEW_OUT_DIR); SR_OUT_REL=${SR_OUT_REL:-docs/.sonar-review}
  SR_OUT_DIR="$SR_PROJECT_DIR/$SR_OUT_REL"
  SR_HOST_URL=$(sr_setting SONAR_REVIEW_HOST_URL)
  [[ -n $SR_HOST_URL ]] || SR_HOST_URL=$(sr_setting SONAR_HOST_URL)
  SR_HOST_WORKSPACE=$(sr_setting SONAR_REVIEW_HOST_WORKSPACE)
  SR_SCANNER_IMAGE=$(sr_setting SONAR_REVIEW_SCANNER_IMAGE); SR_SCANNER_IMAGE=${SR_SCANNER_IMAGE:-sonarsource/sonar-scanner-cli:latest}
  SR_MAX_WAIT=$(sr_int SONAR_REVIEW_MAX_WAIT 240)
  SR_POLL_INTERVAL=$(sr_int SONAR_REVIEW_POLL_INTERVAL 3)
  SR_PROBE_TIMEOUT=$(sr_int SONAR_REVIEW_PROBE_TIMEOUT 2)
  SR_MAX_ROUNDS=$(sr_int SONAR_REVIEW_MAX_ROUNDS 3)
  SR_MAX_MESSAGE_CHARS=$(sr_int SONAR_REVIEW_MAX_MESSAGE_CHARS 6000)
  SR_DISABLED=$(sr_setting SONAR_REVIEW_DISABLE)
  # token: SONAR_TOKEN wins over API_TOKEN; each from the environment first, then .env
  SR_TOKEN=$(sr_setting SONAR_TOKEN); [[ -n $SR_TOKEN ]] || SR_TOKEN=$(sr_setting API_TOKEN)
}

# sr_review_disabled: true when SONAR_REVIEW_DISABLE is non-empty.
sr_review_disabled() { [[ -n ${SR_DISABLED:-} ]]; }
