# build/rpm.sh defines dolphin_version and grampus_build, and fills in the lines
# marked @FEDORA@ (Fedora's BuildRequires and patches) and @GRAMPUS@ (patches/series).
Name:           grampus
Version:        %{dolphin_version}
Release:        %{grampus_build}%{?dist}
Summary:        KDE's Dolphin file manager with some of Windows Explorer's habits
License:        GPL-2.0-or-later
URL:            https://github.com/zakius/grampus
Source0:        dolphin-%{version}.tar.xz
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
    -delete
find %{buildroot} -mindepth 1 -type d -empty -delete

%files
%license LICENSES/GPL-2.0-or-later.txt
%{_bindir}/grampus
%{_libdir}/libgrampusprivate.so.*
%{_datadir}/applications/io.github.zakius.grampus.desktop
