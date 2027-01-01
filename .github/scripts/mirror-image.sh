#!/usr/bin/env bash
set -euo pipefail

base_url="${IMAGE_MIRROR_URL:-https://image-mirror.hk.b-in.top}"
base_url="${base_url%/}"
token="${IMAGE_MIRROR_API_TOKEN:-}"
poll_interval="${IMAGE_MIRROR_POLL_INTERVAL:-5}"
timeout="${IMAGE_MIRROR_TIMEOUT:-1800}"
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
target_list_file="${IMAGE_MIRROR_TARGET_LIST:-${script_dir}/../image-mirror-targets.txt}"

if [[ -z "${token}" ]]; then
    echo "IMAGE_MIRROR_API_TOKEN is not configured" >&2
    exit 1
fi
if [[ $# -eq 0 ]]; then
    echo "Usage: $0 <image> [<image> ...]" >&2
    exit 1
fi
if [[ ! -f "${target_list_file}" ]]; then
    echo "Mirror target list not found: ${target_list_file}" >&2
    exit 1
fi

target_allowed() {
    local target="$1"
    local pattern
    while IFS= read -r pattern || [[ -n "${pattern}" ]]; do
        pattern="${pattern#"${pattern%%[![:space:]]*}"}"
        pattern="${pattern%"${pattern##*[![:space:]]}"}"
        if [[ -z "${pattern}" || "${pattern}" == \#* ]]; then
            continue
        fi
        # shellcheck disable=SC2254
        case "${target}" in
            ${pattern}) return 0 ;;
        esac
    done < "${target_list_file}"
    return 1
}

for image in "$@"; do
    target="${image#docker.io/}"
    if ! target_allowed "${target}"; then
        echo "Target ${target} is not allowed by ${target_list_file}" >&2
        exit 1
    fi
    payload="$(jq -cn --arg source "${image}" --arg target "${target}" '{source: $source, target: $target}')"
    echo "Requesting sync for ${image}..."
    if ! response="$(curl --fail-with-body --silent --show-error \
        --max-time 60 \
        -X POST "${base_url}/sync" \
        -H "Authorization: Bearer ${token}" \
        -H "Content-Type: application/json" \
        -d "${payload}")"; then
        echo "Mirror API request failed:" >&2
        printf '%s\n' "${response}" >&2
        exit 1
    fi
    echo "${response}"
    job_id="$(jq -er '.job_id' <<< "${response}")"
    deadline=$(( $(date +%s) + timeout ))
    while true; do
        if (( $(date +%s) > deadline )); then
            echo "Timed out waiting for mirror job ${job_id}" >&2
            exit 1
        fi
        sleep "${poll_interval}"
        if ! response="$(curl --fail-with-body --silent --show-error \
            --max-time 60 \
            "${base_url}/jobs/${job_id}" \
            -H "Authorization: Bearer ${token}")"; then
            echo "Mirror API request failed:" >&2
            printf '%s\n' "${response}" >&2
            exit 1
        fi
        status="$(jq -r '.status // "unknown"' <<< "${response}")"
        case "${status}" in
            succeeded)
                echo "${response}"
                break
                ;;
            failed)
                echo "${response}" >&2
                echo "Mirror job ${job_id} failed" >&2
                exit 1
                ;;
            queued|running)
                echo "Mirror job ${job_id} is ${status}..."
                ;;
            *)
                echo "${response}" >&2
                echo "Unexpected mirror job status for ${job_id}: ${status}" >&2
                exit 1
                ;;
        esac
    done
done
