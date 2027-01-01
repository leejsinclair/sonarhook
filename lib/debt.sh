# Tech debt register: docs/.sonar-review/tech-debt.md (committed). See contracts/tech-debt-register.md.

sr_debt_file() { printf '%s/tech-debt.md' "$SR_OUT_DIR"; }

sr_debt_init() {
  local f; f=$(sr_debt_file)
  [[ -f $f ]] && return 0
  mkdir -p "$SR_OUT_DIR" || return 1
  cat >"$f" <<'MD'
# Tech debt register

Issues found by the SonarQube review that were not fixed. One row per issue key.

| Issue key | Severity | File | Line | Description | Reason not fixed | First recorded |
|-----------|----------|------|------|-------------|------------------|----------------|
MD
}

# sr_debt_has KEY: true when a row for that issue key already exists.
sr_debt_has() { grep -q -F -- "| $1 |" "$(sr_debt_file)" 2>/dev/null; }

# sr_debt_add ISSUES_JSON REASON: append a row for every issue whose key is not yet present.
sr_debt_add() {
  local issues=$1 reason=$2 key sev file line msg today
  [[ $(jq length <<<"$issues") -gt 0 ]] || return 0
  sr_debt_init || return 1
  today=$(date -u +%Y-%m-%d)
  while IFS=$'\t' read -r key sev file line msg; do
    sr_debt_has "$key" && continue
    msg=$(sr_sanitise "$msg"); msg=${msg//|/\\|}
    printf '| %s | %s | %s | %s | %s | %s | %s |\n' "$key" "$sev" "$file" "$line" "$msg" "$reason" "$today" >>"$(sr_debt_file)"
  done < <(jq -r '.[] | [.key, .severity, .file, (.line|tostring), .message] | @tsv' <<<"$issues")
}
