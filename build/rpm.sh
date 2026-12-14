#!/bin/bash
# Usage (in the build container, through ./grampus rpm): build/rpm.sh <dolphin version> <build number> <target>
# Builds the grampus package from Fedora's dolphin source package: its tarball, its
# BuildRequires and its patches, then patches/series. The release names the Qt it is built
# with (18.qt612.fc45), since it installs only with that Qt.
set -euo pipefail
version=$1
build=$2
target=$3
top=/grampus/work/rpmbuild/$target
sources=$top/SOURCES
mkdir -p "$sources"
cd "$top"

# The source package from the target's repositories, or from Koji once a newer Dolphin has
# replaced it there.
if ! dnf download -q --source $(cat /etc/grampus-repos) "dolphin-$version"; then
    koji=https://kojipkgs.fedoraproject.org/packages/dolphin/$version
    dist=fc$(rpm -E %fedora)
    release=$(curl -fsS "$koji/" | grep -o "href=\"[0-9.]*\.$dist/\"" | cut -d'"' -f2 | tr -d / | sort -V | tail -1)
    curl -fsSO "$koji/$release/src/dolphin-$version-$release.src.rpm"
fi
rpm2cpio dolphin-"$version"-*.src.rpm | (cd "$sources" && cpio -idmu --quiet)
cp /grampus/build/io.github.zakius.grampus.metainfo.xml /grampus/build/io.github.zakius.grampus.svg "$sources/"

# Fedora's BuildRequires and patches, leaving out those inside %if blocks (tests).
fedora=$(awk '/^%if/ { depth++ } /^%endif/ { depth-- } depth == 0 && /^(BuildRequires|Patch[0-9]*):/' "$sources/dolphin.spec")
grampus=
while read -r patch; do
    case $patch in '#'* | '') continue ;; esac
    cp "/grampus/patches/$patch" "$sources/grampus-$patch"
    grampus="$grampus"$'\n'"Patch: grampus-$patch"
done < /grampus/patches/series

awk -v fedora="$fedora" -v grampus="$grampus" '
    $0 == "@FEDORA@" { print fedora; next }
    $0 == "@GRAMPUS@" { print substr(grampus, 2); next }
    { print }
' /grampus/build/grampus.spec > grampus.spec

# 6.12.1 -> 612
qt=$(rpm -q --qf '%{version}' qt6-qtbase-devel | cut -d. -f1-2 | tr -d .)
rpmbuild -bb --define "_topdir $top" --define "dolphin_version $version" \
    --define "grampus_build $build" --define "qt $qt" grampus.spec
cp RPMS/*/*.rpm "/grampus/work/rpms/$target/"
