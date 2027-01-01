# Devcontainer example

`remoteEnv` gives the hook the SonarQube address (`SONAR_REVIEW_HOST_URL`) and the workspace path on the host
(`SONAR_REVIEW_HOST_WORKSPACE`, so the scanner container can mount it under docker-outside-of-docker).
Keep the token out of this file: put `SONAR_TOKEN` (or `API_TOKEN`) in the project's `.env`, which is git-ignored.
Without `SONAR_REVIEW_HOST_WORKSPACE` the hook copies only the changed files into the scanner container instead.
