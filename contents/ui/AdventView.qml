import QtQuick
import "../code/advent.js" as Advent
import "../code/readings.js" as Readings

// Advent candles and lectionary readings. Plain QtQuick (no Plasma imports),
// so it can run in plasmoidviewer, Plasma Bigscreen or plain `qml`.
FocusScope {
    id: root

    // Override for testing/screenshots. null = use the real clock.
    property var testDate: null
    readonly property var now: testDate ? testDate : clock.now

    readonly property var season: Advent.seasonState(now)
    property int pageIndex: Advent.pageIndex(season.reading)
    readonly property string pageKey: Advent.PAGES[pageIndex]
    readonly property var page: Readings.get(season.cycle, pageKey, Advent.WEEKS)
    readonly property bool viewingToday: pageKey === season.reading
                                         || (season.phase === "before" && pageKey === "week1")

    implicitWidth: 1100
    implicitHeight: 460

    // Midnight refresh. The timer re-reads the clock each minute.
    QtObject {
        id: clock
        property var now: new Date()
    }
    Timer {
        interval: 60 * 1000; running: true; repeat: true
        onTriggered: {
            var before = Advent.seasonState(clock.now).reading
            clock.now = new Date()
            if (Advent.seasonState(clock.now).reading !== before)
                root.pageIndex = Advent.pageIndex(Advent.seasonState(clock.now).reading)
        }
    }

    function go(delta) {
        pageIndex = Math.max(0, Math.min(Advent.PAGES.length - 1, pageIndex + delta))
    }
    function goToday() {
        pageIndex = season.phase === "before" ? 0 : Advent.pageIndex(season.reading)
    }

    focus: true
    activeFocusOnTab: true
    Keys.onLeftPressed: go(-1)
    Keys.onRightPressed: go(1)
    Keys.onReturnPressed: goToday()
    Keys.onEnterPressed: goToday()
    Keys.onEscapePressed: goToday()

    readonly property real u: Math.min(width / 1100, height / 460)
    readonly property color ink: "#f4efe6"
    readonly property color dim: "#b9b0c9"
    readonly property color gold: "#ffd479"

    function waxColor(c) { return c === "pink" ? "#d9769f" : "#6b3fa0" }

    Rectangle {
        anchors.fill: parent
        radius: 24 * root.u
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#1b1433" }
            GradientStop { position: 1.0; color: "#0d0a1c" }
        }
        border.width: root.activeFocus ? Math.max(2, 3 * root.u) : 0
        border.color: root.gold
    }

    // Left: candles
    Item {
        id: candlePane
        anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
        width: parent.width * 0.44
        anchors.margins: 28 * root.u

        Row {
            id: candleRow
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: statusText.top
            anchors.bottomMargin: 46 * root.u
            spacing: 22 * root.u

            Repeater {
                model: 5
                // Order: Hope, Peace, [Christ in the centre], Joy, Love
                delegate: Item {
                  id: cell
                  width: 44 * root.u
                  height: 250 * root.u
                  Candle {
                    anchors.bottom: parent.bottom
                    readonly property int slot: index
                    readonly property bool isChrist: slot === 2
                    readonly property int weekNo: slot < 2 ? slot + 1 : slot // slots 3,4 -> weeks 3,4
                    width: 44 * root.u
                    height: (isChrist ? 250 : 190) * root.u
                    wax: isChrist ? "#f3eee2" : root.waxColor(Advent.WEEKS[weekNo - 1].color)
                    lit: isChrist ? root.season.christLit : root.season.litCount >= weekNo
                    selected: isChrist ? (root.pageKey === "eve" || root.pageKey === "day")
                                       : root.pageKey === "week" + weekNo
                    today: !isChrist && root.season.phase === "advent" && root.season.week === weekNo
                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -10 * root.u
                        onClicked: { root.pageIndex = isChrist ? 4 : weekNo - 1; root.forceActiveFocus() }
                    }
                  }
                }
            }
        }

        Text {
            id: statusText
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            color: root.dim
            font.pixelSize: 22 * root.u
            text: {
                var s = root.season
                if (s.phase === "before")
                    return s.daysToAdvent === 1 ? "Advent begins tomorrow"
                         : s.daysToAdvent === 0 ? "Advent begins today"
                         : "Advent begins in " + s.daysToAdvent + " days"
                if (s.phase === "advent")
                    return s.daysToChristmas === 0 ? "Christmas Day"
                         : s.daysToChristmas === 1 ? "1 day until Christmas"
                         : s.daysToChristmas + " days until Christmas"
                return "Merry Christmas"
            }
        }
    }

    // Right: readings
    Item {
        anchors { left: candlePane.right; right: parent.right; top: parent.top; bottom: parent.bottom }
        anchors.margins: 28 * root.u
        anchors.leftMargin: 12 * root.u

        Column {
            anchors.fill: parent
            spacing: 10 * root.u

            Text {
                width: parent.width
                color: root.gold
                font.pixelSize: 20 * root.u
                font.letterSpacing: 2 * root.u
                font.capitalization: Font.AllUppercase
                elide: Text.ElideRight
                text: root.page.theme + (root.season.cycle ? "  ·  Year " + root.season.cycle : "")
            }
            Text {
                width: parent.width
                color: root.ink
                font.pixelSize: 38 * root.u
                font.bold: true
                wrapMode: Text.WordWrap
                text: root.page.title
            }
            Text {
                visible: !root.viewingToday
                color: root.dim
                font.pixelSize: 18 * root.u
                text: "Press OK to return to today"
            }
            Item { width: 1; height: 4 * root.u }

            Repeater {
                model: [
                    { k: "First reading", v: root.page.first },
                    { k: "Psalm", v: root.page.psalm },
                    { k: "Second reading", v: root.page.second },
                    { k: "Gospel", v: root.page.gospel }
                ]
                delegate: Row {
                    width: parent.width
                    spacing: 14 * root.u
                    Text {
                        width: 190 * root.u
                        color: root.dim
                        font.pixelSize: 22 * root.u
                        text: modelData.k
                    }
                    Text {
                        width: parent.width - 204 * root.u
                        color: root.ink
                        font.pixelSize: 26 * root.u
                        wrapMode: Text.WordWrap
                        text: modelData.v
                    }
                }
            }

            Item { width: 1; height: 8 * root.u }
            Text {
                width: parent.width
                color: root.ink
                opacity: 0.92
                font.pixelSize: 22 * root.u
                font.italic: true
                wrapMode: Text.WordWrap
                maximumLineCount: 4
                elide: Text.ElideRight
                text: "“" + root.page.verse + "” — " + root.page.verseRef
            }
        }
    }
}
