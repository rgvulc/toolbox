#!/usr/bin/env bash
set -euo pipefail

MODE="${1:-}"
ARCHIVE="${2:-}"
PORT="${3:-3001}"

if { [ "$MODE" != "temp" ] && [ "$MODE" != "perm" ]; } || [ -z "$ARCHIVE" ] || [ ! -f "$ARCHIVE" ]; then
    echo "Usage: $0 <temp|perm> <path-to-tar-archive> [port]" >&2
    exit 1
fi

VOL="forgejo-restore-$$"
TMP_CONTAINER="forgejo-restore-$$"
FORGEJO_IMAGE="forgejo-fedora:latest"

cleanup() {
    echo ""
    echo "Cleaning up temporary container and volume (${VOL})..."
    docker rm -f "$TMP_CONTAINER" >/dev/null 2>&1 || true
    docker volume rm -f "$VOL" >/dev/null 2>&1 || true
}
if [ "$MODE" = "temp" ]; then
    trap cleanup EXIT
fi

echo "Creating volume ${VOL} and extracting ${ARCHIVE}..."
docker volume create "$VOL" >/dev/null

docker run --rm -i \
    --mount type=volume,source="$VOL",target=/data \
    "$FORGEJO_IMAGE" \
    tar -xzf - -C /data \
    < "$ARCHIVE"

echo "Starting Forgejo at http://localhost:${PORT} (press Ctrl+C to stop)..."
docker run --rm -it \
    --name "$TMP_CONTAINER" \
    -p "127.0.0.1:${PORT}:3000" \
    --mount type=volume,source="$VOL",target=/data \
    "$FORGEJO_IMAGE" || true

if [ "$MODE" = "perm" ]; then
    echo "Volume '${VOL}' was kept."
fi