# Real-Time Save (RTS) load fix for EZ-FLASH Omega Definitive Edition B (BLUE)

If your Z-FLASH Omega Definitive Edition B (BLUE) creates a Real-Time Save (RTS) but fails to load it, this
community kernel addresses that symptom. The patch moves the RTS scratch address from `0x0203FE00` to
`0x0203FE20` to fix this symptome. Creating Save States and loading them was successfully tested with this patched kernel in various games e.g. 

- Donkey Kong Country 3
- Kirby & the Amazing Mirror
- Wario 4
- Super Mario Advance 4 - Super Mario Bros. 3
- Crash Bandicoot - The Huge Adventure

This unofficial build is based on K1.02/FW3 and is intended for the blue PCB
marked **EZODE-B**. The original Omega Definitive Edition, including its Rev. B
hardware, uses its own kernel and firmware. See the [EZODE-B download page](https://www.ezflashomega.com/pages/EZ-Flash-Omega-Definitive-Edition-B-Downloads.html)
for hardware identification and [installation](#install-on-ezode-b) for the
update steps.


## Build on Linux

### Prerequisites

- Bash, GNU Make, GNU tar with xz support, and coreutils.
- Wine with support for 32-bit and 64-bit Windows tools. Keep the default
  mapping from `Z:` to the Linux filesystem root.
- Docker CLI and daemon access to extract the GBA support files from the image.
  A first-time download also needs access to Docker Hub.
- A checkout path without spaces.
- A generated `de_DE.UTF-8` locale. The build script selects it because GNU
  Make sorts source filenames by locale, which determines the link order.

Download the [devkitARM r53 Windows archive from MediaFire](https://www.mediafire.com/file/zfwncpz934eq39o/devkitARM-r53-1-any.pkg.tar.xz/file)
and keep it as a local build input. This is the third-party download location
originally used for the build. The bootstrap checks the archive against the
following SHA-256 before extracting it.

```text
61190560711e773e517afa019a7ba4333fd74162dab70819431af4d7f87ab35f
```

Run these commands from the checkout. The bootstrap pulls the pinned
`devkitpro/devkitarm` Docker image if it is missing locally.

```sh
./scripts/bootstrap-linux.sh /path/to/devkitARM-r53-1-any.pkg.tar.xz
./scripts/build-linux.sh
```

The bootstrap checks the archive and keeps the extracted tools in the ignored
`.toolchain-r53/` directory. A completed setup is reused on the next run. 

The Docker image contributes libgba (0.5.2-2), make rules, GBA startup objects,
specs, linker scripts, and Linux `gbafix`. GCC 9.1.0, binutils, and the C standard
library come from r53. The r54 GCC 10.1.0 and newer toolchains tried during
debugging produced builds with a broken NOR page.

The build script prints the compiler version, performs a clean build for
`TARGET=ezbluekernel`, and runs the vendor packer under Wine to combine
`ezbluekernel.gba` with `image.bin`. It leaves the ELF, GBA and the flashable
`ezbluekernel.bin` in the checkout root and prints the BIN checksum. 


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
