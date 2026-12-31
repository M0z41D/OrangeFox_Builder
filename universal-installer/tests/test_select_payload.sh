#!/bin/sh
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
SELECT="$SCRIPT_DIR/../installer/select_payload.sh"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT HUP INT TERM
mkdir -p "$TMP/payloads"

expect_rejected() {
    description="$1"
    shift
    if "$@" >/dev/null 2>&1; then
        echo "FAIL: $description" >&2
        exit 1
    fi
    echo "PASS: $description"
}

# Missing payloads must fail closed for both supported kernel families.
expect_rejected "missing 5.10 payload" sh "$SELECT" "5.10.276-test" "$TMP/payloads"
expect_rejected "missing 6.6 payload" sh "$SELECT" "6.6.164-test" "$TMP/payloads"

# Create deterministic test payloads and a matching checksum manifest.
printf 'test recovery image for 5.10\n' > "$TMP/payloads/OrangeFox-zeus-kernel-5.10.img"
printf 'test recovery image for 6.6\n' > "$TMP/payloads/OrangeFox-zeus-kernel-6.6.img"
(
    cd "$TMP/payloads"
    sha256sum OrangeFox-zeus-kernel-5.10.img OrangeFox-zeus-kernel-6.6.img > SHA256SUMS
)

selected="$(sh "$SELECT" "5.10.276-test" "$TMP/payloads")"
case "$selected" in *OrangeFox-zeus-kernel-5.10.img) echo "PASS: selects verified 5.10 payload" ;; *) echo "FAIL: wrong 5.10 payload" >&2; exit 1 ;; esac

selected="$(sh "$SELECT" "6.6.164-test" "$TMP/payloads")"
case "$selected" in *OrangeFox-zeus-kernel-6.6.img) echo "PASS: selects verified 6.6 payload" ;; *) echo "FAIL: wrong 6.6 payload" >&2; exit 1 ;; esac

printf 'tampered image\n' >> "$TMP/payloads/OrangeFox-zeus-kernel-6.6.img"
expect_rejected "tampered 6.6 payload" sh "$SELECT" "6.6.164-test" "$TMP/payloads"

echo "All payload selection tests passed."
