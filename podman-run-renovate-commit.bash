#!/usr/bin/env bash
set -euo pipefail

# Usage: ./podman-run-renovate-commit.bash <path-to-repo> [extra renovate args...]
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

if ! git -C "$REPO_PATH" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "Error: '$REPO_PATH' is not a Git repository" >&2
  exit 1
fi

BRANCH_NAME="${RENOVATE_BRANCH:-renovate/local-$(date +%Y%m%d-%H%M%S)}"
git -C "$REPO_PATH" switch -c "$BRANCH_NAME"

RENOVATE_IMAGE="${RENOVATE_IMAGE:-docker.io/renovate/renovate:latest}"

podman run --rm -it \
  -v "$REPO_PATH:/repo:Z" \
  -w /repo \
  -e LOG_LEVEL="${LOG_LEVEL:-info}" \
  -e RENOVATE_TOKEN="${RENOVATE_TOKEN:-}" \
  -e GITHUB_COM_TOKEN="${GITHUB_COM_TOKEN:-}" \
  "$RENOVATE_IMAGE" \
  renovate --platform=local "$@"

git -C "$REPO_PATH" add -A
if ! git -C "$REPO_PATH" diff --cached --quiet; then
  GIT_AUTHOR_NAME="${GIT_AUTHOR_NAME:-Renovate Local}" \
  GIT_AUTHOR_EMAIL="${GIT_AUTHOR_EMAIL:-renovate-local@localhost}" \
  GIT_COMMITTER_NAME="${GIT_COMMITTER_NAME:-Renovate Local}" \
  GIT_COMMITTER_EMAIL="${GIT_COMMITTER_EMAIL:-renovate-local@localhost}" \
    git -C "$REPO_PATH" commit -m "Apply Renovate updates"
fi
