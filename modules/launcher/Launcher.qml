import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services

Overlay {
    id: launcher

    namespace: "launcher"
    topMargin: Theme.topMargin
    cardWidth: Theme.searchWidth
    cardHeight: col.implicitHeight + Theme.cardPadding * 2

    Behavior on cardHeight {
        NumberAnimation { duration: 140 * Theme.motion; easing.type: Easing.OutCubic; }
    }

    onCloseRequested: Panels.close()

    function runAndClose(item) {
        if (!item) return
        // Opening another panel replaces this one, so don't close afterwards.
        if (item.kind !== "panel") Panels.close()
        Apps.run(item, field.text)
    }

    ColumnLayout {
        id: col
        anchors {
            top: parent.top;
            left: parent.left;
            right: parent.right;
            margins: Theme.cardPadding;
        }
        spacing: 8

        SearchField {
            id: field
            Layout.fillWidth: true

            onTextChanged: list.currentIndex = 0
            onDown: list.incrementCurrentIndex()
            onUp: list.decrementCurrentIndex()
            onCancelled: launcher.closeRequested()
            onAccepted: launcher.runAndClose(list.model[list.currentIndex])
        }

        ListView {
            id: list
            Layout.fillWidth: true
            Layout.preferredHeight: contentHeight
            visible: count > 0
            interactive: false
            spacing: 4
            model: Apps.query(field.text)

            highlightMoveDuration: Theme.fastMs
            highlight: Rectangle { radius: Theme.rowRadius; color: Theme.highlight; }

            delegate: ResultRow {
                onClicked: launcher.runAndClose(modelData)
            }
        }
    }
}
