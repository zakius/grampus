# grampus

grampus is KDE's Dolphin with some of Windows Explorer's habits. It is built from Fedora's `dolphin` source package with a few patches, for Fedora and as a .deb for Ubuntu 26.10 and Debian unstable, and installs next to Dolphin as its own app, `io.github.zakius.grampus`: the `grampus` program, its library, and its desktop entry. Its settings are its own too (`~/.config/grampusrc`, `~/.local/share/kxmlgui5/grampus/`, `~/.local/share/grampus/`).

## The name

Grampus is the genus of Risso's dolphin, and this is another kind of Dolphin. As an old English word, it also means a loud, grumpy person. That fits the author, who is nitpicky about file managers and made these patches. It also sounds like grampa, the old man who yells at clouds.

## What it changes

- Context menus open when the right button is released, as on Windows.
- A right-button drag asks whether to move, copy or link on drop.
- Ark's Compress and Extract come in the first group, right after "Open With". The other service menu actions follow that group, near the cursor, as on Windows 10. "Copy To" and "Move To" follow, then Cut, Copy, Rename and Delete.
- It is its own app: separate program, library, D-Bus names, desktop entry and settings, so Dolphin stays installed and untouched.
- The icon view lays out its grid as Explorer does. Settings → View → Icons → Layout picks which Explorer, and also sets the label width and number of lines that go with it:
  - **Windows 7 to 11** (the default), measured at Medium icons: columns about 10 characters wide with fixed gaps, and unused width at the end. Names take up to 4 lines, break at spaces or anywhere inside a long word (not after hyphens), and end in "…" without the extension. Each row is as tall as its tallest name.
  - **Windows XP**, measured in the Icons view: columns about 13 characters wide. Names take up to 2 lines and break only at spaces; a word too long for its line ends in "…". Every row is the same height. While the view has the focus, the selected current item shows its whole name over the items below it.
  - **Dolphin**: Dolphin's own grid, with unused width spread over the gaps.

## Commands

`./grampus` runs everything in a Fedora 45 container (`build/Containerfile`):

| Command | Does |
|---|---|
| `./grampus src` | Makes `work/src`: Dolphin at the tag in `UPSTREAM`, one commit per patch. |
| `./grampus export` | Writes the commits in `work/src` back to `patches/` and `patches/series`. |
| `./grampus build` | Compiles `work/src` into `work/build`, to check that it builds. |
| `./grampus shot <out.png> [width] [folder] [layout] [type]` | Screenshots the built grampus showing a sample folder (`sample`, `probe` or `probe2`, see `tools/shot.sh`) in an icon layout (`Windows`, `WindowsXP` or `Dolphin`), under Xvfb. Text to type selects an item by the start of its name. |
| `./grampus explorer <out.png> [folder] [select]` | Screenshots Windows 10 Explorer showing the same folder at Medium icons, in the `grampus-win10` VM. |
| `./grampus rpm` | Builds the `grampus` package from Fedora's `dolphin` source package (`build/grampus.spec`) into `work/rpms`. |
| `./grampus deb` | After `rpm`, builds the .deb from the same Dolphin tarball on Ubuntu 26.10 (`build/deb.sh`) into `work/debs`. |
| `./grampus release` | Runs `rpm` and `deb`, tags the commit, and publishes the packages as a GitHub release and in [repo.zakius.xyz](https://repo.zakius.xyz). |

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

It uses Dolphin's `libdolphinvcs` from Fedora's `dolphin-libs`, so the version control plugins in `dolphin-plugins` work in it. The release counts the commits in this repository (`26.08.3-7.fc45`), so every published change is an upgrade.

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

## Updating Dolphin

1. Set `UPSTREAM` to Fedora's new Dolphin version.
2. Move `work/src` away, run `./grampus src`, and fix each patch that fails to apply.
3. `./grampus export`, commit, then `./grampus release`.

## License

The patches are under Dolphin's license, GPL-2.0-or-later.
