import QtQuick
import qs.config
import qs.services

// Row of session actions, shown inside the bar's notch.
// Arrows / Tab move, Enter runs, Esc closes.
FocusScope {
    id: menu

    property int currentIndex: 0

    implicitWidth: row.implicitWidth + Theme.powerPadding * 2
    implicitHeight: row.implicitHeight + Theme.powerPadding

    function move(step) {
        const n = Session.actions.length
        currentIndex = (currentIndex + step + n) % n
    }

    function trigger(index) {
        Panels.close()
        Session.run(Session.actions[index].id)
    }

    Keys.onEscapePressed: Panels.close()
    Keys.onLeftPressed: move(-1)
    Keys.onRightPressed: move(1)
    Keys.onTabPressed: move(1)
    Keys.onBacktabPressed: move(-1)
    Keys.onReturnPressed: trigger(currentIndex)
    Keys.onEnterPressed: trigger(currentIndex)

    Row {
        id: row
        anchors.centerIn: parent
        spacing: Theme.powerSpacing

        Repeater {
            model: Session.actions

            PowerButton {
                required property var modelData
                required property int index
                label: modelData.label
                glyph: modelData.glyph
                current: menu.currentIndex === index
                onHovered: menu.currentIndex = index
                onClicked: menu.trigger(index)
            }
        }
    }
}
