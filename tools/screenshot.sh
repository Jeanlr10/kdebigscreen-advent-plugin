#!/bin/sh
# Render the Advent slot inside HomeSlots.qml (offscreen), mimicking the homescreen header.
# Usage: tools/screenshot.sh /path/to/plasma-bigscreen YYYY MM DD out.png [focus]
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd)
BS=${1:?path to plasma-bigscreen checkout}; Y=$2; M=$3; D=$4; OUT=$5; FOCUS=${6:-}
SLOT=$ROOT/slots/io.github.jeanlr10.bigscreen.advent
TMP=$(mktemp -d)
mkdir -p "$TMP/HomeSlotsUnderTest"
cp "$BS/containments/homescreen/package/contents/ui/indicators/HomeSlots.qml" "$TMP/HomeSlotsUnderTest/"
printf 'module HomeSlotsUnderTest\nHomeSlots 1.0 HomeSlots.qml\n' > "$TMP/HomeSlotsUnderTest/qmldir"
# The slot reads testDate, so wrap it to fix the date.
mkdir -p "$TMP/wrap"; cp -r "$SLOT/contents" "$TMP/wrap/"
sed -i "s|property var testDate: null|property var testDate: new Date($Y, $(($M-1)), $D, 12, 0)|" "$TMP/wrap/contents/ui/main.qml"
cat > "$TMP/shot.qml" <<QML
import QtQuick
import QtQuick.Window
import HomeSlotsUnderTest
Window {
    visible: true; width: 1600; height: 200; color: "#243447"
    Text { x: 40; y: 10; color: "white"; font.pixelSize: 72; font.weight: Font.Light; text: "12:00" }
    ListModel { id: m; ListElement { slotId: "advent"; mainScript: "file://$TMP/wrap/contents/ui/main.qml" } }
    HomeSlots { id: s; x: 360; y: 10; model: m; unit: 18; highlightColor: "#3daee9" }
    Timer { interval: 700; running: true; onTriggered: {
        ${FOCUS:+s.forceActiveFocus();}
        grab.start() } }
    Timer { id: grab; interval: 500; onTriggered: s.grabToImage(function(r) { r.saveToFile("$OUT"); Qt.quit() }) }
}
QML
QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software /usr/lib/qt6/bin/qml -I "$TMP" "$TMP/shot.qml" 2>&1 | grep -v XDG || true
rm -rf "$TMP"
