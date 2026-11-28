pragma ComponentBehavior: Bound

import QtQuick
import "../code/advent.js" as Advent
import "../code/readings.js" as Readings

// Advent candles and the day's readings, as a Plasma Bigscreen home slot.
// OK/Enter steps through the four Sundays, Christmas Eve and Christmas Day,
// then returns to today.
FocusScope {
    id: root

    // Set by the host if it declares them.
    property real unit: 18
    property color highlightColor: "#ffd479"

    // Override for tests and screenshots. null = real clock.
    property var testDate: null
    property var now: new Date()

    readonly property var season: Advent.seasonState(testDate ? testDate : now)
    property int pageIndex: Advent.pageIndex(season.reading)
    readonly property string pageKey: Advent.PAGES[pageIndex]
    readonly property var page: Readings.get(season.cycle, pageKey, Advent.WEEKS)
    readonly property bool viewingToday: pageKey === season.reading
                                         || (season.phase === "before" && pageKey === "week1")

    readonly property color ink: "#f4efe6"
    readonly property color dim: "#c4bbd4"
    readonly property real candleW: unit * 1.1
    readonly property real textW: unit * 24

    focus: true
    implicitWidth: candles.x + candles.width + unit * 1.2 + textW
    implicitHeight: unit * 5.3

    function today() {
        return season.phase === "before" ? 0 : Advent.pageIndex(season.reading);
    }

    function next() {
        const n = pageIndex + 1;
        pageIndex = n >= Advent.PAGES.length ? today() : n;
    }

    Keys.onReturnPressed: (event) => { next(); event.accepted = true; }
    Keys.onEnterPressed: (event) => { next(); event.accepted = true; }
    Keys.onSelectPressed: (event) => { next(); event.accepted = true; }

    // A new day moves the view to today's readings.
    Timer {
        interval: 60 * 1000
        running: root.testDate === null
        repeat: true
        onTriggered: {
            const before = Advent.seasonState(root.now).reading;
            root.now = new Date();
            if (Advent.seasonState(root.now).reading !== before) {
                root.pageIndex = root.today();
            }
        }
    }

    function waxColor(c) {
        return c === "pink" ? "#d9769f" : "#6b3fa0";
    }

    Row {
        id: candles
        x: root.unit * 0.45
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.unit * 0.35
        spacing: root.unit * 0.45

        Repeater {
            model: 5
            delegate: Item {
                id: candleSlot
                required property int index
                // Order: Hope, Peace, Christ (centre), Joy, Love.
                readonly property bool isChrist: index === 2
                readonly property int weekNo: index < 2 ? index + 1 : index
                width: root.candleW
                height: root.unit * 4.3
                Candle {
                    width: parent.width
                    height: (candleSlot.isChrist ? 4.2 : 3.2) * root.unit
                    anchors.bottom: parent.bottom
                    wax: candleSlot.isChrist ? "#f3eee2" : root.waxColor(Advent.WEEKS[candleSlot.weekNo - 1].color)
                    lit: candleSlot.isChrist ? root.season.christLit : root.season.litCount >= candleSlot.weekNo
                }
            }
        }
    }

    Column {
        anchors.left: candles.right
        anchors.leftMargin: root.unit * 1.2
        anchors.verticalCenter: parent.verticalCenter
        width: Math.max(0, root.width - candles.x - candles.width - root.unit * 1.2)
        spacing: root.unit * 0.16

        Text {
            width: parent.width
            color: root.highlightColor
            font.pixelSize: root.unit * 1.15
            font.bold: true
            elide: Text.ElideRight
            text: root.page.title + " · " + root.page.theme
        }
        Text {
            width: parent.width
            color: root.ink
            font.pixelSize: root.unit * 0.95
            elide: Text.ElideRight
            text: root.page.first + "  ·  " + root.page.psalm
        }
        Text {
            width: parent.width
            color: root.ink
            font.pixelSize: root.unit * 0.95
            elide: Text.ElideRight
            text: root.page.second + "  ·  " + root.page.gospel
        }
        Text {
            width: parent.width
            color: root.dim
            font.pixelSize: root.unit * 0.85
            elide: Text.ElideRight
            text: {
                if (root.activeFocus) {
                    return "Press OK for the next reading · Year " + root.season.cycle;
                }
                const s = root.season;
                if (!root.viewingToday) {
                    return "Year " + s.cycle;
                }
                if (s.phase === "before") {
                    return s.daysToAdvent === 1 ? "Advent begins tomorrow"
                         : s.daysToAdvent === 0 ? "Advent begins today"
                         : "Advent begins in " + s.daysToAdvent + " days";
                }
                if (s.phase === "advent") {
                    return s.daysToChristmas === 0 ? "Christmas Day"
                         : s.daysToChristmas === 1 ? "1 day until Christmas"
                         : s.daysToChristmas + " days until Christmas";
                }
                return "Merry Christmas";
            }
        }
    }
}
