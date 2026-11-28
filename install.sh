#!/bin/sh
# Install (or remove) the Advent home slot for the current user.
# Needs a Plasma Bigscreen built with patches/0001-homescreen-add-home-slots.patch.
set -e
cd "$(dirname "$0")"
ID=io.github.jeanlr10.bigscreen.advent
DEST=${XDG_DATA_HOME:-$HOME/.local/share}/plasma/bigscreen/homeslots/$ID
if [ "$1" = "--uninstall" ]; then
    rm -rf "$DEST"; echo "Removed $DEST"
else
    rm -rf "$DEST"; mkdir -p "$DEST"
    cp -r slots/$ID/. "$DEST"/
    echo "Installed to $DEST"
fi
echo "Restart the shell to reload slots: kquitapp6 plasmashell; kstart plasmashell"
