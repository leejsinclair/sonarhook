# Resolve the SonarQube project of each changed file (FR-020).

# sr_repo_root: the folder holding .git (searching up from the project dir), else the project dir.
sr_repo_root() {
  local d=$SR_PROJECT_DIR
  while [[ $d != / ]]; do [[ -e $d/.git ]] && { printf '%s' "$d"; return; }; d=$(dirname "$d"); done
  printf '%s' "$SR_PROJECT_DIR"
}

# sr_prop_get FILE KEY: value of KEY in a .properties file.
sr_prop_get() {
  local line k v
  while IFS= read -r line || [[ -n $line ]]; do
    [[ $line == \#* || $line != *=* ]] && continue
    k=${line%%=*}; v=${line#*=}
    k=${k//[[:space:]]/}; v=${v%$'\r'}; v=${v#"${v%%[![:space:]]*}"}; v=${v%"${v##*[![:space:]]}"}
    [[ $k == "$1" ]] && { printf '%s' "$v"; return; }
  done <"$2"
}

# sr_project_of ABS_FILE: prints "KEY<TAB>BASEDIR" for the file.
sr_project_of() {
  local root d; root=$(sr_repo_root); d=$(dirname "$1")
  while :; do
    if [[ -f $d/sonar-project.properties ]]; then
      local key; key=$(sr_prop_get sonar.projectKey "$d/sonar-project.properties")
      printf '%s\t%s' "${key:-$(basename "$d")}" "$d"; return
    fi
    [[ $d == "$root" || $d == / ]] && break
    d=$(dirname "$d")
  done
  printf '%s\t%s' "$(basename "$root")" "$root"
}

# sr_group_files: reads absolute paths on stdin, prints "KEY<TAB>BASEDIR<TAB>RELFILE" sorted by key.
sr_group_files() {
  local f kb key base
  while IFS= read -r f; do
    [[ -n $f ]] || continue
    sr_path_excluded "$f" && continue
    # the scanner does not check this itself when it runs without git data
    git -C "$SR_PROJECT_DIR" check-ignore -q -- "$f" 2>/dev/null && continue
    kb=$(sr_project_of "$f"); key=${kb%%$'\t'*}; base=${kb#*$'\t'}
    printf '%s\t%s\t%s\n' "$key" "$base" "${f#"$base"/}"
  done | sort -t$'\t' -k1,1 -k3,3
}
