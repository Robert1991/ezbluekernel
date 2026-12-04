# EZ-FLASH Omega Definitive Edition B (BLUE) kernel

Unofficial community build based on the EZ-FLASH BLUE kernel K1.02/FW3.
Use it only on a blue PCB marked **EZODE-B**. The original Omega Definitive
Edition has its own kernel and firmware, including for its Rev. B hardware.
See the [EZODE-B download page](https://www.ezflashomega.com/pages/EZ-Flash-Omega-Definitive-Edition-B-Downloads.html).

## Build on Linux

You need Bash, GNU Make, GNU tar with xz support, coreutils, Wine capable of
running 32-bit and 64-bit Windows tools, and access to a local Docker daemon. Use a
checkout path without spaces and a generated `de_DE.UTF-8` locale. The build
script selects this locale because GNU Make sorts the source wildcards by
locale, which determines the link order. Keep the default Wine mapping of `Z:` to the
Linux filesystem root.

Provide the Windows package `devkitARM-r53-1-any.pkg.tar.xz` locally. Verify it against this SHA-256.

```text
61190560711e773e517afa019a7ba4333fd74162dab70819431af4d7f87ab35f
```

Have the image `devkitpro/devkitarm:20200528` available locally under the
repository digest below. For setups where your normal account cannot access
the Docker daemon, use a Docker context or account with access to the same
daemon. The build itself uses no Docker access after setup.

```text
devkitpro/devkitarm@sha256:1acab59884288115af0e70782a9b69017a8cc6bad69542b24e8652233f215c56
```

Run these commands from the checkout.

```sh
./scripts/bootstrap-linux.sh /path/to/devkitARM-r53-1-any.pkg.tar.xz
./scripts/build-linux.sh
```

If you already have the matching GBA support files extracted from this image,
pass the corresponding `opt/devkitpro` directory as the second argument to
`bootstrap-linux.sh`. This skips Docker and trusts your local copy of those
files.

The bootstrap checks the archive and keeps the extracted tools in the ignored
`.toolchain-r53/` directory. A completed setup is reused on the next run. The
Docker image contributes libgba (0.5.2-2), make rules, GBA startup objects,
specs, linker scripts, and Linux `gbafix`. GCC 9.1.0, binutils, and the C standard
library come from r53. The r54 GCC 10.1.0 and newer toolchains tried during
debugging produced builds with a broken NOR page.

The build script prints the compiler version, performs a clean build for
`TARGET=ezbluekernel`, and runs the vendor packer under Wine to combine
`ezbluekernel.gba` with `image.bin`. It leaves the ELF, GBA and the flashable
`ezbluekernel.bin` in the checkout root and prints the BIN checksum. The scripts
can also be invoked by absolute path from another working directory.

The Linux verification build reproduced the hardware-tested BIN and GBA byte
for byte. The expected SHA-256 for that BIN is
`ff8e99367b7533abeb6b0034222dcf438d3ab692d75df4657b9fc5bcc160b798`.
The ELF includes checkout paths in its debug information.

### devkitARM r53 sources

The official [devkitPro build scripts][r53-source] are pinned at
`736db33e06f94121969562cafe3ad8613bda43c3` (tag `devkitARM_r53`). The
local `buildscripts-devkitARM_r53.zip` matched all 34 upstream files and
their executable permissions. The scripts select GCC 9.1.0, binutils 2.32,
newlib 3.1.0 and GDB 8.2.1 for devkitARM.

For a source rebuild, follow `README.TXT` at that commit and select
devkitARM. The scripts fetch third-party sources and devkitPro support
archives separately. The historical download URLs tested for GCC, binutils,
newlib, GDB, the rules and the startup files returned HTTP 403 during
verification. A rebuild from those sources and its kernel output remain
unverified.

The SHA-256 above identifies the Windows archive used for the verified
kernel build. An upstream checksum or signature for that exact archive
has not been verified. A source rebuild must be compared against the
hardware-tested kernel checksum before treating it as equivalent.

[r53-source]: https://github.com/devkitPro/buildscripts/tree/736db33e06f94121969562cafe3ad8613bda43c3

## Build on Windows

Edit the paths in `build r53-32.bat` for your devkitARM r53 setup and build with
`TARGET=ezbluekernel` (or use a checkout folder named `ezbluekernel`). Once
`ezbluekernel.gba` exists, run `Link_kernel_image.exe` in the checkout root to
generate `ezbluekernel.bin`.

## Install on EZODE-B

1. Confirm the cartridge is marked **EZODE-B**. Back up the entire microSD,
   especially `SAVER/` and `RTS/`, and keep a copy of the official
   EZODE-B K1.02/FW3 package.
2. Copy `ezbluekernel.bin` to the root of the microSD and eject it safely.
   Insert the card and cartridge with the console off.
3. Hold the **R** shoulder button while powering on. Keep power connected
   until the on-screen update is complete. Check the kernel and firmware
   versions in the menu afterward.

## Hardware test status

On one EZODE-B setup, the r53 build showed the NOR page working and Wario Land 4
worked. Super Mario Advance 4 loaded an RTS after moving `spend_0x80` from
`0x0203FE00` to `0x0203FE20`. One Wario Land 4 RTS dump still contained
`ILE.` at file offset `0x61408`. Its cause is unresolved, and compatibility
across other games and old save states has not been established.

## Licensing

The top-level [LICENSE](LICENSE) is Apache 2.0. Bundled components can have
their own terms, including [miniLZO](emusrc/src/minilzo.107/COPYING). The r53
archive identifies its license as `various` and is a local input. The GBA
support files include the libgba and Maxmod license notices under
`.toolchain-r53/opt/devkitpro/libgba/`. The original
vendor tree already contains `image.bin` and `Link_kernel_image.exe`.
Separate licensing information for these binaries was not identified in the
tree. Review the terms for all bundled components and vendor binaries before
redistributing the toolchain or an assembled update image.
