#!/usr/bin/env bash
source "$(dirname -- "${BASH_SOURCE[0]}")/common.sh"

set -o pipefail

jobs=${AUR_PULL_JOBS:-2}
if [[ ! $jobs =~ ^[1-9][0-9]*$ ]]; then
    printf 'AUR_PULL_JOBS must be a positive integer, got: %s\n' "$jobs" >&2
    exit 2
fi

msg2 "pulling update for all remote repos (jobs: $jobs)..."

pull_one() {
    local package=$1
    local dir="repos/$package"
    local output

    if ! output=$(git -C "$dir" checkout master 2>&1); then
        printf '%s\n' "$output" >&2
        msg2 "'$package' failed (could not checkout master)."
        return 1
    fi

    if ! git -C "$dir" -c color.ui=always pull --ff-only origin master; then
        msg2 "'$package' failed (pull failed)."
        return 1
    fi
    msg2 "'$package' done."
}
export -f msg2 pull_one

if ! find repos -mindepth 1 -maxdepth 1 -type d -printf '%f\0' |
    FORCE_COLOR=1 parallel -0 -P "$jobs" pull_one; then
    msg2 "one or more repositories failed to update"
    exit 1
fi

msg2 "all repositories updated."
