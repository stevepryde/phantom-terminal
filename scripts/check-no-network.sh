#!/usr/bin/env bash
# Local review only. Never run the application or access the network.
set -euo pipefail
script_dir="$(cd "$(dirname "$0")" && pwd)"
cd "$script_dir/.."
export BLOOD_OFFLINE=1
exec python3 "$script_dir/check-no-network.py"
