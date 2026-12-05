# grampus

grampus is KDE's Dolphin with some of Windows Explorer's habits. It is Fedora's own `dolphin` package rebuilt with a few patches, so it installs over Dolphin and keeps Dolphin's name, settings and integration.

Grampus is the genus of Risso's dolphin. As an old English word, it also means a loud, grumpy person.

## What it changes

- Context menus open when the right button is released, as on Windows.
- A right-button drag asks whether to move, copy or link on drop.
- Service menu actions, such as Ark's archive actions, come right after "Open With", near the cursor, as on Windows 10. "Copy To" and "Move To" follow, then Cut, Copy, Rename and Delete.
- The icon view lays out a regular grid as Explorer does. Cells are a little wider than the icon, gaps stay fixed when the window is resized, and every row is equally tall. Names wrap only where a line may break (spaces, after hyphens), take at most two lines, and end in "…" before the extension.

## Commands

`./grampus` runs everything in a Fedora 45 container (`build/Containerfile`):

| Command | Does |
|---|---|
| `./grampus src` | Makes `work/src`: Dolphin at the tag in `UPSTREAM`, one commit per patch. |
| `./grampus export` | Writes the commits in `work/src` back to `patches/` and `patches/series`. |
| `./grampus build` | Compiles `work/src` into `work/build`, to check that it builds. |
| `./grampus shot <out.png> [width]` | Screenshots the built Dolphin showing sample files, under Xvfb. |
| `./grampus rpm` | Rebuilds Fedora's `dolphin` package with the patches into `work/rpms`. |
| `./grampus release` | Runs `rpm`, tags the commit, and publishes the packages as a GitHub release and in [repo.zakius.xyz](https://repo.zakius.xyz). |

To change a patch, edit `work/src`, amend or fix up its commit, and run `./grampus export`. A new patch is a new commit.

## Installing

grampus is in the dnf repository at [repo.zakius.xyz](https://repo.zakius.xyz):

```sh
sudo curl -fsSL -o /etc/yum.repos.d/zakius.repo https://repo.zakius.xyz/zakius.repo
sudo dnf upgrade --refresh dolphin dolphin-libs
```

The packages are `dolphin` and `dolphin-libs` with epoch 1, so dnf takes them over Fedora's, and keeps them when Fedora ships a newer Dolphin. Fedora's `dolphin-plugins` needs `dolphin-libs` at Fedora's exact version, which `dolphin-libs` also provides. The release counts the commits in this repository (`1.fc45.grampus7`), so every published change is an upgrade.

Dolphin stays the default file manager and keeps its Meta+E shortcut, so both open grampus.

## Updating Dolphin

When Fedora ships a newer Dolphin, grampus stays on the old one until it is rebuilt, and `dolphin-plugins` waits with it.

1. Set `UPSTREAM` to Fedora's new Dolphin version.
2. Move `work/src` away, run `./grampus src`, and fix each patch that fails to apply.
3. `./grampus export`, commit, then `./grampus release`.

## License

The patches are under Dolphin's license, GPL-2.0-or-later.
