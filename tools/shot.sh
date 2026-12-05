#!/bin/bash
# Usage (in the build container, through ./grampus shot): tools/shot.sh <out.png> [width]
# Shows a folder of sample files in work/build's Dolphin under Xvfb and saves a screenshot.
set -euo pipefail
out=$(realpath -m "$1")
width=${2:-1000}
export HOME=/tmp/home XDG_RUNTIME_DIR=/tmp/run QT_QPA_PLATFORM=xcb DISPLAY=:99 QT_STYLE_OVERRIDE=Breeze
mkdir -p "$HOME/.config" "$XDG_RUNTIME_DIR" /tmp/sample/Documents /tmp/sample/Music "/tmp/sample/Project files"
chmod 700 "$XDG_RUNTIME_DIR"
printf '[Icons]\nTheme=breeze\n[General]\nfont=Noto Sans,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1\n' > "$HOME/.config/kdeglobals"
printf '[General]\nShowStatusBar=Disabled\n' > "$HOME/.config/dolphinrc"
cd /tmp/sample
touch "Report final version 2024.pdf" my_project_notes.txt IMG_20240512_183045.jpg \
    Quarterly-budget-summary-2025.xlsx README.md a.txt archive.tar.gz setup.sh \
    "very long file name that keeps going and going forever.docx" CamelCaseDocumentName.odt "Zdjęcia z wakacji.zip"
Xvfb :99 -screen 0 1400x900x24 > /dev/null 2>&1 &
sleep 1
openbox > /dev/null 2>&1 &
dbus-run-session -- /grampus/work/build/bin/grampus --new-window /tmp/sample > /tmp/dolphin.log 2>&1 &
sleep 6
xdotool search --sync --onlyvisible --class dolphin windowsize --sync "$width" 600 windowmove 0 0
sleep 2
import -window root -crop "${width}x600+0+0" "$out"
kill $(jobs -p)
