#!/usr/bin/env bash
set -euo pipefail

version=26.10.0-beta.2
fedora_version="$(rpm -E '%fedora')"
arch="$(rpm -E '%{_arch}')"

case "$fedora_version/$arch" in
44/x86_64 | 45/x86_64) ;;
*)
  printf 'Swayward %s has no release RPM for Fedora %s (%s).\n' "$version" "$fedora_version" "$arch" >&2
  exit 1
  ;;
esac

release_url="https://github.com/swayward-wm/swayward/releases/download/swayward-v${version}"
rpm-ostree install --idempotent "${release_url}/swayward-${version}-fedora${fedora_version}-${arch}.rpm"
