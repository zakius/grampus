#!/bin/bash
# Usage (in the build container, through ./grampus rpm): build/rpm.sh <dolphin version> <build number>
# Rebuilds Fedora's dolphin package with patches/series applied after Fedora's own patches.
set -euo pipefail
version=$1
build=$2
top=/grampus/work/rpmbuild
cd "$top"
dnf download -q --source "dolphin-$version"
rpm2cpio dolphin-"$version"-*.src.rpm | (cd SOURCES && cpio -idm --quiet)

patches=
while read -r patch; do
    case $patch in '#'* | '') continue ;; esac
    cp "/grampus/patches/$patch" "SOURCES/grampus-$patch"
    patches="$patches"$'\n'"Patch: grampus-$patch"
done < /grampus/patches/series

# Epoch 1 keeps grampus installed when Fedora ships a newer dolphin, until grampus is
# rebuilt on it. Fedora's dolphin-plugins requires dolphin-libs at Fedora's exact
# version-release, so the libs package provides that version too.
awk -v patches="$patches" -v build="$build" '
    /^Release:/ {
        print "%global fedora_release " $2
        print "Epoch: 1"
        $0 = "Release: " $2 ".grampus" build
    }
    /^(%description|%package)/ && !patched { print patches "\n"; patched = 1 }
    { gsub(/= %\{version\}-%\{release\}/, "= %{epoch}:%{version}-%{release}"); print }
    /^%package +libs$/ { print "Provides: %{name}-libs%{?_isa} = %{version}-%{fedora_release}" }
' SOURCES/dolphin.spec > dolphin.spec

rpmbuild -bb --define "_topdir $top" --nocheck dolphin.spec
cp RPMS/*/*.rpm /grampus/work/rpms/
