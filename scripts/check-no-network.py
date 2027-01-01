#!/usr/bin/env python3
"""Check the compiler's locked package graph and the native executable's imports."""

import json
from pathlib import Path
import subprocess
import sys
import tempfile


# Reviewed first-party packages in Blood 0.0.29, including transitive dependencies.
BLOOD_COMMIT = "e81cbcb1b714fe58b5f7105029795fb684385674"
DIRECT = {"image", "pty", "regex", "ui", "vt", "yaml"}
APPROVED = DIRECT | {
    "abi", "color", "gpu", "motion", "ui.authority", "ui.doc", "ui.handoff",
    "ui.render_plan", "ui.tokens",
}
NATIVE = {"pty", "ui"}
NETWORK_IMPORTS = {
    "accept", "accept4", "bind", "connect", "connectx", "getaddrinfo",
    "gethostbyaddr", "gethostbyname", "gethostbyname2", "getnameinfo", "listen",
    "recv", "recvfrom", "recvmsg", "send", "sendmsg", "sendto", "socket",
    "OBJC_CLASS_$_NSURLSession", "OBJC_CLASS_$_NSURLConnection",
}


class PolicyError(Exception):
    pass


def blood(*args):
    output = subprocess.check_output(["blood", "--frozen", "--json", *args])
    response = json.loads(output)
    if not response["ok"]:
        raise ValueError(f"Blood failed to resolve {' '.join(args)}")
    return response


def check_packages():
    names = set(blood("check")["packages"])
    if "phantom" not in names:
        raise PolicyError("Missing Phantom package")
    for name in sorted(names):
        if name != "phantom" and name not in APPROVED:
            raise PolicyError(f"Unreviewed dependency: {name}")
        package = blood("pkg", "info", name)
        caps = set(package["caps"])
        if "Net" in caps:
            raise PolicyError(f"Network capability granted to {name}")
        source = package["source"]
        if name == "phantom":
            # The CLI reports [] for omitted local caps, which grants all capabilities.
            if source["kind"] != "workspace" or not caps:
                raise PolicyError("Phantom needs explicit local capability limits")
            if not set(package["deps"]) <= DIRECT:
                raise PolicyError("Unreviewed direct dependency")
            if package["ffi_summary"] != "ffi (0 c_sources, 1 lib)":
                raise PolicyError("Unreviewed application native code or libraries")
        elif (source["kind"] != "git" or
              source["url"] != "https://github.com/anomalyco/blood.git" or
              source["commit"] != BLOOD_COMMIT or
              source["path"] != "pkg/" + name.replace(".", "/") or
              (package["allow_ffi"] and name not in NATIVE)):
            raise PolicyError(f"Unreviewed source or native access for {name}")
    return len(names) - 1


def check_native_imports():
    # A direct FFI call bypasses the language's Net capability. Inspect the
    # linked image, including the native host code, without executing it.
    Path("target").mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(dir="target") as directory:
        binary = Path(directory) / "phantom"
        subprocess.run(["blood", "--frozen", "build", "--release", "-o", binary], check=True)
        flags = ["-u"] if sys.platform == "darwin" else ["-D", "-u"]
        symbols = subprocess.check_output(["nm", *flags, binary], text=True)
        for line in symbols.splitlines():
            if not line.strip():
                continue
            name = line.split()[-1].lstrip("_").split("@")[0].split("$UNIX")[0]
            if name in NETWORK_IMPORTS or name.startswith(("curl_", "nw_connection_", "CFHTTP")):
                raise PolicyError(f"Network import: {name}")


if __name__ == "__main__":
    try:
        count = check_packages()
        check_native_imports()
    except PolicyError as error:
        print(error, file=sys.stderr)
        sys.exit(3)
    except (OSError, ValueError, KeyError, subprocess.CalledProcessError) as error:
        raise SystemExit(f"Cannot verify Phantom's no-network policy: {error}") from error
    print(f"No-network check passed ({count} locked packages and native imports)")
