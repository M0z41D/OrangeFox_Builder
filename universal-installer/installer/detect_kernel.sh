#!/sbin/sh
# Detect the Android kernel family used by a kernel-less recovery on Xiaomi Zeus.
# This recovery must reuse the active Android boot kernel. Do not use this
# detector with a recovery image that embeds its own kernel.

set -eu

kernel_release="${1:-}"
if [ -z "$kernel_release" ]; then
    kernel_release="$(uname -r 2>/dev/null || true)"
fi

if [ -z "$kernel_release" ]; then
    echo "ERROR: unable to read the running kernel release." >&2
    exit 2
fi

kernel_family="$(printf '%s\n' "$kernel_release" | sed -n 's/^\([0-9][0-9]*\)\.\([0-9][0-9]*\)\..*/\1.\2/p')"

case "$kernel_family" in
    5.10)
        printf '%s\n' "5.10"
        ;;
    6.6)
        printf '%s\n' "6.6"
        ;;
    *)
        echo "ERROR: unsupported or unrecognized kernel: $kernel_release" >&2
        echo "Supported kernel families: 5.10 and 6.6." >&2
        exit 3
        ;;
esac
