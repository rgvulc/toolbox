#!/usr/bin/env bash
set -euo pipefail

#load common variable definitions: FORGEJO_CONTAINER, FORGEJO_IMAGE, FORGEJO_VOLUME, BACKUP_DIR
source "$(dirname "$0")/config.env"

docker run -d \
      --name "$FORGEJO_CONTAINER" \
      -p 127.0.0.1:3000:3000 \
      --mount type=volume,source="$FORGEJO_VOLUME",target=/data \
      --restart unless-stopped \
      "$FORGEJO_IMAGE"