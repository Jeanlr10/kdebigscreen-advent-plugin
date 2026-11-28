#!/bin/sh
# Render AdventView offscreen to a PNG for a given date.
# Usage: tools/screenshot.sh YYYY MM DD out.png [page-index]
# Needs: qml (Qt 6) and qml6-module-qtquick-shapes.
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd)
TMP=$(mktemp -d)
cat > "$TMP/shot.qml" <<QML
import QtQuick
import QtQuick.Window
import "file://$ROOT/contents/ui"
Window {
    visible: true; width: 1100; height: 460; color: "#000"
    AdventView { id: v; anchors.fill: parent; testDate: new Date($1, $2 - 1, $3, 12, 0) ${5:+; Component.onCompleted: pageIndex = $5} }
    Timer { interval: 900; running: true; onTriggered: v.grabToImage(function(r) { r.saveToFile("$4"); Qt.quit() }) }
}
QML
QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software qml "$TMP/shot.qml"
rm -rf "$TMP"
