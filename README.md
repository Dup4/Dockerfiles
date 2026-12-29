# Dockerfiles

Build workflows push images to Docker Hub as `dup4/<image>:<tag>` and then
trigger the image mirror API on hk (`https://image-mirror.dup4.com/sync`) to
mirror the same tag to Aliyun Container Registry. The workflows require the
`IMAGE_MIRROR_API_TOKEN` repository secret.

For manual mirrors, use
[`scripts/push_mirror_image.sh`](https://github.com/Dup4/homelab/blob/main/scripts/push_mirror_image.sh)
from Dup4/homelab:
