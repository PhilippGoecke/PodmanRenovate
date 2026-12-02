#!/usr/bin/env bash
set -euo pipefail

# Usage: ./podman-run-renovate.bash <path-to-repo> [extra renovate args...]
# Runs Renovate in Podman against the repository at the given path (local platform).

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <path> [renovate args...]" >&2
  exit 1
fi

REPO_PATH="$(realpath "$1")"
shift

if [[ ! -d "$REPO_PATH" ]]; then
  echo "Error: '$REPO_PATH' is not a directory" >&2
  exit 1
fi

RENOVATE_IMAGE="${RENOVATE_IMAGE:-docker.io/renovate/renovate:latest}"

podman run --rm -it \
  -v "$REPO_PATH:/repo:Z" \
  -w /repo \
  -e LOG_LEVEL="${LOG_LEVEL:-info}" \
  -e RENOVATE_TOKEN="${RENOVATE_TOKEN:-}" \
  -e GITHUB_COM_TOKEN="${GITHUB_COM_TOKEN:-}" \
  "$RENOVATE_IMAGE" \
  renovate --platform=local "$@"
