import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    // A big-screen tile: always show the full view, never a compact icon.
    preferredRepresentation: fullRepresentation

    Layout.minimumWidth: 640
    Layout.minimumHeight: 280

    fullRepresentation: AdventView {
        // Take keyboard/remote focus when the tile is selected.
        focus: true
    }
}
