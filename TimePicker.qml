import QtQuick 2.11
import QtQml 2.3
import QtQuick.Controls 2.4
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
    property bool suppressPopupOpen: false

    function blurField() {
        root.focus = false
        if (root.Window.window && root.Window.window.contentItem) {
            root.Window.window.contentItem.forceActiveFocus(Qt.OtherFocusReason)
        }
    }

    hoverEnabled: true
    placeholderText: "HH:MM:SS"
    inputMask: "99:99:99;_"
    selectByMouse: true
    implicitHeight: 56
    implicitWidth: 22
    rightPadding: 12
    leftPadding: 12
    font.pixelSize: 17
    color: "#212121"

    Binding {
        target: root
        property: "text"
        value: root.timeString
        when: !root.activeFocus
    }

    onActiveFocusChanged: {
        if (activeFocus && !popup.visible && !suppressPopupOpen) {
            popup.open()
        }
    }

    background: Rectangle {
        radius: 8
        color: "#FAFAFA"
        border.width: root.activeFocus || popup.visible ? 2 : 1
        border.color: root.activeFocus || popup.visible ? "#3F51B5" : (root.hovered ? "#9E9E9E" : "#BDBDBD")
    }

    onEditingFinished: {
        var parts = text.split(":")
        if (parts.length !== 3) {
            text = timeString
            return
        }

        var nextHour = Number(parts[0])
        var nextMinute = Number(parts[1])
        var nextSecond = Number(parts[2])
        var valid = !isNaN(nextHour) && !isNaN(nextMinute) && !isNaN(nextSecond)
                    && nextHour >= 0 && nextHour <= 23
                    && nextMinute >= 0 && nextMinute <= 59
                    && nextSecond >= 0 && nextSecond <= 59

        if (!valid) {
            text = timeString
            return
        }

        hour = nextHour
        minute = nextMinute
        second = nextSecond
        accepted(hour, minute, second)
    }

    Keys.onPressed: {
        if (event.key === Qt.Key_F4 || (event.key === Qt.Key_Down && (event.modifiers & Qt.AltModifier))) {
            popup.open()
            event.accepted = true
        }
    }

    Popup {
        id: popup
        parent: root.Window.window ? root.Window.window.contentItem : root
        width: root.width
        height: 290
        modal: false
        focus: false
        padding: 0
        enter: Transition {}
        exit: Transition {}
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

        property int draftHour: root.hour
        property int draftMinute: root.minute
        property int draftSecond: root.second
        property int wheelSyncToken: 0
        property bool acceptedByOk: false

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
            acceptedByOk = false
            draftHour = root.hour
            draftMinute = root.minute
            draftSecond = root.second
        }
        onAboutToHide: {
            root.suppressPopupOpen = true
        }

        onOpened: wheelSyncToken += 1
        onClosed: {
            if (!acceptedByOk) {
                root.canceled()
            }
            root.blurField()
            Qt.callLater(function() { root.suppressPopupOpen = false })
        }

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
                        value: popup.draftHour
                        refreshToken: popup.wheelSyncToken
                        onValueRequested: popup.draftHour = value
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
                        value: popup.draftMinute
                        refreshToken: popup.wheelSyncToken
                        onValueRequested: popup.draftMinute = value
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
                        value: popup.draftSecond
                        refreshToken: popup.wheelSyncToken
                        onValueRequested: popup.draftSecond = value
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Button {
                    text: qsTr("Время сейчас")
                    flat: true
                    onClicked: {
                        var now = new Date()
                        popup.draftHour = now.getHours()
                        popup.draftMinute = now.getMinutes()
                        popup.draftSecond = now.getSeconds()
                        popup.wheelSyncToken += 1
                    }
                }

                Item {
                    Layout.fillWidth: true
                }

                Button {
                    text: qsTr("Cancel")
                    flat: true
                    onClicked: {
                        popup.close()
                    }
                }

                Button {
                    text: qsTr("OK")
                    onClicked: {
                        popup.acceptedByOk = true
                        root.hour = popup.draftHour
                        root.minute = popup.draftMinute
                        root.second = popup.draftSecond
                        popup.close()
                        root.accepted(root.hour, root.minute, root.second)
                    }
                }
            }
        }
    }
}
