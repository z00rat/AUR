#!/usr/bin/env bash
set -euo pipefail

if (( $# > 1 )) || [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
    printf 'Usage: %s [AUR-USERNAME]\n' "${0##*/}"
    exit "$(( $# > 1 ? 2 : 0 ))"
fi

user=${1:-zoorat}
url='https://aur.archlinux.org/packages-meta-ext-v1.json.gz'

for command in curl gzip python3; do
    if ! command -v "$command" >/dev/null 2>&1; then
        printf 'error: required command not found: %s\n' "$command" >&2
        exit 1
    fi
done

curl -fsSL "$url" |
    gzip -dc |
    python3 -c '
import json
import sys

user = sys.argv[1]
packages = {}
for record in json.load(sys.stdin):
    if record.get("Maintainer") != user and user not in record.get("CoMaintainers", []):
        continue
    base = record.get("PackageBase")
    if base:
        packages[base] = True

for package_base in sorted(packages):
    print(package_base)

if not packages:
    print(f"No packages found for maintainer/co-maintainer {user!r}.", file=sys.stderr)
else:
    print(f"{len(packages)} package bases where {user} is maintainer or co-maintainer.", file=sys.stderr)
' "$user"
