#!/usr/bin/env bash
# Install the SonarQube review hooks into a project.
#   usage: ./install.sh [TARGET_PROJECT_DIR]      (default: the current directory)
# Copies bin/ and lib/ to <target>/.claude/hooks/sonar-review/ and merges the three hook registrations
# into <target>/.claude/settings.json without touching other settings. Safe to run again.
set -euo pipefail

here=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
target=$(cd "${1:-.}" && pwd)
dest="$target/.claude/hooks/sonar-review"
settings="$target/.claude/settings.json"

command -v jq >/dev/null || { echo "jq is required" >&2; exit 1; }

mkdir -p "$dest" "$target/.claude"
rm -rf "$dest/bin" "$dest/lib"
cp -r "$here/bin" "$here/lib" "$dest/"
chmod +x "$dest"/bin/*

[[ -f $settings ]] || echo '{}' >"$settings"
tmp=$(mktemp)
jq '
  def add_hook($event; $matcher; $cmd; $timeout):
    .hooks[$event] = ((.hooks[$event] // []) as $groups
      | if any($groups[]?.hooks[]?; .command == $cmd)
        then $groups | map(if $matcher and any(.hooks[]?; .command == $cmd) then .matcher = $matcher else . end)
        else $groups + [ ({hooks: [ {type: "command", command: $cmd} + (if $timeout then {timeout: $timeout} else {} end) ]}
                          + (if $matcher then {matcher: $matcher} else {} end)) ] end);
  .hooks = (.hooks // {})
  | add_hook("PostToolUse"; "Edit|Write|MultiEdit|NotebookEdit|Bash"; "$CLAUDE_PROJECT_DIR/.claude/hooks/sonar-review/bin/sonar-review-record"; null)
  | add_hook("UserPromptSubmit"; null; "$CLAUDE_PROJECT_DIR/.claude/hooks/sonar-review/bin/sonar-review-reset"; null)
  | add_hook("Stop"; null; "$CLAUDE_PROJECT_DIR/.claude/hooks/sonar-review/bin/sonar-review-stop"; 600)
' "$settings" >"$tmp" && mv "$tmp" "$settings"

echo "Installed SonarQube review hooks into $target/.claude"
echo "Set SONAR_TOKEN (or API_TOKEN) in $target/.env, or log in with: sonar auth login"
