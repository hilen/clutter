#!/usr/bin/env bash
set -euo pipefail
case "$(docker info --format '{{.Architecture}}')" in
    x86_64) arch=x64; binary=x86_64 ;;
    aarch64) arch=aarch64; binary=aarch64 ;;
    *) exit 1 ;;
esac
stage=$(mktemp -d "$PWD/target/check-linux.XXXXXXXX")
trap 'rm -rf "$stage"' EXIT
base="dist/clutter-$1-linux"
cp "$base-$arch.deb" "$base-$arch.AppImage" "$base-$binary" release/check.sh "$stage/"
docker buildx build --progress plain --output type=cacheonly -f release/check-linux.Dockerfile "$stage"
