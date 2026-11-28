# Advent Candles for Plasma Bigscreen

Advent wreath candles and the day's Revised Common Lectionary readings, shown
at the top of the Plasma Bigscreen home screen.

Bigscreen's home screen has no add-on system (its header is a fixed row of
icons), so this repo has two parts:

1. **Home slots patch** — `patches/0001-homescreen-add-home-slots.patch` adds
   modular slots to the header of `org.kde.bigscreen.homescreen`. See `docs/HOME_SLOTS.md`.
2. **The Advent slot** — `slots/io.github.jeanlr10.bigscreen.advent/`, the first slot.

## What the slot shows

- Five candles: purple, purple, white (Christ), pink, purple. One lights per
  week of Advent. The white candle lights on Christmas Eve and stays lit to 5 January.
- The week's name and theme (Hope, Peace, Joy, Love), the four readings, and a
  countdown (before Advent: days until it begins).
- Select the slot and press OK/Enter to step through the four Sundays,
  Christmas Eve and Christmas Day, then back to today.
- Years A, B and C are computed from the date. Key verses are KJV (public domain).

## Build and install

    cd plasma-bigscreen
    git apply /path/to/this/repo/patches/0001-homescreen-add-home-slots.patch
    # build and install Plasma Bigscreen as usual

    ./install.sh                  # installs the slot for the current user
    kquitapp6 plasmashell; kstart plasmashell

Remove with `./install.sh --uninstall`.

## Tests

    node tests/advent.test.js                      # dates, cycles, readings
    cmake -S tests/cpp -B /tmp/hs-build -DHOMESLOTS_SRC=<checkout>/containments/homescreen/plugin
    cmake --build /tmp/hs-build && ctest --test-dir /tmp/hs-build --output-on-failure
    tests/run-qml-tests.sh <patched checkout>      # slot host key navigation (needs qml6-module-qttest)
    tools/screenshot.sh <patched checkout> 2026 12 6 /tmp/out.png focus

## Status and limits

- Verified: date/lectionary logic (`tests/advent.test.js`), the C++ slot model
  (`tests/cpp`), the QML slot host (`tests/run-qml-tests.sh`), `qmllint` cleanliness,
  C++20 compilation against KF6/Plasma headers, and offscreen slot rendering
  (`tools/screenshot.sh`) on Qt 6.11 / KF6 6.32.
- Readings follow the Revised Common Lectionary (Western, verified against the
  Vanderbilt RCL table for Advent Years A/B/C and Nativity Proper I & III).
- Placement: slots show in the large header only. Very narrow screens use the
  shrunk header, so slots are hidden there.
