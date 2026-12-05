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

To change a patch, edit `work/src`, amend or fix up its commit, and run `./grampus export`. A new patch is a new commit.

## Installing

```sh
./grampus rpm
sudo dnf install work/rpms/dolphin-2*.rpm work/rpms/dolphin-libs-2*.rpm
```

The release ends in `.grampus`, so dnf keeps it over the Fedora build of the same version. A Fedora update with a newer release or version replaces it: then update `UPSTREAM` if the version changed, and run `./grampus rpm` again.

## Updating Dolphin

1. Set `UPSTREAM` to Fedora's new Dolphin version.
2. Move `work/src` away, run `./grampus src`, and fix each patch that fails to apply.
3. `./grampus export`, then `./grampus rpm`.
