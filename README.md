# grampus

grampus is KDE's Dolphin with some of Windows Explorer's habits. It is built from Fedora's `dolphin` source package with a few patches, for Fedora and as a .deb for Ubuntu 26.10 and Debian unstable, and installs next to Dolphin as its own app, `io.github.zakius.grampus`: the `grampus` program, its library, and its desktop entry. Its settings are its own too (`~/.config/grampusrc`, `~/.local/share/kxmlgui5/grampus/`, `~/.local/share/grampus/`).

## The name

Grampus is the genus of Risso's dolphin, and this is another kind of Dolphin. As an old English word, it also means a loud, grumpy person. That fits the author, who is nitpicky about file managers and made these patches. It also sounds like grampa, the old man who yells at clouds.

## What it changes

- Context menus open when the right button is released, as on Windows.
- A right-button drag asks whether to move, copy or link on drop. Settings → Context Menu → Order → Drag and Drop orders that menu, also each plugin in it, such as Move Into New Folder.
- Ark's Compress and Extract come in the first group, right after "Open With". The other service menu actions follow that group, near the cursor, as on Windows 10. "Copy To" and "Move To" follow, then Cut, Copy, Rename and Delete. Settings → Context Menu → Order changes this order: drag the entries, or move them with Move Up and Move Down. A service menu action or plugin taken out of "Other Actions" comes on its own where you put it.
- It is its own app: separate program, library, D-Bus names, desktop entry and settings, so Dolphin stays installed and untouched.
- The icon view lays out its grid as Explorer does. Settings → View → Icons → Layout picks which Explorer, and also sets the label width and number of lines that go with it:
  - **Windows 7 to 11** (the default), measured at Medium icons: columns about 10 characters wide with fixed gaps, and unused width at the end. Names take up to 4 lines, break at spaces or anywhere inside a long word (not after hyphens), and end in "…" without the extension. Each row is as tall as its tallest name.
  - **Windows XP**, measured in the Icons view: columns about 13 characters wide. Names take up to 2 lines and break only at spaces; a word too long for its line ends in "…". Every row is the same height. While the view has the focus, the selected current item shows its whole name over the items below it.
  - **Dolphin**: Dolphin's own grid, with unused width spread over the gaps.

## Commands

`./grampus` runs everything in a Fedora 45 container (`build/Containerfile`), with Fedora's updates:

