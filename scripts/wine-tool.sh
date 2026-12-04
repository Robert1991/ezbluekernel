#!/usr/bin/env bash
set -euo pipefail

args=()
for arg in "$@"; do
    case "$arg" in
        /*) args+=("Z:$arg") ;;
        -I/*|-L/*) args+=("${arg:0:2}Z:${arg:2}") ;;
        *) args+=("$arg") ;;
    esac
done

exec wine "$DEVKITARM/bin/${0##*/}.exe" "${args[@]}"
