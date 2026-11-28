# Home slots

Home slots are small QML items shown at the top of the Plasma Bigscreen
homescreen, between the clock and the indicator icons. They appear while the
header is large and fade out when the app grid is scrolled.

## Install location

    ~/.local/share/plasma/bigscreen/homeslots/<id>/        (or any XDG data dir)

`<id>` must match `KPlugin.Id` in `metadata.json`. If the same id exists in
several data dirs, the first one (user dir) wins. Slots load when the shell starts.

## metadata.json

    {
      "KPlugin": { "Id": "org.example.myslot", "Name": "My slot" },
      "X-Bigscreen-HomeSlot": { "Order": 50, "MainScript": "contents/ui/main.qml" }
    }

- `Order`: lowest first, default 100.
- `MainScript`: default `contents/ui/main.qml`. It must stay inside the slot directory.
- A slot with bad JSON, a wrong id, or a missing script is ignored.

## QML contract

- Root item with `implicitWidth` and `implicitHeight`. Keep the height at or below 6.5 grid units (about 117 px).
- Make it focusable: `focus: true` on the root or a child. The host draws the focus ring.
- Left/Right move between slots (Right on the last slot moves to Search). Do not accept them if you want this to work. Return, Enter and all other keys are yours.
- Optional properties the host sets when declared: `unit` (one grid unit, px) and `highlightColor`.

## Security

A slot is QML code that runs inside plasmashell with the user's rights, like any plasmoid. Install only slots you trust.
