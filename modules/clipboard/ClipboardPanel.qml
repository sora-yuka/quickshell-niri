import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config
import qs.services

// Clipboard history picker. Type to filter, Enter copies, Delete (with an
// empty search) or the trash button removes an entry.
Overlay {
    id: panel

    namespace: "clipboard"
    topMargin: Theme.topMargin
    cardWidth: Theme.searchWidth
    cardHeight: col.implicitHeight + Theme.cardPadding * 2

    Behavior on cardHeight {
        NumberAnimation { duration: 140 * Theme.motion; easing.type: Easing.OutCubic; }
    }

    onCloseRequested: Panels.close()
    Component.onCompleted: Clipboard.refresh()

    readonly property var results: {
        const q = field.text.toLowerCase().trim()
        return q === "" ? Clipboard.entries
            : Clipboard.entries.filter(e => e.text.toLowerCase().includes(q))
    }

    function copyAndClose(entry) {
        if (!entry) return
        Clipboard.copy(entry)
        Panels.close()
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
            placeholder: "Search clipboard..."

            onTextChanged: list.currentIndex = 0
            onDown: list.incrementCurrentIndex()
            onUp: list.decrementCurrentIndex()
            onCancelled: panel.closeRequested()
            onAccepted: panel.copyAndClose(panel.results[list.currentIndex])
            onDeleted: if (panel.results[list.currentIndex]) Clipboard.remove(panel.results[list.currentIndex])
        }

        ListView {
            id: list
            Layout.fillWidth: true
            Layout.preferredHeight: Math.min(contentHeight, Theme.clipVisibleRows * (Theme.rowHeight + spacing))
            visible: count > 0
            clip: true
            spacing: 4
            model: panel.results
            boundsBehavior: Flickable.StopAtBounds

            highlightMoveDuration: Theme.fastMs
            highlight: Rectangle { radius: Theme.rowRadius; color: Theme.highlight; }

            delegate: Item {
                id: row
                required property var modelData
                required property int index

                width: ListView.view.width
                height: Theme.rowHeight

                MouseArea {
                    id: rowMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: list.currentIndex = row.index
                    onClicked: panel.copyAndClose(row.modelData)
                }

                RowLayout {
                    anchors { fill: parent; leftMargin: Theme.rowPadding; rightMargin: Theme.rowPadding; }
                    spacing: Theme.rowSpacing

                    Text {
                        Layout.preferredWidth: Theme.iconSize
                        horizontalAlignment: Text.AlignHCenter
                        text: row.modelData.image ? "" : ""
                        color: Theme.textDim
                        font { family: Theme.iconFont; pixelSize: Theme.fontSize + 2; }
                    }

                    Text {
                        Layout.fillWidth: true
                        text: row.modelData.text
                        elide: Text.ElideRight
                        maximumLineCount: 1
                        textFormat: Text.PlainText
                        color: Theme.text
                        font { family: Theme.font; pixelSize: Theme.resultFontSize; }
                    }

                    Text {
                        visible: rowMouse.containsMouse || row.ListView.isCurrentItem
                        text: ""
                        color: trashMouse.containsMouse ? Theme.text : Theme.textFaint
                        font { family: Theme.iconFont; pixelSize: Theme.fontSize; }

                        MouseArea {
                            id: trashMouse
                            anchors { fill: parent; margins: -8; }
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Clipboard.remove(row.modelData)
                        }
                    }
                }
            }
        }

        Text {
            Layout.fillWidth: true
            Layout.bottomMargin: 8
            visible: list.count === 0
            horizontalAlignment: Text.AlignHCenter
            text: Clipboard.entries.length === 0 ? "Clipboard history is empty" : "No matches"
            color: Theme.textFaint
            font { family: Theme.font; pixelSize: Theme.fontSize; }
        }
    }
}
