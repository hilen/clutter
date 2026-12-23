#!/usr/bin/env bash
set -eu
version=$1
case "$(uname -m)" in
    x86_64) arch=x64; deb=amd64 ;;
    aarch64) arch=aarch64; deb=arm64 ;;
    *) echo "Unsupported processor" >&2; exit 1 ;;
esac
if readelf -l target/clutter | grep -q '/nix/store/'; then
    echo "Build the release in a portable Linux environment" >&2
    exit 1
fi
stage=$(mktemp -d "$PWD/target/linux-stage.XXXXXXXX")
trap 'rm -rf "$stage"' EXIT
base="clutter-$version-linux-$arch"
mkdir -p dist
install -Dm755 target/clutter "$stage/pkg/usr/bin/clutter"
install -Dm644 assets/icon.png "$stage/pkg/usr/share/icons/hicolor/512x512/apps/clutter.png"
install -Dm644 release/clutter.desktop "$stage/pkg/usr/share/applications/clutter.desktop"
mkdir -p "$stage/pkg/DEBIAN"
cat > "$stage/pkg/DEBIAN/control" <<CONTROL
Package: clutter
Version: $version
Architecture: $deb
Maintainer: Vladas Zakrevskis <146100@gmail.com>
Description: Interactive disk usage map
Depends: libc6 (>= 2.41), libatomic1, libgcc-s1, libcairo2, libvulkan1, libxkbcommon0, libwayland-client0 | libx11-6
CONTROL
dpkg-deb --root-owner-group --build "$stage/pkg" "dist/$base.deb"
OUTPUT="$PWD/dist/$base.AppImage" linuxdeploy --appdir "$stage/AppDir" -e "$stage/pkg/usr/bin/clutter" -d release/clutter.desktop -i "$stage/pkg/usr/share/icons/hicolor/512x512/apps/clutter.png" --output appimage
test -s "dist/$base.AppImage"
install -m755 target/clutter "dist/clutter-$version-linux-$(uname -m)"
