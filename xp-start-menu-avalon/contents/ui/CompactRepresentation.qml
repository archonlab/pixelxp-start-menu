import QtQuick 2.15
import QtQuick.Layouts 1.15

import org.kde.plasma.plasmoid 2.0
import org.kde.plasma.core 2.0 as PlasmaCore

Item {
    id: root

    readonly property bool vertical:
        plasmoid.formFactor === PlasmaCore.Types.Vertical

    property QtObject dashWindow: null

    implicitWidth: vertical ? 42 : 104
    implicitHeight: 36

    Layout.minimumWidth: vertical ? 36 : 90
    Layout.preferredWidth: vertical ? 42 : 104
    Layout.maximumWidth: vertical ? 48 : 130

    Layout.minimumHeight: 30
    Layout.preferredHeight: 36
    Layout.maximumHeight: units.iconSizeHints.panel

    Image {
        id: startImage

        anchors.fill: parent

        source: "../images/start_menu.png"

        fillMode: Image.Stretch
        smooth: true
        mipmap: true

        opacity: mouseArea.pressed ? 0.86
                 : mouseArea.containsMouse ? 1.0
                 : 0.96
    }

    Rectangle {
        anchors.fill: parent
        color: mouseArea.pressed ? "#22000000" : "transparent"
    }

    MouseArea {
        id: mouseArea

        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton
        cursorShape: Qt.PointingHandCursor

        onClicked: {
            dashWindow.visible = !dashWindow.visible
        }
    }

    Component.onCompleted: {
        dashWindow = Qt.createQmlObject(
            "MenuRepresentation {}",
            root
        )

        plasmoid.activated.connect(function() {
            dashWindow.visible = !dashWindow.visible
        })
    }
}
