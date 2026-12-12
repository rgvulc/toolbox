#!/usr/bin/env bash
set -euo pipefail

#load common variable definitions: FORGEJO_CONTAINER, FORGEJO_IMAGE, FORGEJO_VOLUME, BACKUP_DIR
source "$(dirname "$0")/config.env" 
TIMESTAMP="$(date +"%Y-%m-%d_%H-%M-%S")"
ARCHIVE="${BACKUP_DIR}/forgejo-backup-${TIMESTAMP}.tar.gz"
TMP_ARCHIVE="${ARCHIVE}.tmp"
mkdir -p "$BACKUP_DIR"

# Stop Forgejo if running, and always restart it + clean up any partial archive on exit
WAS_RUNNING="$(docker inspect -f '{{.State.Running}}' "$FORGEJO_CONTAINER" 2>/dev/null || echo false)"
cleanup() {
    rm -f "$TMP_ARCHIVE"
    if [ "$WAS_RUNNING" = "true" ]; then
        docker start "$FORGEJO_CONTAINER" >/dev/null
    fi
}
trap cleanup EXIT

if [ "$WAS_RUNNING" = "true" ]; then
    docker stop "$FORGEJO_CONTAINER" >/dev/null
fi

docker run --rm \
    --mount type=volume,source="$FORGEJO_VOLUME",target=/data,readonly \
    "$FORGEJO_IMAGE" \
    tar -czf - -C /data . \
    > "$TMP_ARCHIVE"

mv "$TMP_ARCHIVE" "$ARCHIVE"
echo "Saved backup to ${ARCHIVE}"
