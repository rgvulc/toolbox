#!/usr/bin/env bash
set -euo pipefail

#load common variable definitions: FORGEJO_CONTAINER, FORGEJO_IMAGE, FORGEJO_VOLUME, BACKUP_DIR
source "$(dirname "$0")/config.env"

MODE="${1:-}"
ARCHIVE="${2:-}"
PORT="${3:-3001}"

if { [ "$MODE" != "temp" ] && [ "$MODE" != "perm" ]; } || [ -z "$ARCHIVE" ] || [ ! -f "$ARCHIVE" ]; then
    echo "Usage: $0 <temp|perm> <path-to-tar-archive> [port]" >&2
    exit 1
fi

NEW_VOLUME="forgejo-restore-$$"
TMP_CONTAINER="forgejo-restore-$$"

cleanup() {
    echo ""
    echo "Cleaning up temporary container and volume (${NEW_VOLUME})..."
    docker rm -f "$TMP_CONTAINER" >/dev/null 2>&1 || true
    docker volume rm -f "$NEW_VOLUME" >/dev/null 2>&1 || true
}
if [ "$MODE" = "temp" ]; then
    trap cleanup EXIT
fi

echo "Creating volume ${NEW_VOLUME} and extracting ${ARCHIVE}..."
docker volume create "$NEW_VOLUME" >/dev/null

docker run --rm -i \
    --mount type=volume,source="$NEW_VOLUME",target=/data \
    "$FORGEJO_IMAGE" \
    tar -xzf - -C /data \
    < "$ARCHIVE"

echo "Starting Forgejo at http://localhost:${PORT} (press Ctrl+C to stop)..."
docker run --rm -it \
    --name "$TMP_CONTAINER" \
    -p "127.0.0.1:${PORT}:3000" \
    --mount type=volume,source="$NEW_VOLUME",target=/data \
    "$FORGEJO_IMAGE" || true

if [ "$MODE" = "perm" ]; then
    echo "volume '${NEW_VOLUME}' was kept."
fi