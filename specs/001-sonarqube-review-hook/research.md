# Research: SonarQube Review Hook

All Technical Context unknowns are resolved below. Items marked **To verify** are risks to be proven by the first implementation tasks, not blockers for the design.

## R1. How a review is run (amended 2026-10-16 after the T007 spike)

- **Decision**: Run the official scanner image (`sonarsource/sonar-scanner-cli`) through Docker, once per project, restricted to the changed files with `sonar.inclusions`, uploading the report to the server. Poll the compute-engine task with `sonar api get /api/ce/task?id=...` (the task id is printed in the scanner output) until `SUCCESS`, `FAILED` or `CANCELED`, then read issues with `sonar list issues -p <key> --format json` and the gate with `sonar quality-gate status -p <key> --format json`. The SonarQube CLI is still used for everything except the scan itself. The token is passed to Docker as `-e SONAR_TOKEN` (inherited, never on the command line).
- **Why not `sonar analyze`**: it is server-side "Vortex" analysis, documented as requiring SonarQube Cloud; on this self-hosted server it fails with 404 for every file (see spike result below).
- **Rationale**: Needs no Java in the dev container or host; the image is cached by the host Docker daemon across container rebuilds.
- **Mounting under docker-outside-of-docker**: the daemon runs on the host, so a bind-mount source must be a host path. (1) If `SONAR_REVIEW_HOST_WORKSPACE` is set (devcontainer `remoteEnv` value `${localWorkspaceFolder}`), mount `$SONAR_REVIEW_HOST_WORKSPACE` at `/usr/src`; the container workspace path maps to it. (2) Outside a container, mount the project root. (3) In a container without that variable, fall back to `docker create`, `docker cp` of the changed files (relative paths preserved) plus a generated properties file, and `docker start -a`.
- **Network**: inside a container the scanner joins the dev container's network namespace (`--network container:<id>`, id from `hostname`) so the resolved server address works unchanged; outside a container it uses `--network host` when the address is `localhost`, otherwise the default network.
- **Alternatives rejected**: `sonar analyze` (Cloud only); scanner JRE and engine fetched from the server (JRE cost in every devcontainer); API-only (cannot see new edits).
- **Spike facts (verified)**: scan of two files finished in about 5 s; the task reached `SUCCESS`; `sonar list issues` prints a `Using project key: ...` line before the JSON, which the parser must skip; issues carry `severity` in the legacy vocabulary (`MAJOR`) and `impacts[].severity` in MQR (`MEDIUM`); `component` is `<projectKey>:<relative path>`; **this Community server has no shell analyzer** (a `.sh` file is not analysed), so fixtures and the quickstart use Python.

## R2. Detecting files changed in the current turn

