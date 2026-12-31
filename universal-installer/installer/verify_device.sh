#!/sbin/sh
# Refuse to run on devices other than Xiaomi 12 Pro (zeus).

set -eu

if ! command -v getprop >/dev/null 2>&1; then
    echo "ERROR: getprop is unavailable; cannot verify device identity." >&2
    exit 2
fi

found_zeus=0
for property in \
    ro.product.device \
    ro.build.product \
    ro.product.vendor.device \
    ro.product.system.device
do
    value="$(getprop "$property" 2>/dev/null | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]')"
    if [ "$value" = "zeus" ]; then
        found_zeus=1
    fi
done

if [ "$found_zeus" -ne 1 ]; then
    echo "ERROR: device identity is not confirmed as zeus; installation blocked." >&2
    exit 3
fi

echo "zeus"
