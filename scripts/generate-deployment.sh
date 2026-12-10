#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

engine=${CONTAINER_ENGINE:-docker}
framework_image=ampersandtarski/prototype-framework:v3.2.0
entrypoint=${1:-project/main.adl}

if [[ ! -f "$entrypoint" || "$entrypoint" != project/* ]]; then
    printf 'Choose an ADL file under project/, for example project/main.adl.\n' >&2
    exit 1
fi

case "$engine" in
    docker) container_options=(--user "$(id -u):$(id -g)" -v "$PWD:/workspace");;
    podman) container_options=(--userns=keep-id -v "$PWD:/workspace:Z");;
    *) printf 'Set CONTAINER_ENGINE to docker or podman.\n' >&2; exit 1;;
esac

"$engine" run --rm --platform linux/amd64 "${container_options[@]}" \
    -w /workspace --entrypoint /usr/local/bin/ampersand "$framework_image" \
    deploy "$entrypoint" --output-dir deploy

# Keep the compiler that generated the deployment and the compiler used during the build in sync.
sed "s|^FRAMEWORK_IMAGE=.*|FRAMEWORK_IMAGE=$framework_image|" deploy/.env.example > deploy/.env.example.tmp
mv deploy/.env.example.tmp deploy/.env.example
if [[ ! -e deploy/.env ]]; then
    # Compose otherwise uses "deploy" for every checkout, sharing their containers and volumes.
    project_id=$(printf '%s' "$PWD" | cksum | cut -d ' ' -f 1)
    {
        printf 'COMPOSE_PROJECT_NAME=ampersand-%s\n' "$project_id"
        cat deploy/.env.example
    } > deploy/.env
fi
