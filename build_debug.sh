#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"
swift build
BUILD_DIR="$(swift build --show-bin-path)"
exec "$BUILD_DIR/AppCloser"
