#!/usr/bin/env bash
# Rewrite the cloudcli image: line in k8s/server.yaml to the tag passed in.
# Called by .github/workflows/build-and-rollout.yml after a successful build.
set -euo pipefail

if [ -z "${1:-}" ]; then
  echo "usage: $0 <full-image-ref>" >&2
  exit 1
fi

image="$1"
manifest="k8s/server.yaml"

sed -i -E "s#(image:\s*)ghcr\.io/nelsong6/cloudcli-selfhost:[^[:space:]]+#\\1${image}#g" "${manifest}"

grep -nF "image: ${image}" "${manifest}" >/dev/null
echo "updated ${manifest} to ${image}"
