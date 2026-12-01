#!/bin/sh
# Build a signed apt repository (suite "stable", component "main", amd64) from a
# directory of .deb files. Plain static files for GitHub Pages.
#
# usage: build-apt-repo.sh <deb-dir> <out-dir> <gpg-key-id>
set -eu

debs=$1
out=$2
key=$3
suite=dists/stable

rm -rf "$out"
mkdir -p "$out/pool/main"
cp "$debs"/*.deb "$out/pool/main/"
cd "$out"

d=$suite/main/binary-amd64
mkdir -p "$d"
apt-ftparchive packages pool/main > "$d/Packages"
gzip -9nk "$d/Packages"

apt-ftparchive \
    -o APT::FTPArchive::Release::Origin=remmina-clipboard-fix \
    -o APT::FTPArchive::Release::Label=remmina-clipboard-fix \
    -o APT::FTPArchive::Release::Suite=stable \
    -o APT::FTPArchive::Release::Codename=stable \
    -o APT::FTPArchive::Release::Architectures=amd64 \
    -o APT::FTPArchive::Release::Components=main \
    -o APT::FTPArchive::Release::Description="Ubuntu remmina with an image/png clipboard patch" \
    release $suite > $suite/Release

gpg --batch --yes --local-user "$key" --clearsign -o $suite/InRelease $suite/Release
gpg --batch --yes --local-user "$key" --detach-sign --armor -o $suite/Release.gpg $suite/Release
