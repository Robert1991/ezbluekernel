#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
if [[ "$root" == *[[:space:]]* ]]; then
    echo "The manufacturer Makefile requires a checkout path without whitespace." >&2
    exit 1
fi
if [[ ! -f "$root/.toolchain-r53/.ready" ]]; then
    echo "Run scripts/bootstrap-linux.sh with the r53 archive first." >&2
    exit 1
fi

if [[ $(LC_ALL=de_DE.UTF-8 locale charmap 2>/dev/null) != UTF-8 ]]; then
    echo "Install the de_DE.UTF-8 locale to reproduce the tested link order." >&2
    exit 1
fi
export LC_ALL=de_DE.UTF-8

export DEVKITPRO="$root/.toolchain-r53/opt/devkitpro"
export DEVKITARM="$DEVKITPRO/devkitARM"
export LIBGBA="$DEVKITPRO/libgba"
export PATH="$DEVKITARM/bin:$DEVKITPRO/tools/bin:$PATH"
WINEPATH=$(winepath -w "$DEVKITARM/bin")
export WINEPATH

cd -- "$root"
arm-none-eabi-gcc --version
make TARGET=ezbluekernel clean
rm -f -- ezbluekernel.bin
make TARGET=ezbluekernel
wine ./Link_kernel_image.exe
test -s ezbluekernel.bin
sha256sum ezbluekernel.bin
