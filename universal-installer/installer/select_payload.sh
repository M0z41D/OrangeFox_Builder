#!/sbin/sh
# Select a kernel-matched Zeus recovery image and verify its packaged digest.
# This only selects/validates a payload; it does not flash anything.

set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
KERNEL_RELEASE="${1:-}"
PAYLOAD_DIR="${2:-$SCRIPT_DIR/../payloads}"

FAMILY="$(sh "$SCRIPT_DIR/detect_kernel.sh" "$KERNEL_RELEASE")"

case "$FAMILY" in
    5.10) IMAGE="OrangeFox-zeus-kernel-5.10.img" ;;
    6.6)  IMAGE="OrangeFox-zeus-kernel-6.6.img" ;;
    *) echo "ERROR: no payload mapping for kernel family $FAMILY" >&2; exit 4 ;;
esac

MANIFEST="$PAYLOAD_DIR/SHA256SUMS"
IMAGE_PATH="$PAYLOAD_DIR/$IMAGE"

if [ ! -d "$PAYLOAD_DIR" ] || [ -L "$PAYLOAD_DIR" ]; then
    echo "ERROR: payload directory is missing or unsafe." >&2
    exit 5
fi
if [ ! -f "$MANIFEST" ] || [ -L "$MANIFEST" ]; then
    echo "ERROR: payload checksum manifest is missing or unsafe." >&2
    exit 6
fi
if [ ! -f "$IMAGE_PATH" ] || [ -L "$IMAGE_PATH" ]; then
    echo "ERROR: matching recovery payload is missing: $IMAGE" >&2
    exit 7
fi
if ! command -v sha256sum >/dev/null 2>&1; then
    echo "ERROR: sha256sum is unavailable; refusing unverified payload." >&2
    exit 8
fi

EXPECTED="$(awk -v name="$IMAGE" '$2 == name { print $1 }' "$MANIFEST")"
case "$EXPECTED" in
    ''|*[!0-9a-fA-F]*)
        echo "ERROR: checksum entry is missing or malformed for $IMAGE." >&2
        exit 9
        ;;
esac
if [ "${#EXPECTED}" -ne 64 ]; then
    echo "ERROR: checksum must contain exactly 64 hexadecimal characters." >&2
    exit 9
fi

if ! (cd "$PAYLOAD_DIR" && printf '%s  %s\n' "$EXPECTED" "$IMAGE" | sha256sum -c - >/dev/null 2>&1); then
    echo "ERROR: checksum verification failed for $IMAGE." >&2
    exit 10
fi

printf '%s\n' "$IMAGE_PATH"
