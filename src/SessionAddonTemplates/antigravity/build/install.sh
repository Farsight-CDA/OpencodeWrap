#!/usr/bin/env bash
set -euo pipefail

release_url=https://storage.googleapis.com/antigravity-public/antigravity-cli/1.6.1-5833254750781440
case "$(uname -m)" in
    x86_64)
        archive=linux-x64/cli_linux_x64.tar.gz
        checksum=30b9f46b8d3574f6b264ea4599d98ef026e32b46e0bcb1605221d8e2796968adf7ab5e5fafefde73719bca5fc3cc481fdc2716061d0463c76961533e3ebcf2c0
        ;;
    aarch64)
        archive=linux-arm/cli_linux_arm64.tar.gz
        checksum=285b61051acd1d6ff45caf837e7ec8c967fd19ebaae3f9f497f1e1518d90c7eed0cff59a5d210d59f52488655868e405f4fef4cd3d9c9908cd7288edf75cd474
        ;;
    *)
        printf 'Antigravity CLI does not support architecture %s.\n' "$(uname -m)" >&2
        exit 1
        ;;
esac

staging="$(mktemp -d)"
trap 'rm -rf -- "$staging"' EXIT
curl --fail --silent --show-error --location --retry 3 --proto '=https' \
    "$release_url/$archive" -o "$staging/agy.tar.gz"
printf '%s  %s\n' "$checksum" "$staging/agy.tar.gz" | sha512sum --check
tar -xzf "$staging/agy.tar.gz" -C "$staging" antigravity
install -D -m 0755 "$staging/antigravity" /opt/ocw/antigravity/agy
install -D -m 0644 share-skills.mjs /opt/ocw/antigravity/share-skills.mjs
install -D -m 0755 agy-launcher.sh /usr/local/bin/agy
