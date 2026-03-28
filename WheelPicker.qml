import QtQuick 2.11
import QtQuick.Controls 2.1

Item {
    id: root

    property int value: 0
    property int count: 60
    property color activeColor: "#1F1F1F"
    property color inactiveColor: "#7C7C7C"

    ListView {
        id: view
        anchors.fill: parent
        clip: true
        interactive: false
        model: root.count * 3
        snapMode: ListView.NoSnap
        highlightMoveDuration: 0
        highlightResizeDuration: 0

        delegate: Label {
            width: view.width
            height: view.height / 5
            text: (index % root.count < 10 ? "0" : "") + (index % root.count)
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            color: (index % root.count) === root.value ? root.activeColor : root.inactiveColor
            font.pixelSize: 20
            font.bold: (index % root.count) === root.value
        }
    }

    onValueChanged: view.positionViewAtIndex(root.count + root.value, ListView.Center)
    Component.onCompleted: view.positionViewAtIndex(root.count + root.value, ListView.Center)
    onHeightChanged: view.positionViewAtIndex(root.count + root.value, ListView.Center)

    Item {
        anchors.fill: parent
        z: 2

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.NoButton
            onWheel: {
                var delta = wheel.angleDelta && wheel.angleDelta.y !== undefined ? wheel.angleDelta.y : wheel.delta
                if (delta === 0) {
                    return
                }
                root.value = (root.value + (delta > 0 ? root.count - 1 : 1)) % root.count
                wheel.accepted = true
            }
        }

        MouseArea {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.verticalCenter
            onClicked: root.value = (root.value + root.count - 1) % root.count
        }

        MouseArea {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.verticalCenter
            anchors.bottom: parent.bottom
            onClicked: root.value = (root.value + 1) % root.count
        }
    }
}
