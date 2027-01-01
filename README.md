# Dockerfiles

Build workflows push images to Docker Hub as `dup4/<image>:<tag>` and then
trigger the image mirror API on hk (`https://image-mirror.hk.b-in.top/sync`,
the direct-origin endpoint used by CI to avoid the Cloudflare challenge on
`image-mirror.dup4.com`) to mirror the same tag to Aliyun Container Registry.
The workflows require two repository secrets: `IMAGE_MIRROR_API_TOKEN` and
`IMAGE_MIRROR_URL` (set to `https://image-mirror.hk.b-in.top`). The mirror
script falls back to that direct-origin URL when `IMAGE_MIRROR_URL` is unset.

The mirror token is restricted on the service side to the target patterns in
[`.github/image-mirror-targets.txt`](.github/image-mirror-targets.txt):

- `dup4/devdocs:*`
- `dup4/frpc:*`
- `dup4/frps:*`
- `dup4/icpc-live:*`
- `dup4/openresty:*`
- `dup4/xcpc-tools:*`

`.github/scripts/mirror-image.sh` enforces the same list locally before calling
the API; keep it in sync with `image_mirror_target_allowlist` in
[Dup4/homelab](https://github.com/Dup4/homelab).

For manual mirrors, use
[`scripts/push_mirror_image.sh`](https://github.com/Dup4/homelab/blob/main/scripts/push_mirror_image.sh)
from Dup4/homelab.
