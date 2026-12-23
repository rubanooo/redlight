#!/usr/bin/env bash
# Bouwt Redlight.app en opent hem met het paneel in beeld.
set -euo pipefail
cd "$(dirname "$0")"
./build.sh
pkill -x Redlight || true
open dist/Redlight.app --args --open
