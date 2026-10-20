#!/usr/bin/env bash

msg2() {
    if [[ -z ${NO_COLOR:-} ]] && { [[ -t 1 ]] || [[ ${FORCE_COLOR:-} == 1 ]]; }; then
        printf '\033[1;34m  ->\033[0m \033[1m%s\033[0m\n' "$*"
    else
        printf '  -> %s\n' "$*"
    fi
}
