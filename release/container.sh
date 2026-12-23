#!/usr/bin/env bash
set -euo pipefail
version=$1
arch=$(docker info --format '{{.Architecture}}')
case "$arch" in
    x86_64|aarch64) ;;
    *) echo "Unsupported Docker architecture: $arch" >&2; exit 1 ;;
esac
compiler=${HILEN_ROOT:-../../hilen}
graphics=${LINUX_GRAPHICS:-$compiler/target/graphics-linux-$arch}
mkdir -p target
work=$(mktemp -d "$PWD/target/package.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
mkdir -p "$work"/{app,updater,hilen,graphics,tools}
cp *.hl Makefile hilen.toml hilen.lock "$work/app/"
cp -R assets "$work/app/"
mkdir "$work/app/release"
cp release/linux.sh release/clutter.desktop "$work/app/release/"
cp ../../libs/updater/*.hl ../../libs/updater/hilen.toml ../../libs/updater/hilen.lock "$work/updater/"
cp "$graphics"/libhilen_*.a "$graphics"/*-LICENSE.txt "$work/graphics/"
(cd "$compiler"; COPYFILE_DISABLE=1 tar --exclude=target --exclude=.git -cf - Makefile bootstrap compiler driver std libraries tests/sources/*/packages.mk) | tar -xf - -C "$work/hilen"
tools="$PWD/target/linux-tools/$arch"
mkdir -p "$tools"
for name in linuxdeploy linuxdeploy-plugin-appimage; do
    file="$name-$arch.AppImage"
    if [ ! -f "$tools/$file" ]; then
        gh release download continuous -R "linuxdeploy/$name" -p "$file" -D "$tools"
    fi
    grep "  $file$" release/tools.sha256 | (cd "$tools"; shasum -a 256 -c -)
    cp "$tools/$file" "$work/tools/$name"
done
docker buildx build --progress plain --build-arg VERSION="$version" --output type=local,dest=dist -f release/Dockerfile "$work"
