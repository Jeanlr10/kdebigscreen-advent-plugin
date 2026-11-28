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

- Verified here: date logic, the C++ slot model, the QML slot host (focus and
  key navigation) and the slot's rendering, in a Qt 6.4 test setup.
- **Not verified:** a full Plasma Bigscreen build with the patch, and layout
  on a real TV. The header changes use Kirigami and Bigscreen APIs that were
  not available here. Please build and report what you see.
- Placement: slots show in the large header only. Very narrow screens use the
  shrunk header, so slots are hidden there.
- Readings follow the Revised Common Lectionary (Western) and were written
  from memory. Check them against an official table.
