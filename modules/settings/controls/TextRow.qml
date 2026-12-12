import QtQuick

SettingRow {
    id: root

    property alias value: field.value
    property alias placeholder: field.placeholder
    signal edited(string value)

    TextField {
        id: field
        onEdited: v => root.edited(v)
    }
}
