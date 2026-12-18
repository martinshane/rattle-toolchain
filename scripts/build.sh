#!/usr/bin/env bash
# Build the Rattle toolchain image locally.
# Needs an x86-64 Linux host (or emulation) with AVX2, ~32 GiB RAM and
# several hours: this runs Rattle's full source bootstrap.
# Usage: bash scripts/build.sh [extra docker buildx args...]
set -euo pipefail
cd "$(dirname "$0")/.."
rev=$(sed -n 's/^ARG RATTLE_REV=//p' Dockerfile | head -1)
docker buildx build \
  --platform linux/amd64 \
  --target toolchain \
  --build-arg BOOTSTRAP_JOBS="${BOOTSTRAP_JOBS:-6}" \
  -t "ghcr.io/martinshane/rattle-toolchain:${rev}" \
  "$@" .
