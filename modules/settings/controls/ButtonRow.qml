import QtQuick

SettingRow {
    id: root

    property alias text: button.text
    signal clicked()

    Button {
        id: button
        onClicked: root.clicked()
    }
}
