import QtQuick 2.11
import QtQuick.Controls 2.4
import QtQuick.Layouts 1.3

ApplicationWindow {
    id: window
    width: 1000
    height: 1000
    visible: true
    title: qsTr("Time Picker Demo")

    Rectangle {
        anchors.fill: parent
        color: "#F3F4F8"
    }

    ColumnLayout {
        anchors.centerIn: parent
        width: Math.min(parent.width - 32, 360)
        spacing: 14

        Label {
            text: qsTr("Pick Time")
            font.pixelSize: 24
            color: "#263238"
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
        }

        TimePicker {
            id: picker
            Layout.fillWidth: true
            hour: 9
            minute: 30
            second: 15
        }

        Label {
            text: qsTr("Selected: %1").arg(picker.timeString)
            color: "#546E7A"
            font.pixelSize: 14
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
        }
    }
}
