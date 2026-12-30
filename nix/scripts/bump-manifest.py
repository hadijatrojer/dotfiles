#!/usr/bin/env python3
"""Refresh Gardenpc's package pins from upstream release metadata."""

import argparse
import json
import re
from pathlib import Path
from tempfile import TemporaryDirectory
from urllib.request import urlopen

MANIFESTS = Path(__file__).resolve().parents[1] / "manifests"
T3_SUMS = "https://github.com/pingdotgg/t3code/releases/latest/download/SHA256SUMS"
REX_STABLE = "https://blob.superlogical.com/api/releases/rex/stable"
REX_FILENAME = "rex-linux-amd64.tar.gz"


def fetch_text(url: str) -> str:
    with urlopen(url, timeout=30) as response:
        return response.read().decode("utf-8")


def t3code_release() -> dict[str, str]:
    matches = re.findall(
        r"^([0-9a-fA-F]{64})[ \t]+\*?(t3-(\d+\.\d+\.\d+)-linux-x64\.tar\.gz)[ \t\r]*$",
        fetch_text(T3_SUMS),
        re.MULTILINE,
    )
    if len(matches) != 1:
        raise ValueError("expected one stable Linux x64 CLI entry in T3 SHA256SUMS")
    sha256, filename, version = matches[0]
    return {"version": version, "filename": filename, "sha256": sha256.lower()}


def rex_release() -> dict[str, str]:
    release = json.loads(fetch_text(REX_STABLE))
    version = release["version"]
    matches = [
        artifact
        for artifact in release["artifacts"]
        if artifact["filename"] == REX_FILENAME
    ]
    if len(matches) != 1:
        raise ValueError(f"expected one {REX_FILENAME} in the Rex stable feed")
    artifact = matches[0]
    url = artifact["downloadUrl"]
    sha256 = artifact["sha256"]
    if not re.fullmatch(r"\d+\.\d+\.\d+", version):
        raise ValueError("invalid Rex stable version")
    if not re.fullmatch(
        rf"https://blob\.superlogical\.com/download/rex/stable/[0-9a-f]+/{re.escape(REX_FILENAME)}",
        url,
    ):
        raise ValueError("invalid Rex stable archive URL")
    if not re.fullmatch(r"[0-9a-fA-F]{64}", sha256):
        raise ValueError("invalid Rex archive SHA-256")
    return {"version": version, "url": url, "sha256": sha256.lower()}


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("package", choices=("t3code", "rex"))
    args = parser.parse_args()
    path = MANIFESTS / f"{args.package}.json"
    try:
        release = t3code_release() if args.package == "t3code" else rex_release()
        contents = json.dumps(release, indent=2) + "\n"
        if path.read_text(encoding="utf-8") == contents:
            print(f"{args.package} {release['version']} is already pinned")
            return

        with TemporaryDirectory(dir=path.parent) as directory:
            temporary = Path(directory) / path.name
            temporary.write_text(contents, encoding="utf-8")
            temporary.replace(path)
        print(f"Updated nix/manifests/{path.name} to {release['version']}")
    except (OSError, ValueError, KeyError, TypeError) as error:
        parser.exit(1, f"{args.package}: {error}\n")


if __name__ == "__main__":
    main()
