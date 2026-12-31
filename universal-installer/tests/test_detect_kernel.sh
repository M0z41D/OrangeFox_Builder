#!/bin/sh
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
DETECT="$SCRIPT_DIR/../installer/detect_kernel.sh"

expect_family() {
    release="$1"
    expected="$2"
    actual="$(sh "$DETECT" "$release")"
    if [ "$actual" != "$expected" ]; then
        echo "FAIL: $release -> '$actual' (expected '$expected')" >&2
        exit 1
    fi
    echo "PASS: $release -> $actual"
}

expect_rejected() {
    release="$1"
    if sh "$DETECT" "$release" >/dev/null 2>&1; then
        echo "FAIL: unsupported release accepted: $release" >&2
        exit 1
    fi
    echo "PASS: rejected $release"
}

expect_family "5.10.198-android12-9-gki" "5.10"
expect_family "5.10.276-lineage" "5.10"
expect_family "6.6.30-android15-8-gki" "6.6"
expect_family "6.6.164-lineage" "6.6"
expect_rejected "5.15.123"
expect_rejected "6.1.75"
expect_rejected "kernel-unknown"

echo "All kernel detection tests passed."
