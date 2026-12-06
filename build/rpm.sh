#!/bin/bash
# Usage (in the build container, through ./grampus rpm): build/rpm.sh <dolphin version> <build number>
# Builds the grampus package from Fedora's dolphin source package: its tarball, its
# BuildRequires and its patches, then patches/series.
set -euo pipefail
version=$1
build=$2
top=/grampus/work/rpmbuild
cd "$top"
dnf download -q --source "dolphin-$version"
rpm2cpio dolphin-"$version"-*.src.rpm | (cd SOURCES && cpio -idm --quiet)
cp /grampus/build/io.github.zakius.grampus.metainfo.xml /grampus/build/io.github.zakius.grampus.svg SOURCES/

# Fedora's BuildRequires and patches, leaving out those inside %if blocks (tests).
fedora=$(awk '/^%if/ { depth++ } /^%endif/ { depth-- } depth == 0 && /^(BuildRequires|Patch[0-9]*):/' SOURCES/dolphin.spec)
grampus=
while read -r patch; do
    case $patch in '#'* | '') continue ;; esac
    cp "/grampus/patches/$patch" "SOURCES/grampus-$patch"
    grampus="$grampus"$'\n'"Patch: grampus-$patch"
done < /grampus/patches/series

awk -v fedora="$fedora" -v grampus="$grampus" '
    $0 == "@FEDORA@" { print fedora; next }
    $0 == "@GRAMPUS@" { print substr(grampus, 2); next }
    { print }
' /grampus/build/grampus.spec > grampus.spec

rpmbuild -bb --define "_topdir $top" --define "dolphin_version $version" \
    --define "grampus_build $build" grampus.spec
cp RPMS/*/*.rpm /grampus/work/rpms/
