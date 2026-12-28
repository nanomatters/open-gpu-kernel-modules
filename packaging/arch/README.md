# Arch Linux and CachyOS packages

On x86_64, enable the multilib repository and install `base-devel`, `git`
and the headers for each kernel you use. Close GPU applications before
changing drivers. From the repository root, run this as your regular user
in Fish or Bash.

```sh
./install.sh
```

The installer uses the kernel sources in this checkout. It downloads
the matching NVIDIA installer once into `sources/` and verifies its
checksum. One `makepkg` run builds `nvidia-open-dkms`, `nvidia-utils`,
`opencl-nvidia`, `lib32-nvidia-utils` and `lib32-opencl-nvidia`.

Pacman asks for confirmation before installing the five packages together.
Switching from the Vulkan beta to the older production release shows
downgrades. Check that DKMS built the modules for your kernel before
rebooting.

To build the packages in `packages/` without installing anything, run
`./install.sh --build-only`. You can reuse a previous download by putting
the matching `NVIDIA-Linux-x86_64-<version>.run` in `sources/`.

## Check display timing

The installer leaves your module options unchanged. To enable the timing
path, use this line in a modprobe configuration file such as
`/etc/modprobe.d/nvidia-vblank.conf`.

```conf
options nvidia-drm vblank=1
```

If the NVIDIA modules load from the initramfs, regenerate it after changing
the option. Reboot, then verify the driver version and look for `Y` on
the second line.

```sh
cat /sys/module/nvidia/version
cat /sys/module/nvidia_drm/parameters/vblank
```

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
