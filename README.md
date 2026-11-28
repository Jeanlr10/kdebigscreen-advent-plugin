# Advent Candles for Plasma Bigscreen

A Plasma 6 applet that shows the Advent wreath and the day's
Revised Common Lectionary readings. It is made for a 10-foot UI.

- Four candles (purple, purple, pink, purple) light one per week. The white
  Christ candle lights on Christmas Eve and stays lit through 5 January.
- Shows First reading, Psalm, Second reading and Gospel for the current week
  (Years A, B and C are computed from the date), plus a short key verse (KJV, public domain).
- Before Advent starts it shows a countdown with all candles unlit.
- Remote or keyboard: **Left/Right** browse the four Sundays, Christmas Eve and
  Christmas Day. **OK/Enter/Esc** returns to today. Clicking a candle also selects it.

## Install

    ./install.sh           # needs kpackagetool6 (Plasma 6)
    kquitapp6 plasmashell; kstart plasmashell

Test on a desktop: `plasmoidviewer -a .`

## Layout

    metadata.json              applet metadata (form factors: mediacenter, desktop)
    contents/ui/main.qml       Plasma wrapper (PlasmoidItem)
    contents/ui/AdventView.qml the UI; plain QtQuick, no Plasma imports
    contents/ui/Candle.qml     one candle with animated flame
    contents/code/advent.js    date logic (Advent start, week, cycle)
    contents/code/readings.js  lectionary data
    tests/advent.test.js       node tests for the date logic and data
    tools/screenshot.sh        offscreen render for any date

## Tests

    node tests/advent.test.js
    tools/screenshot.sh 2026 12 13 /tmp/out.png

## Known limits

- Not tested inside a real Bigscreen session. Bigscreen's home screen must
  load Plasma applets for this to appear. See the notes in the project discussion.
- Readings are the Revised Common Lectionary (Western). Orthodox or Roman
  Catholic calendars differ. Check readings against your church's lectionary.
- Only references and one short verse are included; full text is not bundled.
