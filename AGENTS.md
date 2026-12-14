# Working on grampus

Read `README.md` for what grampus changes and for the commands. Patches in `patches/` apply in the order of `patches/series`, after Fedora's own patches, with `%autosetup -p1`. `build/grampus.spec` and `build/deb.sh` package only grampus's own files; the rest of the build stays Dolphin's.

Edit in `work/src`, keep one change per commit, and run `./grampus export`. Never edit a `.patch` file by hand. `./grampus build` checks the build; behavior needs the running app, for example under Xvfb in the build container. Say which checks did not run.

Match Windows 10 Explorer when the user asks for Explorer behavior; the icon view also has a Windows XP layout. Change a setting's default rather than adding a setting. Keep each patch small: upstream changes the view code (`src/kitemviews/`) often, and every line there is a rebase conflict later.

The context menu's Order tab (issue #3) is a setting on purpose: the owner chose it on 2026-12-14 as an exception to the rule above. Keep it, and don't take it as leave to add other settings; grampus's own order is the default of `ItemOrder` in `dolphin_contextmenusettings.kcfg`. The same tab orders the drop menu (`DropOrder`, KIO's order by default), at the owner's request.

Builds and scratch files belong under ignored `work/`.
