import QtQuick
FocusScope {
    property real unit: 0
    property int presses: 0
    implicitWidth: 200; implicitHeight: 60; focus: true
    Keys.onReturnPressed: presses++
}
