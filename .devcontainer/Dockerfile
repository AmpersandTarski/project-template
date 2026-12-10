FROM --platform=linux/amd64 ampersandtarski/prototype-framework:v3.2.0 AS framework
FROM mcr.microsoft.com/devcontainers/base:bookworm
COPY --from=framework /usr/local/bin/ampersand /usr/local/bin/ampersand
RUN apt-get update \
    && apt-get install -y --no-install-recommends graphviz \
    && rm -rf /var/lib/apt/lists/*
