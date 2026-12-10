# Ampersand project template

Build and run an Ampersand prototype from an ADL script. The template starts with Enrollment, an example with students, courses and modules.

## Run Enrollment

Use Bash, curl, and a running Docker engine with Docker Compose v2. On Windows with WSL2, run the commands from your WSL terminal with a container engine accessible there. Run these commands from the repository root.

```sh
bash scripts/generate-deployment.sh
docker compose --project-directory deploy up -d --build
bash deploy/install.sh
```

Open [http://localhost:8080](http://localhost:8080) and select **Overview** to see the sample data. The first build downloads the images and compiles both the application and its web interface.

The generation step uses the compiler included in prototype framework v3.2.0 (Ampersand v6.3.0) and writes the Compose file, Dockerfiles, database grants and installer to `deploy/`. It creates `deploy/.env` once and preserves it on subsequent runs. Set the database passwords in that file before the first start if you need values other than the local example defaults. Generated files and credentials are ignored by Git. Use this debug-enabled configuration on a trusted development machine and keep the prototype port private.

## Open in Codespaces or VS Code

Create a [Codespace for this template](https://github.com/codespaces/new/AmpersandTarski/project-template?quickstart=1), or open the checkout in VS Code and run **Dev Containers: Reopen in Container**. The development container includes Ampersand and Docker. Run the same quickstart in the integrated terminal, or use **Tasks: Run Task → Ampersand: Build and start prototype** for the generation and build. Run `bash deploy/install.sh` separately for the first installation, then open the forwarded port **8080** from the **Ports** panel.

## Use your own ADL script

For a separate prototype, start with a fresh checkout in a different directory. Put your ADL script and included files under `project/`. Replace `project/main.adl`, or pass another entry point when generating:

```sh
bash scripts/generate-deployment.sh project/my-model.adl
docker compose --project-directory deploy up -d --build
bash deploy/install.sh
```

The generated `deploy/README.md` lists the services and ports for your model. If Enrollment is running in another checkout, stop it first or set an available port using the port variable from `deploy/.env.example` in your new checkout's `deploy/.env`.

## Stop, restart and rebuild

- Stop the prototype with `docker compose --project-directory deploy down`. The database volume is kept.
- Restart with `docker compose --project-directory deploy up -d`.
- After changing the model, regenerate with the same entry point and run `docker compose --project-directory deploy up -d --build`. A changed model may also require a database migration or reinstallation. The installer **replaces** the application database, including entered data. Run it only for a new database or an intentional reset after preserving the data you need.

If the browser reports that the database does not exist on the first run, complete the installer step. For a startup failure, inspect `docker compose --project-directory deploy ps` and `docker compose --project-directory deploy logs`.

## Podman and Apple Silicon

For an experimental rootless Podman setup, run `CONTAINER_ENGINE=podman bash scripts/generate-deployment.sh` and use `podman compose` in place of `docker compose`. This requires an installed Compose provider that supports the generated configuration, including health-based service dependencies. The same installer runs from Bash.

The framework and generated prototype target Linux AMD64. An ARM64 host, including Apple Silicon, needs working AMD64 emulation in its container engine.
