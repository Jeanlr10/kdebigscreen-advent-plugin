#!/bin/sh
# Install or upgrade the applet for the current user.
set -e
cd "$(dirname "$0")"
ID=io.github.jeanlr10.bigscreen.advent
if kpackagetool6 -t Plasma/Applet -s "$ID" >/dev/null 2>&1; then
    kpackagetool6 -t Plasma/Applet -u .
else
    kpackagetool6 -t Plasma/Applet -i .
fi
echo "Installed. Restart the shell: kquitapp6 plasmashell; kstart plasmashell"
