#!/usr/bin/env bash
set -euo pipefail

if (( $# != 1 )); then
    echo "Usage: $0 /path/to/devkitARM-r53-1-any.pkg.tar.xz" >&2
    exit 2
fi

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
toolchain="$root/.toolchain-r53"
if [[ -f "$toolchain/.ready" ]]; then
    echo "Toolchain already installed at $toolchain"
    exit 0
fi
if [[ -e "$toolchain" || -L "$toolchain" ]]; then
    echo "Move the existing $toolchain aside before bootstrapping." >&2
    exit 1
fi

checksum=61190560711e773e517afa019a7ba4333fd74162dab70819431af4d7f87ab35f
printf '%s\n' "$checksum  $1" | sha256sum --check --status || {
    echo "Archive is unreadable or has the wrong SHA-256: $1" >&2
    exit 1
}

echo "Verified the devkitARM r53 archive checksum."

image=devkitpro/devkitarm@sha256:1acab59884288115af0e70782a9b69017a8cc6bad69542b24e8652233f215c56
if ! docker image inspect "$image" >/dev/null 2>&1; then
    echo "Pulling the pinned Docker image: $image"
    if ! docker pull "$image"; then
        echo "Could not pull the image. Check Docker access and connectivity to Docker Hub." >&2
        exit 1
    fi
fi

staging=$(mktemp -d "$root/.toolchain-r53.tmp.XXXXXXXX")
trap 'rm -rf -- "$staging"' EXIT
tar -xJf "$1" -C "$staging" --no-same-owner opt/devkitpro
echo "Extracted the devkitARM r53 toolchain."

devkitpro="$staging/opt/devkitpro"
docker run --rm --pull=never --network none --workdir /opt/devkitpro \
    --entrypoint /bin/bash "$image" -ec '
        tar cf - libgba devkitARM/{base_tools,base_rules,gba_rules} \
            devkitARM/arm-none-eabi/lib/gba* devkitARM/arm-none-eabi/lib/thumb/gba* \
            tools/bin/gbafix
    ' | tar xf - -C "$devkitpro" --no-same-owner
echo "Installed the GBA libraries and build tools."

for tool in gcc g++ as ar gcc-ar objcopy; do
    ln -s "$root/scripts/wine-tool.sh" "$devkitpro/devkitARM/bin/arm-none-eabi-$tool"
done
echo "Set up the Wine wrappers."

touch "$staging/.ready"
if ! mv -Tn -- "$staging" "$toolchain" || [[ -d "$staging" ]]; then
    echo "Toolchain destination appeared during setup: $toolchain" >&2
    exit 1
fi

echo "Bootstrap complete. Toolchain installed at $toolchain"
