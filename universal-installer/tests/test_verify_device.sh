#!/bin/sh
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
VERIFY="$SCRIPT_DIR/../installer/verify_device.sh"
MOCK_BIN="$(mktemp -d)"
trap 'rm -rf "$MOCK_BIN"' EXIT HUP INT TERM

cat > "$MOCK_BIN/getprop" <<'MOCK'
#!/bin/sh
case "$1" in
    ro.product.device) printf '%s\n' "${TEST_PRODUCT_DEVICE:-}" ;;
    ro.build.product) printf '%s\n' "${TEST_BUILD_PRODUCT:-}" ;;
    ro.product.vendor.device) printf '%s\n' "${TEST_VENDOR_DEVICE:-}" ;;
    ro.product.system.device) printf '%s\n' "${TEST_SYSTEM_DEVICE:-}" ;;
    *) printf '\n' ;;
esac
MOCK
chmod +x "$MOCK_BIN/getprop"

if PATH="$MOCK_BIN:$PATH" TEST_PRODUCT_DEVICE=zeus sh "$VERIFY" >/dev/null; then
    echo "PASS: accepts zeus"
else
    echo "FAIL: rejected zeus" >&2
    exit 1
fi

if PATH="$MOCK_BIN:$PATH" TEST_PRODUCT_DEVICE=unicorn sh "$VERIFY" >/dev/null 2>&1; then
    echo "FAIL: accepted non-zeus device" >&2
    exit 1
else
    echo "PASS: rejects non-zeus device"
fi

if PATH="$MOCK_BIN:$PATH" sh "$VERIFY" >/dev/null 2>&1; then
    echo "FAIL: accepted unknown device" >&2
    exit 1
else
    echo "PASS: rejects unknown device"
fi

echo "All device verification tests passed."
