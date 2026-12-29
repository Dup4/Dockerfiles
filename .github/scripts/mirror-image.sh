#!/usr/bin/env bash
set -euo pipefail

base_url="${IMAGE_MIRROR_URL:-https://mirror.hk.b-in.top}"
token="${IMAGE_MIRROR_API_TOKEN:-}"

if [[ -z "${token}" ]]; then
    echo "IMAGE_MIRROR_API_TOKEN is not configured" >&2
    exit 1
fi
if [[ $# -eq 0 ]]; then
    echo "Usage: $0 <image> [<image> ...]" >&2
    exit 1
fi

for image in "$@"; do
    target="${image#docker.io/}"
    payload="$(jq -cn --arg source "${image}" --arg target "${target}" '{source: $source, target: $target}')"
    echo "Syncing ${image} to Aliyun registry..."
    curl --fail-with-body --silent --show-error \
        --max-time 1800 \
        -X POST "${base_url}/sync" \
        -H "Authorization: Bearer ${token}" \
        -H "Content-Type: application/json" \
        -d "${payload}"
    echo
done
