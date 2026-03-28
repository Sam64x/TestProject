import QtQuick 2.11
import QtQml 2.3
import QtQuick.Controls 2.5
import QtQuick.Layouts 1.3
import QtQuick.Window 2.11

TextField {
    id: root

    property int hour: 12
    property int minute: 0
    property int second: 0
    readonly property string timeString:
        (hour < 10 ? "0" : "") + hour + ":" +
        (minute < 10 ? "0" : "") + minute + ":" +
        (second < 10 ? "0" : "") + second

    signal accepted(int hour, int minute, int second)
    signal canceled()

    hoverEnabled: true
    text: timeString
    placeholderText: "HH:MM:SS"
    inputMask: "99:99:99;_"
    selectByMouse: true
    implicitHeight: 56
    implicitWidth: 220
    rightPadding: 38
    leftPadding: 12
    font.pixelSize: 17
    color: "#212121"


    background: Rectangle {
        radius: 8
        color: "#FAFAFA"
        border.width: root.activeFocus || pickerPopup.visible ? 2 : 1
        border.color: root.activeFocus || pickerPopup.visible
                      ? "#3F51B5"
                      : (root.hovered ? "#9E9E9E" : "#BDBDBD")
    }

    onEditingFinished: {
        var match = /^(\d{2}):(\d{2}):(\d{2})$/.exec(text)
        if (!match) {
            text = timeString
            return
        }

        var parsedHour = Number(match[1])
        var parsedMinute = Number(match[2])
        var parsedSecond = Number(match[3])
        if (parsedHour > 23 || parsedMinute > 59 || parsedSecond > 59) {
            text = timeString
            return
        }

        hour = parsedHour
        minute = parsedMinute
        second = parsedSecond
        accepted(hour, minute, second)
    }

    Rectangle {
        width: 28
        height: 28
        radius: 14
        anchors.right: parent.right
        anchors.rightMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        color: popupTap.pressed ? "#DCE2F8" : "transparent"

        Label {
            anchors.centerIn: parent
            text: "v"
            color: pickerPopup.visible ? "#3F51B5" : "#757575"
            font.pixelSize: 12
        }

        MouseArea {
            id: popupTap
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.forceActiveFocus()
                pickerPopup.open()
            }
        }
    }

    Keys.onPressed: {
        if (event.key === Qt.Key_F4 || (event.key === Qt.Key_Down && (event.modifiers & Qt.AltModifier))) {
            pickerPopup.open()
            event.accepted = true
        }
    }

    Popup {
        id: pickerPopup
        parent: root.Window.window ? root.Window.window.contentItem : root
        width: 312
        height: 290
        modal: false
        focus: true
        padding: 0
        enter: Transition {}
        exit: Transition {}
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent

        property int draftHour: root.hour
        property int draftMinute: root.minute
        property int draftSecond: root.second

        x: {
            if (!parent) {
                return 0
            }
            var point = root.mapToItem(parent, 0, root.height + 8)
            var maxX = Math.max(8, parent.width - width - 8)
            return Math.max(8, Math.min(point.x, maxX))
        }

        y: {
            if (!parent) {
                return 0
            }
            var point = root.mapToItem(parent, 0, root.height + 8)
            return (point.y + height > parent.height - 8)
                    ? Math.max(8, point.y - root.height - height - 8)
                    : point.y
        }

        onAboutToShow: {
            draftHour = root.hour
            draftMinute = root.minute
            draftSecond = root.second
        }

        onClosed: root.forceActiveFocus()

        background: Rectangle {
            radius: 12
            color: "#FFFFFF"
            border.width: 1
            border.color: "#DDDDDD"
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 12

            Label {
                text: qsTr("Select time")
                font.pixelSize: 15
                color: "#616161"
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 8
                color: "#F6F8FC"
                border.width: 1
                border.color: "#E4E9F2"

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 8
                    spacing: 6

                    WheelPicker {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        count: 24
                        value: pickerPopup.draftHour
                        onValueChanged: pickerPopup.draftHour = value
                    }

                    Label {
                        text: ":"
                        font.pixelSize: 26
                        color: "#5C6BC0"
                        Layout.alignment: Qt.AlignVCenter
                    }

                    WheelPicker {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        count: 60
                        value: pickerPopup.draftMinute
                        onValueChanged: pickerPopup.draftMinute = value
                    }

                    Label {
                        text: ":"
                        font.pixelSize: 26
                        color: "#5C6BC0"
                        Layout.alignment: Qt.AlignVCenter
                    }

                    WheelPicker {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        count: 60
                        value: pickerPopup.draftSecond
                        onValueChanged: pickerPopup.draftSecond = value
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Item {
                    Layout.fillWidth: true
                }

                Button {
                    text: qsTr("Cancel")
                    flat: true
                    onClicked: {
                        pickerPopup.close()
                        root.canceled()
                    }
                }

                Button {
                    text: qsTr("OK")
                    onClicked: {
                        root.hour = pickerPopup.draftHour
                        root.minute = pickerPopup.draftMinute
                        root.second = pickerPopup.draftSecond
                        pickerPopup.close()
                        root.accepted(root.hour, root.minute, root.second)
                    }
                }
            }
        }
    }
}
