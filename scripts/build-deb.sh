#!/bin/sh
# Build Ubuntu's remmina source package with our patches applied.
# Runs inside an ubuntu:24.04 container (as root), see scripts/build-in-docker.sh.
#
# usage: build-deb.sh <patch-dir> <out-dir>
set -eu

patches=$(readlink -f "$1")
out=$(readlink -f "$2")
mkdir -p "$out"

export DEBIAN_FRONTEND=noninteractive
export DEBFULLNAME="remmina-clipboard-fix"
export DEBEMAIL="noreply@users.noreply.github.com"

# enable deb-src for the stock Ubuntu archive (deb822 format on 24.04)
sed -i 's/^Types: deb$/Types: deb deb-src/' /etc/apt/sources.list.d/ubuntu.sources
apt-get update -qq
apt-get install -y -qq --no-install-recommends build-essential devscripts dpkg-dev quilt ca-certificates

work=$(mktemp -d)
cd "$work"
apt-get source --only-source remmina
cd remmina-*/

base=$(dpkg-parsechangelog -S Version)
echo "Ubuntu source version: $base"

mkdir -p debian/patches
for p in "$patches"/*.patch; do
    name=$(basename "$p")
    cp "$p" "debian/patches/$name"
    echo "$name" >> debian/patches/series
done
# fail early and loudly if a patch no longer applies
quilt --quiltrc /dev/null push -a

dch --force-bad-version --newversion "${base}+clipboardfix1" --distribution noble \
    "Also offer image/png for DIB clipboard images (Teams for Linux, Electron, browsers)."

apt-get build-dep -y -qq .
dpkg-buildpackage -b -uc -us -j"$(nproc)"

cp "$work"/*.deb "$out"/
ls -l "$out"
