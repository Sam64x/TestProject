import QtQuick 2.11
import QtQuick.Controls 2.1

Item {
    id: root

    property int value: 0
    property int count: 60
    property int refreshToken: 0
    property color activeColor: "#1F1F1F"
    property color inactiveColor: "#7C7C7C"

    signal valueRequested(int value)

    readonly property int normalizedValue: {
        if (count <= 0) {
            return 0
        }
        var result = value % count
        return result < 0 ? result + count : result
    }

    ListView {
        id: view
        anchors.fill: parent
        clip: true
        interactive: false
        model: root.count > 0 ? root.count * 3 : 0
        snapMode: ListView.NoSnap
        highlightMoveDuration: 0
        highlightResizeDuration: 0

        delegate: Label {
            width: view.width
            height: view.height / 5
            text: {
                var n = index % root.count
                return (n < 10 ? "0" : "") + n
            }
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            color: (index % root.count) === root.normalizedValue ? root.activeColor : root.inactiveColor
            font.pixelSize: 20
            font.bold: (index % root.count) === root.normalizedValue
        }
    }

    function requestCentering() {
        centerAttempts = 0
        centerTimer.restart()
    }

    property int centerAttempts: 0

    Timer {
        id: centerTimer
        interval: 1
        repeat: false
        onTriggered: {
            if (root.count <= 0 || root.width <= 0 || root.height <= 0 || view.count <= 0) {
                if (root.centerAttempts < 10) {
                    root.centerAttempts += 1
                    centerTimer.restart()
                }
                return
            }

            if (view.forceLayout !== undefined) {
                view.forceLayout()
            }
            view.positionViewAtIndex(root.count + root.normalizedValue, ListView.Center)
            Qt.callLater(function() {
                view.positionViewAtIndex(root.count + root.normalizedValue, ListView.Center)
            })
        }
    }

    onValueChanged: requestCentering()
    onCountChanged: requestCentering()
    onWidthChanged: requestCentering()
    onHeightChanged: requestCentering()
    onRefreshTokenChanged: requestCentering()
    Component.onCompleted: requestCentering()

    Item {
        anchors.fill: parent
        z: 2

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.NoButton
            onWheel: {
                if (root.count <= 0) {
                    return
                }
                var delta = wheel.angleDelta && wheel.angleDelta.y !== undefined ? wheel.angleDelta.y : wheel.delta
                if (delta === 0) {
                    return
                }
                var step = delta > 0 ? -1 : 1
                var nextValue = (root.normalizedValue + step + root.count) % root.count
                root.valueRequested(nextValue)
                wheel.accepted = true
            }
        }

        MouseArea {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.verticalCenter
            onClicked: {
                if (root.count > 0) {
                    root.valueRequested((root.normalizedValue + root.count - 1) % root.count)
                }
            }
        }

        MouseArea {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.verticalCenter
            anchors.bottom: parent.bottom
            onClicked: {
                if (root.count > 0) {
                    root.valueRequested((root.normalizedValue + 1) % root.count)
                }
            }
        }
    }
}
