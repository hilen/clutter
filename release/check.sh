#!/usr/bin/env bash
set -euo pipefail
export APPIMAGE_EXTRACT_AND_RUN=1
mkdir -p /sample/inner
echo hello >/sample/inner/sample.txt
ln /sample/inner/sample.txt /sample/other
ln -s .. /sample/inner/loop
bare=$(find . -type f -name "*-linux-$(uname -m)")
cmp "$bare" /usr/bin/clutter
CLUTTER_HEADLESS=1 /usr/bin/clutter /sample > /tmp/installed
CLUTTER_HEADLESS=1 ./*.AppImage /sample > /tmp/portable
tail -1 /tmp/installed | grep -E '^3 files, [0-9]+ bytes, 0 errors$'
test "$(tail -1 /tmp/portable)" = "$(tail -1 /tmp/installed)"
export XDG_RUNTIME_DIR=/tmp/run-clutter
mkdir -m 700 "$XDG_RUNTIME_DIR"
export SDL_VIDEO_DRIVER=x11
timeout 35 xvfb-run -a -s '-screen 0 1600x1000x24' bash -ec '
openbox &
wm=$!
trap "kill $wm 2>/dev/null || true" EXIT
sleep 1
/usr/bin/clutter /sample &
pid=$!
window=$(xdotool search --sync --onlyvisible --pid "$pid" --name "^Clutter$" |head -1)
xdotool getwindowgeometry "$window"
sleep 4
wmctrl -ic "$window"
wait "$pid"
'
