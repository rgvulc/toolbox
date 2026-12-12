#!/usr/bin/env bash
set -euo pipefail

#load common variable definitions: FORGEJO_CONTAINER, FORGEJO_IMAGE, FORGEJO_VOLUME, BACKUP_DIR
source "$(dirname "$0")/config.env"
docker build -t "$FORGEJO_IMAGE" "$(dirname "$0")"
