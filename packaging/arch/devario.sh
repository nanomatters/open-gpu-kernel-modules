# Appended to the shared PKGBUILD by install.sh for Devario's Vulkan beta packages.
pkgbase=nvidia-util-beta
pkgname=('nvidia-util-beta' 'opencl-nvidia-beta' 'nvidia-open-dkms-beta'
         'lib32-opencl-nvidia-beta')
# Devario ships the upstream beta as release 1. Keep local revisions above it.
pkgrel=${pkgrel/#0./1.}
license=('LicenseRef-NVIDIA-Driver-License-Agreement')
makedepends=('git' 'binutils' 'libarchive' 'patch')
_build_host=devario

package_nvidia-util-beta() {
    pkgdesc="NVIDIA driver utilities (beta)"
    depends=('libglvnd' 'egl-wayland>=1.1.9' 'egl-wayland2' 'egl-gbm' 'egl-x11'
             'libx11' 'libxext' 'wayland' 'lib32-zlib' 'lib32-gcc-libs' 'lib32-libglvnd')
    optdepends=('nvidia-settings: configuration tool'
                'xorg-server: Xorg support'
                'xorg-server-devel: nvidia-xconfig'
                'opencl-nvidia-beta: OpenCL support'
                'lib32-opencl-nvidia-beta: 32-bit OpenCL support'
                'nvidia-open-dkms-beta: kernel modules for this driver')
    conflicts=('nvidia-utils' 'nvidia-libgl' 'lib32-nvidia-utils' 'lib32-nvidia-libgl' 'nvidia-util-test')
    provides=("nvidia-utils=$pkgver" 'vulkan-driver' 'opengl-driver' 'nvidia-libgl'
              "lib32-nvidia-utils=$pkgver" 'lib32-vulkan-driver' 'lib32-opengl-driver' 'lib32-nvidia-libgl')
    replaces=('nvidia-libgl' 'lib32-nvidia-utils' 'lib32-nvidia-libgl' 'nvidia-util-test')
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

package_nvidia-open-dkms-beta() {
    pkgdesc="NVIDIA open kernel module sources with vblank timing fixes (beta)"
    license=('MIT AND GPL-2.0-only')
    depends=('dkms' "nvidia-util-beta=$pkgver")
    optdepends=('linux-headers: matching headers for each target kernel')
    provides=("nvidia-open-dkms=$pkgver" 'nvidia-open' 'NVIDIA-MODULE' 'nvidia-dkms')
    conflicts=('nvidia-open' 'nvidia-open-dkms' 'nvidia-dkms' 'NVIDIA-MODULE' 'nvidia-open-dkms-test')
    replaces=('nvidia-dkms' 'nvidia-open-dkms-test')

    _install_nvidia_open_dkms
    install -Dm644 "$startdir/../../README.md" -t "$pkgdir/usr/src/nvidia-$pkgver"
}

package_opencl-nvidia-beta() {
    pkgdesc="OpenCL implementation for NVIDIA (beta)"
    depends=('zlib')
    optdepends=('opencl-headers: headers necessary for OpenCL development')
    provides=("opencl-nvidia=$pkgver" 'opencl-driver')
    conflicts=('opencl-nvidia' 'opencl-nvidia-test')
    replaces=('opencl-nvidia-test')
    _install_opencl_nvidia
}

package_lib32-opencl-nvidia-beta() {
    pkgdesc="OpenCL implementation for NVIDIA (32-bit beta)"
    depends=('lib32-zlib' 'lib32-gcc-libs')
    optdepends=('opencl-headers: headers necessary for OpenCL development')
    provides=("lib32-opencl-nvidia=$pkgver" 'lib32-opencl-driver')
    conflicts=('lib32-opencl-nvidia' 'lib32-opencl-nvidia-test')
    replaces=('lib32-opencl-nvidia-test')
    _install_lib32_opencl_nvidia
}
