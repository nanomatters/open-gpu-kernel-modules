# Appended by install.sh to combine both library architectures on Devario.
pkgname=('nvidia-utils' 'opencl-nvidia' 'lib32-opencl-nvidia' 'nvidia-open-dkms')
license=('LicenseRef-NVIDIA-Driver-License-Agreement')
makedepends=('git' 'binutils' 'libarchive' 'patch')
_build_host=devario

package_nvidia-utils() {
    pkgdesc="NVIDIA driver utilities"
    depends=('libglvnd' 'egl-wayland>=1.1.9' 'egl-wayland2' 'egl-gbm' 'egl-x11'
             'libx11' 'libxext' 'wayland' 'lib32-zlib' 'lib32-gcc-libs' 'lib32-libglvnd')
    optdepends=('nvidia-settings: configuration tool'
                'xorg-server: Xorg support'
                'xorg-server-devel: nvidia-xconfig'
                'opencl-nvidia: OpenCL support'
                'lib32-opencl-nvidia: 32-bit OpenCL support')
    conflicts=('nvidia-libgl' 'lib32-nvidia-utils' 'lib32-nvidia-libgl')
    provides=('vulkan-driver' 'opengl-driver' 'nvidia-libgl'
              "lib32-nvidia-utils=$pkgver" 'lib32-vulkan-driver' 'lib32-opengl-driver' 'lib32-nvidia-libgl')
    replaces=('nvidia-libgl' 'lib32-nvidia-utils' 'lib32-nvidia-libgl')
    install=nvidia-utils.install

    _install_nvidia_utils
    _install_lib32_nvidia_utils
    install -Dm755 "$_pkg/libnvidia-wayland-client.so.$pkgver" -t "$pkgdir/usr/lib"
    install -Dm644 "$_pkg/supported-gpus/supported-gpus.json" -t "$pkgdir/usr/share/doc/nvidia"
    create_links

    # Keep Devario's suspend and video memory defaults.
    printf '%s\n' 'options nvidia NVreg_UseKernelSuspendNotifiers=1' \
                  'options nvidia NVreg_TemporaryFilePath=/var/tmp' >> "$pkgdir/usr/lib/modprobe.d/nvidia-utils.conf"
}

package_nvidia-open-dkms() {
    pkgdesc="NVIDIA open kernel module sources with vblank timing fixes"
    license=('MIT AND GPL-2.0-only')
    depends=('dkms' "nvidia-utils=$pkgver")
    optdepends=('linux-headers: matching headers for each target kernel')
    provides=('nvidia-open' 'NVIDIA-MODULE' 'nvidia-dkms')
    conflicts=('nvidia-open' 'NVIDIA-MODULE')
    replaces=('nvidia-dkms')

    _install_nvidia_open_dkms
    install -Dm644 "$startdir/../../README.md" -t "$pkgdir/usr/src/nvidia-$pkgver"
}
