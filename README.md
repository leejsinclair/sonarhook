# SonarQube review hook for Claude Code

When Claude Code finishes a turn in which it changed files, these hooks scan **only those files** with your
SonarQube server, wait for the analysis, save a dated Markdown report, and hand the findings to the agent so it
can fix them in the same session.

| Severity (SonarQube) | Tier | What the agent is asked to do |
|---|---|---|
| Blocker | critical | must fix |
| High, Medium | high | should fix, unless that risks existing functionality |
| Low, Info | low | may fix; recorded in the tech debt register, never forces another turn |

Anything not fixed goes into `docs/.sonar-review/tech-debt.md` (commit it). Reports go to
`docs/.sonar-review/feedback/<date-time>.md` (git-ignored). Failures never block the session: the agent is told
the review was skipped, timed out or failed, and why. A missing server, CLI or login is reported
once per session, not after every turn.

## Requirements

`bash` 5, `jq`, `curl`, the [SonarQube CLI](https://www.sonarsource.com/sonarqube/cli) (`sonar`), and Docker.
No Java is needed: the scanner runs as the `sonarsource/sonar-scanner-cli` image. (`sonar analyze` itself is
SonarQube Cloud only, so it is used for reading results, not for scanning.)
Note: the Community server has no shell analyzer; shell scripts are not reviewed there.

No server yet? [Run one with Docker Compose](examples/server/README.md).

## Install

As a Claude Code plugin (recommended). The repository is its own marketplace:

```text
/plugin marketplace add leejsinclair/sonarhook
/plugin install sonar-review@sonarhook
```

To try it from a local checkout, use `/plugin marketplace add /path/to/sonarhook`, or start Claude Code with
`claude --plugin-dir /path/to/sonarhook`. The plugin registers the three hooks from `hooks/hooks.json`; nothing is
copied into your project and `.claude/settings.json` is left alone. In a devcontainer, install the plugin inside the
container so the hooks run where the agent runs.

Without the plugin system, copy the hooks into a single project instead:

```bash
./install.sh /path/to/your/project      # copies the hooks and merges .claude/settings.json
```

Credentials: put `SONAR_TOKEN` (or `API_TOKEN`) in the project's `.env`, or log in with `sonar auth login`.
The token is passed to children through the environment only and is redacted from everything the hook prints or saves.

## Configuration

Environment variables (or `.env`):

| Variable | Default | Meaning |
|---|---|---|
| `SONAR_REVIEW_HOST_URL` (alias `SONAR_HOST_URL`) | unset | Server address; skips all detection |
| `SONAR_REVIEW_HOST_WORKSPACE` | unset | Host path of the workspace (devcontainer only), for mounting into the scanner |
| `SONAR_REVIEW_SCANNER_IMAGE` | `sonarsource/sonar-scanner-cli:latest` | Scanner image |
| `SONAR_REVIEW_MAX_WAIT` | `240` | Seconds to wait for an analysis |
| `SONAR_REVIEW_POLL_INTERVAL` | `3` | Seconds between status checks |
| `SONAR_REVIEW_PROBE_TIMEOUT` | `2` | Seconds allowed for each reachability check |
| `SONAR_REVIEW_MAX_ROUNDS` | `3` | Review rounds before the agent is allowed to stop |
| `SONAR_REVIEW_MAX_MESSAGE_CHARS` | `6000` | Cap on the text given to the agent |
| `SONAR_REVIEW_OUT_DIR` | `docs/.sonar-review` | Output folder |
| `SONAR_REVIEW_DISABLE` | unset | Any value turns the hooks off |

Project key: the `sonar.projectKey` of the closest `sonar-project.properties` above each changed file, else the
folder name of that file's directory, else the repository folder name. Missing projects are created if the token
may create them.

## Devcontainer

Set the address and the host workspace path in `devcontainer.json` (see `examples/devcontainer/`):

```json
"remoteEnv": {
  "SONAR_REVIEW_HOST_URL": "http://host.docker.internal:9000",
  "SONAR_REVIEW_HOST_WORKSPACE": "${localWorkspaceFolder}"
}
```

Without `SONAR_REVIEW_HOST_URL` the hook tries `host.docker.internal`, the default gateway, `172.17.0.1` and
`sonarqube` on port 9000. Without `SONAR_REVIEW_HOST_WORKSPACE` it copies only the changed files into the scanner
container. The dev container needs Docker access (docker-outside-of-docker).

## Known limitation

Files changed through the Bash tool (for example `sed -i`) are found by comparing git's list of changed files
after each command. They are missed when the project is not a git repository, or when the same command also
commits them.

## Git worktrees

The scanner's git library does not support worktrees, so there the scan runs without git data. Issues are found as
usual; only git-based details in SonarQube, such as who last changed a line, are missing.

## Tests

`make test` (needs [bats](https://github.com/bats-core/bats-core)). Manual real-server procedures: `specs/001-sonarqube-review-hook/quickstart.md`.