| Command | Does |
|---|---|
| `./grampus src` | Makes `work/src`: Dolphin at the tag in `UPSTREAM`, one commit per patch. |
| `./grampus export` | Writes the commits in `work/src` back to `patches/` and `patches/series`. |
| `./grampus build` | Compiles `work/src` into `work/build`, to check that it builds. |
| `./grampus shot <out.png> [width] [folder] [layout] [type]` | Screenshots the built grampus showing a sample folder (`sample`, `probe` or `probe2`, see `tools/shot.sh`) in an icon layout (`Windows`, `WindowsXP` or `Dolphin`), under Xvfb. Text to type selects an item by the start of its name. |
| `./grampus explorer <out.png> [folder] [select]` | Screenshots Windows 10 Explorer showing the same folder at Medium icons, in the `grampus-win10` VM. |
| `./grampus rpm [target]` | Builds the `grampus` package from Fedora's `dolphin` source package (`build/grampus.spec`) into `work/rpms/<target>`, once for each Qt that Fedora 45 has (see [Qt versions](#qt-versions)), or for one target. |
| `./grampus deb` | Builds the .deb on Ubuntu 26.10 (`build/deb.sh`) into `work/debs`, from Dolphin's tarball on download.kde.org, which is the one in Fedora's source package. |
| `./grampus publish` | Publishes `work/rpms` and `work/debs` of a commit of `main` as a GitHub release and in [repo.zakius.xyz](https://repo.zakius.xyz). |
| `./grampus release` | Runs `rpm`, `deb` and `publish`. GitHub Actions does the same after each merge to `main` that changes more than Markdown and `tools/` (`.github/workflows/release.yml`), with the rpms and the .deb built in parallel jobs, and builds the packages of each pull request. |

To change a patch, edit `work/src`, amend or fix up its commit, and run `./grampus export`. A new patch is a new commit.

## Comparing with Explorer

`./grampus explorer` runs in `grampus-win10`, a [dockur/windows](https://github.com/dockur/windows) VM with Windows 10 LTSC. It reaches the VM over SSH with the key `~/.ssh/grampus-win10-vm`, which `tools/explorer/install.bat` authorizes on the first logon, and runs `tools/explorer/` from the shared folder. To create the VM, put `install.bat` in `~/grampus-win10/oem/` and run:

```sh
docker run -d --name grampus-win10 -e VERSION=10l -e RAM_SIZE=6G -e CPU_CORES=4 -e DISK_SIZE=40G \
  -e USERNAME=grampus -e PASSWORD=<password> --device /dev/kvm --device /dev/net/tun --cap-add NET_ADMIN \
  --stop-timeout 120 -p 127.0.0.1:8011:8006 -p 127.0.0.1:2226:22 -v ~/grampus-win10/storage:/storage \
  -v ~/grampus-win10/shared:/shared -v ~/grampus-win10/oem:/oem dockurr/windows
```

The screen is at <http://127.0.0.1:8011>. Stop the VM with `docker stop grampus-win10` when you're done.

## Installing

grampus is in the dnf repository at [repo.zakius.xyz](https://repo.zakius.xyz):

```sh
sudo curl -fsSL -o /etc/yum.repos.d/zakius.repo https://repo.zakius.xyz/zakius.repo
sudo dnf install grampus
```

It uses Dolphin's `libdolphinvcs` from Fedora's `dolphin-libs`, so the version control plugins in `dolphin-plugins` work in it. The release counts the commits in this repository and names the Qt it is built with (`26.08.3-18.qt612.fc45`), so every published change is an upgrade.

On Ubuntu 26.10 or Debian unstable, whose Dolphin is from the same 26.08 series:

```sh
sudo curl -fsSLo /usr/share/keyrings/zakius.gpg https://repo.zakius.xyz/zakius.gpg
echo "deb [signed-by=/usr/share/keyrings/zakius.gpg] https://repo.zakius.xyz/deb stable main" \
  | sudo tee /etc/apt/sources.list.d/zakius.list
sudo apt update && sudo apt install grampus
```

Discover and GNOME Software list grampus from this suite. An older `deb ... /deb ./` line still installs and updates it, but doesn't show it in them.

The .deb needs the exact Qt version it was built with (Dolphin uses Qt's private API), so it installs only until the distribution moves to a newer Qt, and the next release is built against that.

To make it the file manager, with Meta+E (grampus asks for Meta+E as Dolphin does, but only one of them gets it, so take it from Dolphin):

```sh
xdg-mime default io.github.zakius.grampus.desktop inode/directory
kwriteconfig6 --file kglobalshortcutsrc --group services --group org.kde.dolphin.desktop --key _launch none
kwriteconfig6 --file kglobalshortcutsrc --group services --group io.github.zakius.grampus.desktop --key _launch Meta+E
```

Apps that ask the file manager to show a file ("Show in folder") use the D-Bus name `org.freedesktop.FileManager1`. To start grampus for it, put this in `~/.local/share/dbus-1/services/org.freedesktop.FileManager1.service`:

```ini
[D-BUS Service]
Name=org.freedesktop.FileManager1
Exec=/usr/bin/grampus --daemon
```

## Qt versions

Dolphin uses Qt's private API, so a build of grampus installs only with the Qt it was built with: one for Qt 6.11 keeps dnf from updating Fedora to Qt 6.12. `./grampus rpm` therefore builds an rpm from each set of Fedora repositories in `targets` at the top of `./grampus`, and a release carries one rpm per Qt:

- `fedora`: Fedora 45 as released, with Qt 6.11. Its Dolphin is 26.08.2, and Dolphin 26.08.3 needs a baloo-widgets that came with updates, so this rpm is grampus on Dolphin 26.08.2 (`26.08.2-18.qt611.fc45`, set as `fedora:26.08.2`).
- `updates`: with Fedora's updates, the newest Qt (`26.08.3-18.qt612.fc45`).
- `updates-testing`: not built by default. While a Qt update waits in updates-testing ([Bodhi](https://bodhi.fedoraproject.org/updates/?packages=qt6-qtbase)), add it to `targets` and release, so the rpm for the new Qt is in the repository when the update reaches users, and dnf updates Qt and grampus together. Until then, dnf on a system without updates-testing says it can't install the newest grampus and keeps the one it has.

dnf installs the highest version whose Qt is installed or comes in the same update, and the newest Qt's is the highest. Each rpm builds in its own image of `build/Containerfile`, which `./grampus rpm` brings up to its repositories' packages first. Fedora's source package of a Dolphin that updates no longer has comes from [Koji](https://koji.fedoraproject.org/koji/packageinfo?packageID=dolphin).

The rpms use `libdolphinvcs` of whichever Dolphin Fedora has. The version control plugin interface it holds hasn't changed between Dolphin 26.08 and 26.12; check `src/views/versioncontrol/kversioncontrolplugin.h` again when Fedora moves to a newer Dolphin than grampus.

## Updating Dolphin

1. Set `UPSTREAM` to Fedora's new Dolphin version.
2. Move `work/src` away, run `./grampus src`, and fix each patch that fails to apply.
3. `./grampus export`, commit, and merge the pull request, which releases.

## License

The patches are under Dolphin's license, GPL-2.0-or-later.
