#!/bin/bash
# Usage (in the deb build container, through ./grampus deb): build/deb.sh <dolphin version> <build number>
# Builds the grampus .deb from the dolphin tarball that ./grampus rpm takes from Fedora's
# source package, with patches/series. Like the rpm, it holds only grampus's own files and
# uses Dolphin's libdolphinvcs from the distribution.
set -euo pipefail
version=$1
build=$2
work=/grampus/work/deb
# dpkg-shlibdeps takes libraries under debian/<package> as the package's own.
root=$work/debian/grampus
rm -rf "$work"
mkdir -p "$work" /grampus/work/debs
cd "$work"
tar xf "/grampus/work/rpmbuild/SOURCES/dolphin-$version.tar.xz"
cd "dolphin-$version"
while read -r patch; do
    case $patch in '#'* | '') continue ;; esac
    patch -s -p1 < "/grampus/patches/$patch"
done < /grampus/patches/series

cmake -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr -DBUILD_TESTING=OFF
cmake --build build
DESTDIR=$root cmake --install build > /dev/null

# Keep only grampus's own files; the rest of the build is Dolphin's.
cd "$root"
find . \( -type f -o -type l \) ! -path ./usr/bin/grampus ! -path './usr/lib/*/libgrampusprivate.so.*' \
    ! -path ./usr/share/applications/io.github.zakius.grampus.desktop -delete
find . -mindepth 1 -type d -empty -delete
strip --strip-unneeded usr/bin/grampus usr/lib/*/libgrampusprivate.so.*.*
mkdir -p usr/share/doc/grampus
cat > usr/share/doc/grampus/copyright <<COPYRIGHT
grampus is Dolphin with patches from https://github.com/zakius/grampus.
Dolphin and the patches are licensed under the GNU General Public License, version 2 or
later. On Debian systems, the license is in /usr/share/common-licenses/GPL-2.
COPYRIGHT

cd "$work"
printf 'Source: grampus\n\nPackage: grampus\nArchitecture: any\n' > debian/control
depends=$(dpkg-shlibdeps -O debian/grampus/usr/bin/grampus debian/grampus/usr/lib/*/libgrampusprivate.so.*.* | sed 's/^shlibs:Depends=//')
mkdir -p "$root/DEBIAN"
cat > "$root/DEBIAN/control" <<CONTROL
Package: grampus
Version: $version-$build
Architecture: $(dpkg --print-architecture)
Maintainer: zakius <2071503+zakius@users.noreply.github.com>
Depends: $depends
Section: utils
Priority: optional
Homepage: https://github.com/zakius/grampus
Description: KDE's Dolphin file manager with some of Windows Explorer's habits
 grampus is KDE's Dolphin file manager with patches that give it some of Windows
 Explorer's habits. It installs next to Dolphin, with its own settings.
CONTROL
dpkg-deb --root-owner-group --build "$root" "/grampus/work/debs/grampus_$version-${build}_$(dpkg --print-architecture).deb"
