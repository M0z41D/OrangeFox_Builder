#!/bin/sh
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
sh "$SCRIPT_DIR/test_detect_kernel.sh"
sh "$SCRIPT_DIR/test_verify_device.sh"
sh "$SCRIPT_DIR/test_select_payload.sh"
