#!/bin/sh
# Test HomeSlots.qml from a plasma-bigscreen checkout.
# Usage: tests/run-qml-tests.sh /path/to/plasma-bigscreen
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd)
SRC=${1:?path to plasma-bigscreen checkout}/containments/homescreen/package/contents/ui/indicators
TMP=$(mktemp -d)
mkdir -p "$TMP/HomeSlotsUnderTest"
cp "$SRC/HomeSlots.qml" "$TMP/HomeSlotsUnderTest/"
printf 'module HomeSlotsUnderTest\nHomeSlots 1.0 HomeSlots.qml\n' > "$TMP/HomeSlotsUnderTest/qmldir"
rm -rf "$TMP/tests"; cp -r "$ROOT/tests/qml" "$TMP/tests"; rm -rf "$TMP/tests/HomeSlotsUnderTest"
QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software \
  /usr/lib/qt6/bin/qmltestrunner -import "$TMP" -input "$TMP/tests/tst_homeslots.qml"
rm -rf "$TMP"
