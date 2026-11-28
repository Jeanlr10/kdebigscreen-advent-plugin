#!/bin/sh
# Test HomeSlots.qml from a plasma-bigscreen checkout.
# Usage: tests/run-qml-tests.sh /path/to/plasma-bigscreen
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd)
SRC=${1:?path to plasma-bigscreen checkout}/containments/homescreen/package/contents/ui/indicators

QMLTESTRUNNER=""
for candidate in \
    /usr/lib64/qt6/bin/qmltestrunner \
    /usr/lib/qt6/bin/qmltestrunner \
    /usr/lib/x86_64-linux-gnu/qt6/bin/qmltestrunner \
    "$(command -v qmltestrunner-qt6 2>/dev/null || true)" \
    "$(command -v qmltestrunner 2>/dev/null || true)"; do
    if [ -n "$candidate" ] && [ -x "$candidate" ]; then
        QMLTESTRUNNER=$candidate
        break
    fi
done
if [ -z "$QMLTESTRUNNER" ]; then
    echo "error: qmltestrunner (Qt 6) not found" >&2
    exit 1
fi

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/HomeSlotsUnderTest"
cp "$SRC/HomeSlots.qml" "$TMP/HomeSlotsUnderTest/"
printf 'module HomeSlotsUnderTest\nHomeSlots 1.0 HomeSlots.qml\n' > "$TMP/HomeSlotsUnderTest/qmldir"
rm -rf "$TMP/tests"; cp -r "$ROOT/tests/qml" "$TMP/tests"; rm -rf "$TMP/tests/HomeSlotsUnderTest"
QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software \
  "$QMLTESTRUNNER" -import "$TMP" -input "$TMP/tests/tst_homeslots.qml"
