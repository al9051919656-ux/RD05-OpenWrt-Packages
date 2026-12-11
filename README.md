# RD05 OpenWrt Packages

Prebuilt IPK packages for Xiaomi RD05:
- Architecture: `mipsel_24kc`
- Kernel: `6.6.114`
- Required kernel package ABI: `6.6.114~655b45e08d2b8e0a6ef18fdd2c9c495a-r1`

## Package set

This repository contains all 15 IPK files in its root directory. The package set is tracked by `SHA256SUMS`; the checksums correspond to the current package archive supplied for this release.

The set includes AmneziaWG tools, the AmneziaWG kernel module, crypto and networking dependencies, LuCI protocol support, and the additional WireGuard kernel module package.

## Installation

Run the installer as root on the matching RD05 OpenWrt build:

```sh
wget -O /tmp/install-all.sh https://raw.githubusercontent.com/al9051919656-ux/RD05-OpenWrt-Packages/main/install-all.sh
sh /tmp/install-all.sh
```

The installer checks architecture, running kernel version, and installed kernel package ABI before installing. Do not install these kernel modules on a different kernel ABI.
