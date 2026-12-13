# build/rpm.sh defines dolphin_version, grampus_build and qt (the Qt version built with,
# 612 for 6.12), and fills in the lines marked @FEDORA@ (Fedora's BuildRequires and patches)
# and @GRAMPUS@ (patches/series).
Name:           grampus
Version:        %{dolphin_version}
# A build needs the Qt it was built with (Dolphin uses Qt's private API). The builds of one
# commit for each Qt differ in the release, the newest Qt's being the highest, so dnf takes
# the one for the installed Qt, and the next one with a Qt update.
Release:        %{grampus_build}.qt%{qt}%{?dist}
Summary:        KDE's Dolphin file manager with some of Windows Explorer's habits
# The icon is Dolphin's, recolored, under its own license.
License:        GPL-2.0-or-later AND (LGPL-3.0-only OR LicenseRef-KDE-Accepted-LGPL)
URL:            https://github.com/zakius/grampus
Source0:        dolphin-%{version}.tar.xz
Source1:        io.github.zakius.grampus.metainfo.xml
Source2:        io.github.zakius.grampus.svg
@FEDORA@
@GRAMPUS@

%description
grampus is KDE's Dolphin file manager with patches that give it some of Windows
Explorer's habits. It installs next to Dolphin, with its own settings.

%prep
%autosetup -n dolphin-%{version} -p1

%build
%cmake_kf6 -DKDE_INSTALL_SYSTEMDUSERUNITDIR=%{_userunitdir} -DBUILD_TESTING:BOOL=OFF
%cmake_build

%install
%cmake_install
# Keep only grampus's own files; the rest of the build is Dolphin's.
find %{buildroot} \( -type f -o -type l \) \
    ! -path %{buildroot}%{_bindir}/grampus \
    ! -path '%{buildroot}%{_libdir}/libgrampusprivate.so.*' \
    ! -path %{buildroot}%{_datadir}/applications/io.github.zakius.grampus.desktop \
    ! -path %{buildroot}%{_datadir}/kglobalaccel/io.github.zakius.grampus.desktop \
    -delete
find %{buildroot} -mindepth 1 -type d -empty -delete
install -Dm644 %{SOURCE2} %{buildroot}%{_datadir}/icons/hicolor/scalable/apps/io.github.zakius.grampus.svg
mkdir -p %{buildroot}%{_metainfodir}
sed -e 's/@VERSION@/%{version}-%{grampus_build}/' -e "s/@DATE@/$(date -u +%%F)/" %{SOURCE1} \
    > %{buildroot}%{_metainfodir}/io.github.zakius.grampus.metainfo.xml

%files
%license LICENSES/GPL-2.0-or-later.txt LICENSES/LGPL-3.0-only.txt
%{_bindir}/grampus
%{_libdir}/libgrampusprivate.so.*
%{_datadir}/applications/io.github.zakius.grampus.desktop
%{_datadir}/kglobalaccel/io.github.zakius.grampus.desktop
%{_datadir}/icons/hicolor/scalable/apps/io.github.zakius.grampus.svg
%{_metainfodir}/io.github.zakius.grampus.metainfo.xml
