#!/usr/bin/env python3
from __future__ import annotations

import argparse
import os
import subprocess
import sys
from dataclasses import dataclass
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent


@dataclass(frozen=True)
class Package:
    name: str
    stow_dir: Path
    # Link files individually instead of folding whole directories into one
    # symlink. Needed when apps write into the target dirs (e.g. Chrome
    # creating launchers in ~/.local/share/applications).
    no_folding: bool = False


PACKAGES = [
    Package("btop", REPO_ROOT),
    Package("debrief", REPO_ROOT),
    Package("foot", REPO_ROOT),
    Package("nvim", REPO_ROOT),
    Package("noctalia", REPO_ROOT, no_folding=True),
    Package("pi", REPO_ROOT),
    Package("ramble", REPO_ROOT),
    Package("scripts", REPO_ROOT),
    # Keep ~/.agents/skills a real dir so tool-installed skills (mu, museum)
    # link in there instead of landing in the repo.
    Package("skills", REPO_ROOT, no_folding=True),
    Package("sway", REPO_ROOT),
    Package("swayward", REPO_ROOT),
    Package("tmux", REPO_ROOT),
    Package("zsh", REPO_ROOT),
]

ZSH_PLUGINS_DEST = Path(".local/share/zsh-plugins")
ZSH_PLUGINS = [
    (
        "zsh-autosuggestions",
        "https://github.com/zsh-users/zsh-autosuggestions",
        "v0.7.1",
    ),
    (
        "zsh-syntax-highlighting",
        "https://github.com/zsh-users/zsh-syntax-highlighting",
        "0.8.0",
    ),
]


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Check, apply, or update the dotfiles relevant to this host."
    )
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument(
        "--check",
        dest="apply",
        action="store_false",
        help="Preview stow changes without modifying the target (default).",
    )
    mode.add_argument(
        "--apply",
        "--update",
        dest="apply",
        action="store_true",
        help="Apply the selected packages with GNU Stow.",
    )
    parser.set_defaults(apply=False)
    parser.add_argument(
        "--target",
        default=str(Path.home()),
        help="Target directory for GNU Stow. Default: %(default)s",
    )
    parser.add_argument(
        "--verbose",
        action="store_true",
        help="Print the exact stow commands before running them.",
    )
    return parser.parse_args()


def run_stow(package: Package, target: str, apply: bool, verbose: bool) -> int:
    command = ["stow", "-d", str(package.stow_dir), "-t", target]
    command.append("-v" if apply else "-nv")
    if package.no_folding:
        command.append("--no-folding")
    command.append(package.name)

    if verbose:
        print("+", " ".join(command))

    result = subprocess.run(command, cwd=REPO_ROOT, check=False)
    return result.returncode


def run_git(command: list[str], verbose: bool) -> subprocess.CompletedProcess[str]:
    if verbose:
        print("+", " ".join(command))

    return subprocess.run(
        command,
        cwd=REPO_ROOT,
        check=False,
        text=True,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
    )


def clone_or_update_plugin(
    name: str,
    url: str,
    ref: str,
    dest: Path,
    verbose: bool,
) -> int:
    if not dest.exists():
        result = run_git(["git", "clone", "--quiet", url, str(dest)], verbose)
        if result.returncode != 0:
            print(f"Failed to clone {name}: {result.stderr}", file=sys.stderr)
            return result.returncode

    fetch = run_git(
        ["git", "-C", str(dest), "fetch", "--quiet", "--tags", "origin"],
        verbose,
    )
    if fetch.returncode != 0:
        print(f"Failed to fetch {name}: {fetch.stderr}", file=sys.stderr)
        return fetch.returncode

    checkout = run_git(["git", "-C", str(dest), "checkout", "--quiet", ref], verbose)
    if checkout.returncode != 0:
        print(f"Failed to pin {name} to {ref}: {checkout.stderr}", file=sys.stderr)
        return checkout.returncode

    print(f"PINNED: {name} @ {ref}")
    return 0


def run_zsh_plugins(target: str, apply: bool, verbose: bool) -> int:
    plugins_dir = Path(target) / ZSH_PLUGINS_DEST

    print("\n[zsh-plugins]")
    if not apply:
        for name, _url, ref in ZSH_PLUGINS:
            print(f"Would pin {name} @ {ref}")
        return 0

    plugins_dir.mkdir(parents=True, exist_ok=True)

    failures = 0
    for name, url, ref in ZSH_PLUGINS:
        failures += clone_or_update_plugin(name, url, ref, plugins_dir / name, verbose)
    return failures


def main() -> int:
    args = parse_args()
    apply = args.apply
    target = os.path.abspath(os.path.expanduser(args.target))
    Path(target).mkdir(parents=True, exist_ok=True)
    action = "Applying" if apply else "Checking"
    print(f"{action} packages into {target}", flush=True)

    failures = 0
    for package in PACKAGES:
        print(f"\n[{package.name}]", flush=True)
        failures += run_stow(package, target, apply, args.verbose)

    failures += run_zsh_plugins(target, apply, args.verbose)

    if failures:
        print(f"\nCompleted with {failures} failed check(s).", file=sys.stderr)
        return 1

    print("\nAll selected packages completed successfully.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