- **Decision**: A PostToolUse hook on `Edit`, `Write`, `MultiEdit` and `NotebookEdit` appends each path to a per-session state file. The Stop hook reads and clears it. A UserPromptSubmit hook clears it and the round counter.
- **Rationale**: Works without git, matches "changed in the current turn" exactly, and costs nothing per edit.
- **Alternatives**: `git status` or `git diff` at Stop (needs git, mixes in the developer's own uncommitted work, so it would review files the agent did not change); file hash snapshots at prompt start (more code, same result).
- **Known limitation**: files changed by shell commands run through the Bash tool were not seen in the first version. Since then they are found by comparing git's changed files after each command; what is still missed is in the quickstart.

## R3. Making the agent act on the findings

- **Decision**: The Stop hook prints `{"decision":"block","reason":"<findings>"}` on stdout to make Claude continue. It prints nothing (exit 0) to let it stop. A short status line for skipped, timed-out or clean reviews goes in `systemMessage` so the developer and agent both see it without forcing a turn.
- **Rationale**: This is the documented Stop hook contract. The consecutive-round limit is counted by the hook itself, so the hook does not depend on `stop_hook_active`.
- **To verify**: that a `systemMessage` reaches the agent's context as intended; if not, deliver non-blocking messages through `additionalContext` on the next prompt.

## R4. Resolving the SonarQube project

- **Decision**: For each changed file, walk up directories to the nearest `sonar-project.properties` and read `sonar.projectKey`. If the file has no key, use the directory name of that file's folder. If no file is found, use the repository root folder name. Group files by key.
- **Rationale**: Matches FR-020 and the clarified fallback. The repository root is the directory holding `.git`, else Claude's working directory.
- **Project creation**: `sonar api post /api/projects/create` with name and key. A 403 or 401 means "no permission", so the project is skipped with a reason.

## R5. Reaching the host from a devcontainer

- **Decision**: Resolution order: (1) `SONAR_REVIEW_HOST_URL` or `SONAR_HOST_URL`, which a devcontainer sets through `remoteEnv` or compose; (2) if in a container, probe in turn `http://host.docker.internal:9000`, the default gateway from `/proc/net/route`, `http://172.17.0.1:9000`, and `http://sonarqube:9000` (compose service name); (3) `http://localhost:9000`. A candidate is accepted when `/api/system/status` returns `"status":"UP"` within 2 seconds.
- **Container detection**: `/.dockerenv` exists, or `REMOTE_CONTAINERS`/`CODESPACES` is set, or `/proc/1/cgroup` mentions docker or containerd.
- **Rationale**: The sample devcontainer shares the host's Docker daemon and puts the dev container on the compose network, so a service name may resolve; Docker Desktop provides `host.docker.internal`; Linux hosts need the gateway. `sonar auth status` on this machine already reports the bridge address `172.17.0.1`.

## R6. Credentials

- **Decision**: Token lookup order: `SONAR_TOKEN`, then `API_TOKEN` (the key used in this project's `.env`), both read from the environment or from `.env` in the project root; otherwise rely on the CLI's stored login. The token is passed to child processes only through the environment and never on a command line. All log output passes through a redactor that removes the token value.
- **Rationale**: Matches FR-012. The `.env` file is parsed with a tiny reader rather than sourced, so its contents cannot run as code.

## R7. Severity mapping and message size

- **Decision**: Accept both severity vocabularies (MQR: BLOCKER, HIGH, MEDIUM, LOW, INFO; standard: BLOCKER, CRITICAL, MAJOR, MINOR, INFO). Map to tiers: critical = BLOCKER; high = HIGH, MEDIUM, CRITICAL, MAJOR; low = LOW, INFO, MINOR. Cap the agent message at 6000 characters by default (`SONAR_REVIEW_MAX_MESSAGE_CHARS`), most severe first.
- **Rationale**: The server may run either mode. The cap is a plan-level default for the spec's "bounded size" and is configurable.

## R8. Tech debt register ownership

- **Decision**: The agent is told to add a register entry, with a reason, for any issue it chooses not to fix. As a backstop the hook appends an entry for any issue that is still reported in the next review (or when the round limit is reached, or the review contained only low issues), with the reason "not fixed after review round N". Entries are keyed by the SonarQube issue key, so repeated reports never create a second entry.
- **Rationale**: FR-019 needs the reason for skipping, which only the agent knows, but the register must be complete even when the agent forgets.

## R9. Concurrency

- **Decision**: One lock directory per project key under `docs/.sonar-review/.state/locks/`, created with `mkdir` (atomic). A lock older than twice the maximum wait is treated as stale and removed. A second review that cannot take the lock is skipped with a message.

## R10. Test strategy

- **Decision**: bats tests drive the real entry points with a fake `sonar` executable and a fake HTTP server placed first on `PATH`. The fakes can return success, delay, 401/403/404, failed tasks and no answer, so that they can fail as the real system can. Real-server runs are manual (see quickstart).
- **Gap**: bats, a test target and a declared test command do not exist yet. The first task must add them; the Verification Plan's command table stays empty until the developer does so.

## R1 spike result (task T007, 2026-10-16)

Run against the real local server (SonarQube 26.10.0 Community, `sonar` CLI 1.10.0, stored login):

- `sonar analyze --file <f> -p <key> --format json` is **server-side "Vortex" analysis** (`analyze agentic`). It returns findings directly in `agentic.files[]` with `summary.totalIssues`; there is no compute-engine task to poll. It does not upload a scan.
- **On this server it fails for every file**, even with the project existing: `agentic.failures[0].message = "Vortex analysis failed. SonarQube API error: 404 - Resource not found."` The CLI exits without findings. The server appears not to offer that endpoint (likely an edition limitation). Not yet confirmed which edition feature is required.
- `sonar api post /api/projects/create` works with the stored login (project `sonarhook-spike` created; server had no projects before). `sonar api get "/api/projects/search?q=..."` works. `-d` is valid only for post/patch/put.
- `sonar api get /api/v2/analysis/engine` and `/api/v2/analysis/jres` work: the server serves a scanner engine JAR and a Linux x64 JRE, so a classic scanner upload followed by compute-engine polling is possible.
- `sonar list issues` (`-p`, `--file`, `--severities`, `--format json`, `--new-code`) and `sonar quality-gate status -p --format json` exist; they read results of uploaded scans, not of Vortex.

**Consequence**: the design in R1 (use `sonar analyze` as the review engine) does not work against this server. Alternatives are listed in the decision raised with the developer.

## R11. Pointing the SonarQube CLI at the resolved address (found while implementing US3)

The CLI uses its stored login (here the bridge address `172.17.0.1`) and ignores `SONAR_HOST_URL`. It does honour **`SONARQUBE_CLI_SERVER` together with `SONARQUBE_CLI_TOKEN`** (both must be set; verified with `sonar api get -v`: the request went to the address in the variable). The hook therefore exports both for every `sonar` call, taking the server from the resolved address and the token from `SONAR_TOKEN` / `API_TOKEN`, passed through the environment only. When no token is configured the CLI's stored login and server are used unchanged.
