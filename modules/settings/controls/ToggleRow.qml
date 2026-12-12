import QtQuick

SettingRow {
    id: root

    property bool checked: false
    signal toggled()

    Switch {
        checked: root.checked
        onToggled: root.toggled()
    }
}
