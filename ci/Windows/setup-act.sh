#!/usr/bin/env bash
set -euo pipefail
echo "DOCKER_HOST=npipe:////./pipe/podman-machine-default" >> "$GITHUB_ENV"
echo "TEMP=${RUNNER_TEMP}" >> "$GITHUB_ENV"  # Shorter temp path reduces the chance of exceeding Windows MAX_PATH
echo "TMP=${RUNNER_TEMP}" >> "$GITHUB_ENV"
