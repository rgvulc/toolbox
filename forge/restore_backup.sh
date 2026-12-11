#!/usr/bin/env bash
set -euo pipefail

ARCHIVE="${1:-}"
PORT="${2:-3001}"

if [ -z "$ARCHIVE" ] || [ ! -f "$ARCHIVE" ]; then
    echo "Usage: $0 <path-to-tar-archive> [port]" >&2
    exit 1
fi

TMP_VOL="forgejo-restore-test-$$"
TMP_CONTAINER="forgejo-restore-test-$$"
FORGEJO_IMAGE="forgejo-fedora:latest"

cleanup() {
    echo ""
    echo "Cleaning up temporary container and volume (${TMP_VOL})..."
    docker rm -f "$TMP_CONTAINER" >/dev/null 2>&1 || true
    docker volume rm -f "$TMP_VOL" >/dev/null 2>&1 || true
}
trap cleanup EXIT

echo "Creating temporary volume ${TMP_VOL} and extracting ${ARCHIVE}..."
docker volume create "$TMP_VOL" >/dev/null

docker run --rm -i \
    --mount type=volume,source="$TMP_VOL",target=/data \
    "$FORGEJO_IMAGE" \
    tar -xzf - -C /data \
    < "$ARCHIVE"

echo "Starting temporary Forgejo at http://localhost:${PORT} (press Ctrl+C to stop and clean up)..."
docker run --rm -it \
    --name "$TMP_CONTAINER" \
    -p "127.0.0.1:${PORT}:3000" \
    --mount type=volume,source="$TMP_VOL",target=/data \
    "$FORGEJO_IMAGE" || true