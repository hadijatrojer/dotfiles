#!/usr/bin/env python3
"""Sync the global npm tools listed in globals.txt."""

import argparse
import shutil
import subprocess
from pathlib import Path


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--check", action="store_true", help="Report missing tools.")
    mode.add_argument("--update", action="store_true", help="Refresh all listed tools.")
    parser.add_argument("--prefix", type=Path, default=Path.home() / ".local")
    args = parser.parse_args()

    prefix = args.prefix.expanduser().resolve()
    manifest = Path(__file__).with_name("globals.txt")
    packages = [
        name
        for line in manifest.read_text(encoding="utf-8").splitlines()
        if (name := line.partition("#")[0].strip())
    ]
    installed_root = prefix / "lib" / "node_modules"
    missing = [
        name
        for name in packages
        if not (installed_root / name / "package.json").is_file()
    ]

    if args.check:
        for name in missing:
            print(f"Missing: {name}")
        if missing:
            return 1

    to_install = packages if args.update else missing
    if not to_install:
        print(f"All listed npm globals are installed in {prefix}.")
        return 0

    npm = shutil.which("npm")
    if npm is None:
        parser.exit(1, "npm not found. Install Node.js or run under mise.\n")

    return subprocess.run(
        [npm, "install", "--global", "--prefix", str(prefix), *to_install],
        check=False,
    ).returncode


if __name__ == "__main__":
    raise SystemExit(main())
