#!/usr/bin/env bash
# Resolve and compile real packages. The fixture binaries are never executed.
set -euo pipefail
script_dir="$(cd "$(dirname "$0")" && pwd)"
cd "$script_dir/.."
mkdir -p target
fixture="$(mktemp -d "$PWD/target/network-policy.XXXXXXXX")"
trap 'rm -rf "$fixture"' EXIT
export BLOOD_OFFLINE=1
mkdir -p "$fixture/src"
cat > "$fixture/src/main.blood" <<'BLOOD'
namespace phantom
pub fn main() {}
BLOOD

manifest() {
  cat > "$fixture/package.blood" <<BLOOD
Package {
    name: "phantom"
    entry: "phantom.main"
    src: "src"
    toolchain: "0.0.29"
    $1
    ffi: Ffi { symbols: ["socket"], common: Link { libs: ["sqlite3"] } }
}
BLOOD
}

check_fixture() {
  (cd "$fixture" && python3 "$script_dir/check-no-network.py")
}

reject() {
  if check_fixture; then
    echo "Unexpectedly allowed $1" >&2
    exit 1
  elif [ "$?" -ne 3 ]; then
    echo "Checker failed before it could evaluate $1" >&2
    exit 1
  fi
}

manifest 'caps: [.Stdio]'
check_fixture
manifest 'caps: [.Stdio, .Net]'
reject 'a Net grant'
manifest ''
reject 'unrestricted local capabilities'
manifest 'caps: [.Stdio]'
cat > "$fixture/src/main.blood" <<'BLOOD'
namespace phantom
extern service Host {
    fn socket(domain: i32, kind: i32, protocol: i32) -> i32 = "socket"
}
pub fn main() -> u8 {
    provide { Host } {
        if Host.socket(-1, -1, -1) == -1 { return 1 }
        0
    }
}
BLOOD
reject 'direct native socket access'
