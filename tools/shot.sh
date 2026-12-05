#!/bin/bash
# Usage (in the build container, through ./grampus shot): tools/shot.sh <out.png> [width] [folder] [layout] [type]
# Shows a folder of sample files in work/build's grampus under Xvfb and saves a screenshot.
# The folders are the ones tools/explorer/prep.ps1 makes in Windows, to compare with Explorer:
#   sample  everyday names (default)
#   probe   names that show the wrapping and line limit
#   probe2  short names and one long one, for row heights
# The layout is the icon view's layout style, WindowsXP, Windows or Dolphin, with the label
# width and number of lines that the settings dialog picks for it.
# The text to type is typed into the view first, to select the item whose name starts with it.
set -euo pipefail
out=$(realpath -m "$1")
width=${2:-1000}
folder=/tmp/${3:-sample}
layout=${4:-Windows}
type=${5:-}
export HOME=/tmp/home XDG_RUNTIME_DIR=/tmp/run QT_QPA_PLATFORM=xcb DISPLAY=:99 QT_STYLE_OVERRIDE=Breeze
mkdir -p "$HOME/.config" "$XDG_RUNTIME_DIR"
chmod 700 "$XDG_RUNTIME_DIR"
printf '[Icons]\nTheme=breeze\n[General]\nfont=Noto Sans,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1\n' > "$HOME/.config/kdeglobals"
case $layout in
    WindowsXP) width_index=0 lines=2 ;;
    Windows) width_index=0 lines=4 ;;
    Dolphin) width_index=1 lines=3 ;;
esac
printf '[General]\nShowStatusBar=Disabled\n[IconsMode]\nLayoutStyle=%s\nTextWidthIndex=%s\nMaximumTextLines=%s\n' \
    "$layout" "$width_index" "$lines" > "$HOME/.config/grampusrc"

mkdir -p /tmp/sample/Documents /tmp/sample/Music "/tmp/sample/Project files" /tmp/probe /tmp/probe2
(
    cd /tmp/sample
    touch "Report final version 2024.pdf" my_project_notes.txt IMG_20240512_183045.jpg \
        Quarterly-budget-summary-2025.xlsx README.md a.txt archive.tar.gz setup.sh \
        "very long file name that keeps going and going forever.docx" CamelCaseDocumentName.odt "Zdjęcia z wakacji.zip"
    cd /tmp/probe
    touch "a b c d e f g h i j k l m n o p q r s t u v w x y z aa bb cc dd ee ff gg hh ii jj.txt" Short.txt \
        longwordwithoutanyspacesatallthatgoesonandonandonforever.txt "two words.txt" \
        dash-separated-words-in-a-long-name.txt
    cd /tmp/probe2
    touch f0{1..9}.txt f1{0..2}.txt "zz a much longer name that wraps onto lines.txt"
)

Xvfb :99 -screen 0 1400x900x24 > /dev/null 2>&1 &
sleep 1
openbox > /dev/null 2>&1 &
dbus-run-session -- /grampus/work/build/bin/grampus --new-window "$folder" > /tmp/grampus.log 2>&1 &
sleep 6
xdotool search --sync --onlyvisible --class grampus windowsize --sync "$width" 600 windowmove 0 0
if [ -n "$type" ]; then
    xdotool type --delay 100 "$type"
fi
sleep 2
import -window root -crop "${width}x600+0+0" "$out"
kill $(jobs -p)
