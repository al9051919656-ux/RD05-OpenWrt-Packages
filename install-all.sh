#!/bin/sh
set -eu

BASE_URL="https://raw.githubusercontent.com/al9051919656-ux/RD05-OpenWrt-Packages/main"
WORKDIR="/tmp/rd05-openwrt-packages"
EXPECTED_ARCH="mipsel_24kc"
EXPECTED_KERNEL="6.6.114"
EXPECTED_KERNEL_ABI="6.6.114~655b45e08d2b8e0a6ef18fdd2c9c495a-r1"

PACKAGES="
amneziawg-tools_3.1.20260812-r1_mipsel_24kc.ipk
kmod-amneziawg_6.6.114.3.1.20260906-r1_mipsel_24kc.ipk
kmod-crypto-lib-chacha20poly1305_6.6.114-r1_mipsel_24kc.ipk
kmod-crypto-lib-chacha20_6.6.114-r1_mipsel_24kc.ipk
kmod-crypto-lib-curve25519_6.6.114-r1_mipsel_24kc.ipk
kmod-crypto-lib-poly1305_6.6.114-r1_mipsel_24kc.ipk
kmod-nf-tproxy_6.6.114-r1_mipsel_24kc.ipk
kmod-nfnetlink-queue_6.6.114-r1_mipsel_24kc.ipk
kmod-nft-queue_6.6.114-r1_mipsel_24kc.ipk
kmod-nft-tproxy_6.6.114-r1_mipsel_24kc.ipk
kmod-tun_6.6.114-r1_mipsel_24kc.ipk
kmod-udptunnel4_6.6.114-r1_mipsel_24kc.ipk
kmod-udptunnel6_6.6.114-r1_mipsel_24kc.ipk
kmod-wireguard_6.6.114-r1_mipsel_24kc.ipk
luci-proto-amneziawg_3.1.0-r1_all.ipk
"

if [ "$(id -u)" != "0" ]; then
    echo "ERROR: run this script as root."
    exit 1
fi

if ! command -v opkg >/dev/null 2>&1; then
    echo "ERROR: opkg was not found. This installer is for the RD05 OpenWrt opkg build."
    exit 1
fi

if ! opkg print-architecture | awk '{print $2}' | grep -qx "$EXPECTED_ARCH"; then
    echo "ERROR: this device does not advertise $EXPECTED_ARCH."
    opkg print-architecture
    exit 1
fi

RUNNING_KERNEL="$(uname -r)"
case "$RUNNING_KERNEL" in
    "$EXPECTED_KERNEL"*) ;;
    *)
        echo "ERROR: running kernel is $RUNNING_KERNEL; packages require $EXPECTED_KERNEL."
        exit 1
        ;;
esac

if ! opkg status kernel 2>/dev/null | grep -Fq "Version: $EXPECTED_KERNEL_ABI"; then
    echo "ERROR: installed kernel package ABI does not match:"
    echo "  required: $EXPECTED_KERNEL_ABI"
    opkg status kernel 2>/dev/null | grep -E '^(Package|Version):' || true
    exit 1
fi

command -v wget >/dev/null 2>&1 || {
    echo "ERROR: wget is required."
    exit 1
}

mkdir -p "$WORKDIR"
cd "$WORKDIR"

echo "Downloading all 15 packages..."
for package in $PACKAGES; do
    if [ ! -s "$package" ]; then
        wget -q -O "$package" "$BASE_URL/$package" || {
            echo "ERROR: download failed: $package"
            exit 1
        }
    fi
done

echo "Checking downloaded package files..."
for package in $PACKAGES; do
    [ -s "$package" ] || {
        echo "ERROR: missing package: $package"
        exit 1
    }
done

echo "Installing all 15 packages (including kmod-wireguard)..."
set --
for package in $PACKAGES; do
    set -- "$@" "./$package"
done
opkg install "$@"

echo "Installation command completed."
echo "Installed package status:"
opkg list-installed | grep -E '^(amneziawg-tools|kmod-amneziawg|kmod-crypto-lib-chacha20poly1305|kmod-crypto-lib-chacha20|kmod-crypto-lib-curve25519|kmod-crypto-lib-poly1305|kmod-nf-tproxy|kmod-nfnetlink-queue|kmod-nft-queue|kmod-nft-tproxy|kmod-tun|kmod-udptunnel4|kmod-udptunnel6|kmod-wireguard|luci-proto-amneziawg) ' || true
