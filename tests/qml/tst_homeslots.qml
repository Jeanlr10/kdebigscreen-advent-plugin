// Run: HOMESLOTS_QML=/path/to/.../indicators qmltestrunner -input tests/qml
// (see tests/run-qml-tests.sh)
import QtQuick
import QtTest
import HomeSlotsUnderTest

TestCase {
    id: tc
    name: "HomeSlots"
    width: 800; height: 200; visible: true; when: windowShown

    ListModel {
        id: model
    }
    Item { id: host; anchors.fill: parent
        HomeSlots {
            id: slots
            model: model
            unit: 20
            onNavigatedPastEnd: pastEnd++
            onMoved: moves++
            property int pastEnd: 0
            property int moves: 0
        }
        Item { id: neighbour; focus: false; activeFocusOnTab: true }
    }

    function init() {
        model.clear()
        model.append({ slotId: "a", mainScript: Qt.resolvedUrl("slotA/main.qml") })
        model.append({ slotId: "b", mainScript: Qt.resolvedUrl("slotB/main.qml") })
        slots.currentIndex = 0; slots.pastEnd = 0; slots.moves = 0
        tryCompare(slots, "count", 2)
    }

    function test_loadsAndPassesUnit() {
        tryCompare(slots, "count", 2)
        verify(slots.visible)
        slots.forceActiveFocus()
        compare(slots.currentIndex, 0)
        // The unit property was pushed into the slot by the host and stays reactively bound.
        tryVerify(function() { return findSlot(0) !== null })
        compare(findSlot(0).unit, 20)
        slots.unit = 24
        compare(findSlot(0).unit, 24)
        slots.unit = 20
    }

    function test_tabAndBacktab() {
        slots.forceActiveFocus()
        tryVerify(function() { return findSlot(0) && findSlot(0).activeFocus })
        keyClick(Qt.Key_Tab)
        compare(slots.currentIndex, 1)
        tryVerify(function() { return findSlot(1).activeFocus })
        keyClick(Qt.Key_Tab)
        compare(slots.pastEnd, 1)
        keyClick(Qt.Key_Backtab)
        compare(slots.currentIndex, 0)
        tryVerify(function() { return findSlot(0).activeFocus })
    }

    function findSlot(i) {
        // Loader items live inside the repeater delegates.
        var found = []
        function walk(it) {
            if (it.presses !== undefined) found.push(it)
            for (var k = 0; k < it.children.length; ++k) walk(it.children[k])
        }
        walk(slots)
        return found.length > i ? found[i] : null
    }

    function test_leftRightAndEdges() {
        slots.forceActiveFocus()
        tryVerify(function() { return findSlot(0) && findSlot(0).activeFocus })
        keyClick(Qt.Key_Right)
        compare(slots.currentIndex, 1)
        tryVerify(function() { return findSlot(1).activeFocus })
        compare(slots.moves, 1)
        keyClick(Qt.Key_Right)                 // past the last slot
        compare(slots.pastEnd, 1)
        compare(slots.currentIndex, 1)
        keyClick(Qt.Key_Left)
        compare(slots.currentIndex, 0)
        tryVerify(function() { return findSlot(0).activeFocus })
        keyClick(Qt.Key_Left)                  // at the start: not consumed
        compare(slots.currentIndex, 0)
    }

    function test_slotKeysStayWithSlot() {
        slots.forceActiveFocus()
        tryVerify(function() { return findSlot(0).activeFocus })
        keyClick(Qt.Key_Return)
        compare(findSlot(0).presses, 1)
        compare(findSlot(1).presses, 0)
    }

    function test_hiddenWhenEmpty() {
        model.clear()
        compare(slots.count, 0)
        verify(!slots.visible)
    }
}
