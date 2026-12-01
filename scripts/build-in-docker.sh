#!/bin/sh
# usage: build-in-docker.sh <out-dir>   (repo root as working directory)
set -eu
out=$(mkdir -p "$1" && readlink -f "$1")
docker run --rm -v "$PWD":/src:ro -v "$out":/out ubuntu:24.04 \
    sh -c 'cp -r /src /work && /work/scripts/build-deb.sh /work/patches /out'
