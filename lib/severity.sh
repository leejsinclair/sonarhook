# Map SonarQube severities to the three tiers of FR-018.
# Both vocabularies are accepted: MQR (BLOCKER HIGH MEDIUM LOW INFO) and standard (BLOCKER CRITICAL MAJOR MINOR INFO).

# sr_tier SEVERITY: prints critical, high or low. Unknown values count as high (safer to look at).
sr_tier() {
  case "${1^^}" in
    BLOCKER) echo critical ;;
    HIGH|MEDIUM|CRITICAL|MAJOR) echo high ;;
    LOW|INFO|MINOR) echo low ;;
    *) echo high ;;
  esac
}

# sr_tier_wording TIER: what the agent is asked to do with issues of that tier.
sr_tier_wording() {
  case $1 in
    critical) echo "Must fix (critical)" ;;
    high) echo "Should fix (high, unless fixing risks existing functionality)" ;;
    *) echo "May fix (low)" ;;
  esac
}

# sr_tier_issues ISSUES_JSON: adds a "tier" field to every issue.
sr_tier_issues() {
  local map='{}' s
  while IFS= read -r s; do
    [[ -n $s ]] && map=$(jq -c --arg s "$s" --arg t "$(sr_tier "$s")" '. + {($s): $t}' <<<"$map")
  done < <(jq -r '.[].severity' <<<"$1" | sort -u)
  jq -c --argjson m "$map" 'map(. + {tier: $m[.severity]})' <<<"$1"
}
