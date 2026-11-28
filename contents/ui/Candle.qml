import QtQuick

// One candle with an animated flame. Sized from its own height, so the parent
// only sets width/height.
Item {
    id: root

    property bool lit: false
    property color wax: "#6b3fa0"
    property string label: ""
    property bool selected: false
    property bool today: false

    readonly property real flameH: height * 0.2

    // Selection ring: gives clear focus feedback on a TV.
    Rectangle {
        anchors.fill: parent
        anchors.margins: -width * 0.12
        radius: width * 0.3
        color: "transparent"
        border.width: root.selected ? Math.max(3, root.width * 0.05) : 0
        border.color: "#ffffff"
        opacity: root.selected ? 0.9 : 0
        Behavior on opacity { NumberAnimation { duration: 150 } }
    }

    // Glow: stacked translucent circles (robust on every render backend).
    Item {
        id: glow
        visible: root.lit
        x: root.width / 2
        y: root.flameH * 0.9
        SequentialAnimation on opacity {
            running: root.lit
            loops: Animation.Infinite
            NumberAnimation { from: 0.75; to: 1.0; duration: 700; easing.type: Easing.InOutSine }
            NumberAnimation { to: 0.75; duration: 900; easing.type: Easing.InOutSine }
        }
        Repeater {
            model: 6
            Rectangle {
                readonly property real d: root.width * (0.9 + index * 0.55)
                width: d; height: d; radius: d / 2
                x: -d / 2; y: -d / 2
                color: "#ffb340"
                opacity: 0.07
            }
        }
    }

    // Candle body
    Rectangle {
        id: body
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width
        height: parent.height - root.flameH * 1.4
        radius: width * 0.12
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: Qt.darker(root.wax, 1.35) }
            GradientStop { position: 0.4; color: Qt.lighter(root.wax, 1.15) }
            GradientStop { position: 1.0; color: Qt.darker(root.wax, 1.5) }
        }
        opacity: root.lit ? 1 : 0.65
        Behavior on opacity { NumberAnimation { duration: 400 } }
    }

    // Wick
    Rectangle {
        width: Math.max(2, root.width * 0.05)
        height: root.flameH * 0.4
        color: "#222"
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: body.top
    }

    // Flame
    Item {
        id: flame
        visible: root.lit
        width: root.width * 0.34
        height: root.flameH
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: body.top
        anchors.bottomMargin: root.flameH * 0.3
        transformOrigin: Item.Bottom

        Rectangle { // outer
            anchors.fill: parent
            radius: width / 2
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#ffe9a8" }
                GradientStop { position: 0.6; color: "#ffa733" }
                GradientStop { position: 1.0; color: "#e8561c" }
            }
        }
        Rectangle { // inner
            width: parent.width * 0.45
            height: parent.height * 0.5
            radius: width / 2
            color: "#fffbe8"
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: parent.height * 0.06
        }

        SequentialAnimation on scale {
            running: root.lit
            loops: Animation.Infinite
            NumberAnimation { to: 1.08; duration: 260; easing.type: Easing.InOutSine }
            NumberAnimation { to: 0.93; duration: 340; easing.type: Easing.InOutSine }
            NumberAnimation { to: 1.03; duration: 220; easing.type: Easing.InOutSine }
        }
        SequentialAnimation on rotation {
            running: root.lit
            loops: Animation.Infinite
            NumberAnimation { to: 3; duration: 480; easing.type: Easing.InOutSine }
            NumberAnimation { to: -3; duration: 620; easing.type: Easing.InOutSine }
        }
    }

    // Small marker under the candle for "today"
    Rectangle {
        visible: root.today
        width: root.width * 0.25; height: width; radius: width / 2
        color: "#ffd479"
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.bottom
        anchors.topMargin: root.width * 0.18
    }
}
