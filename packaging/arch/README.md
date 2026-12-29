# Arch Linux, CachyOS and Devario packages

Use an x86_64 system and install the headers for each kernel you boot.

- On Arch Linux and CachyOS, enable multilib and install `base-devel` and `git`.
- On Devario, use Shelly with `git`, `binutils`, `libarchive` and `patch`.
  The regular and gaming kernels use `linux-devario-headers` and
  `linux-devario-gaming-headers`, respectively.

Close GPU applications before changing drivers. From the repository root,
run this as your regular user in Fish or Bash.

```sh
./install.sh
```

The installer uses the kernel sources in this checkout. It downloads
the matching NVIDIA installer once into `sources/` and verifies its
checksum. To build the packages in `packages/` without installing anything,
run `./install.sh --build-only`. You can reuse a previous download by putting
the matching `NVIDIA-Linux-x86_64-<version>.run` in `sources/`.

On Arch Linux and CachyOS, `makepkg` builds `nvidia-open-dkms`, `nvidia-utils`,
`opencl-nvidia`, `lib32-nvidia-utils` and `lib32-opencl-nvidia`.

On Devario, Shelly builds `nvidia-open-dkms-beta`, `nvidia-util-beta`,
`opencl-nvidia-beta` and `lib32-opencl-nvidia-beta`. Devario combines both
library architectures in `nvidia-util-beta`. Local beta builds use release
`1.N` for the checkout's `0.N` so they upgrade Devario's release `1`.

Review the package transaction before confirming. Switching driver branches
can replace packages or downgrade the driver. Before rebooting, run
`dkms status` and check that NVIDIA is installed for each kernel you use.

## Check display timing

This branch enables DRM vblank notifications by default on GPUs where
NVKMS can provide raster interrupts. The installer preserves existing
module options. To disable notifications, set the
following option in `/etc/modprobe.d/nvidia-vblank.conf`.

```conf
options nvidia-drm vblank=0
```

If the NVIDIA modules load from the initramfs, regenerate it after changing
the option. Reboot, then check the driver version and the requested setting.

```sh
cat /sys/module/nvidia/version
cat /sys/module/nvidia_drm/parameters/vblank
```

`Y` requests notifications and `N` disables them. GPUs without raster
interrupt support keep their existing flip timing. If registration fails
on an individual display, the driver releases pending vblank waits and
can retry when the display is activated again.

For an optional timing check, launch a game on an NVIDIA output and run
`sudo ./check-timing.sh` from the repository root. Switch back to the game
within five seconds. The script uses kernel dynamic debug to record five
seconds of flip and raster events, then disables the two probes. It reports
fixed and variable refresh separately. The messages remain in the kernel
log. Run this separately from performance benchmarks.

## Package sources

The recipe combines the CachyOS 64-bit and 32-bit NVIDIA packages.
It stages tracked kernel module files from the working tree, including
local edits. A clean source archive also works. The five timing fixes
are part of the driver source. The DSC and Bigscreen Beyond patches
apply only to the temporary copy used for DKMS packaging.
