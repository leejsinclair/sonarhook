# How to run a local SonarQube server for the review hook

You need Docker with Compose, and the [SonarQube CLI](https://www.sonarsource.com/sonarqube/cli)
(`sonar`). If you already have a server on port 9000, use that one instead.

## Start the server

1. On Linux, check the kernel setting that SonarQube's search engine needs:

   ```sh
   sysctl vm.max_map_count
   ```

   If it is below 524288, raise it:

   ```sh
   echo 'vm.max_map_count=524288' | sudo tee /etc/sysctl.d/99-sonarqube.conf
   sudo sysctl --system
   ```

2. From this folder, start the server:

   ```sh
   docker compose up -d
   ```

3. Wait until the status is `UP`, which can take a few minutes:

   ```sh
   curl -s http://localhost:9000/api/system/status
   ```

4. Open <http://localhost:9000>, log in as `admin` with password `admin`, and set a new password.

5. Log the CLI in:

   ```sh
   sonar auth login -s http://localhost:9000
   ```

The server starts again with Docker, until you stop it.

## Use it from a dev container on Linux

The server listens on this computer only, which a dev container on Linux can't reach. Start it with:

```sh
SONAR_BIND=0.0.0.0 docker compose up -d
```

This also makes it reachable from your network, so set a strong `admin` password first.

## Change the port or the database password

Set `SONAR_PORT` or `SONAR_DB_PASSWORD`, for example in a `.env` file in this folder. Set the
password before the first start: the database keeps the one it was created with. With another
port, also set `SONAR_REVIEW_HOST_URL`, for example `http://localhost:9010`.

## Stop or remove it

```sh
docker compose down       # stop, keeping your projects and history
docker compose down -v    # also delete them
```
