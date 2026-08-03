/***************************************************************************
 *   Copyright (C) 2014 by Weng Xuetian <wengxt@gmail.com>
 *   Copyright (C) 2013-2017 by Eike Hein <hein@kde.org>                   *
 *                                                                         *
 *   This program is free software; you can redistribute it and/or modify  *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This program is distributed in the hope that it will be useful,       *
 *   but WITHOUT ANY WARRANTY; without even the implied warranty of        *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the         *
 *   GNU General Public License for more details.                          *
 *                                                                         *
 *   You should have received a copy of the GNU General Public License     *
 *   along with this program; if not, write to the                         *
 *   Free Software Foundation, Inc.,                                       *
 *   51 Franklin Street, Fifth Floor, Boston, MA  02110-1301  USA .        *
 ***************************************************************************/

import QtQuick 2.4
import QtQuick.Layouts 1.1
import org.kde.plasma.plasmoid 2.0
import org.kde.plasma.core 2.0 as PlasmaCore
import org.kde.plasma.components 2.0 as PlasmaComponents

import org.kde.plasma.extras 2.0 as PlasmaExtras

import org.kde.plasma.private.kicker 0.1 as Kicker
import org.kde.kcoreaddons 1.0 as KCoreAddons // kuser
import org.kde.plasma.private.shell 2.0

import org.kde.kwindowsystem 1.0
import QtGraphicalEffects 1.0
import org.kde.kquickcontrolsaddons 2.0
import org.kde.plasma.private.quicklaunch 1.0


import QtQuick.Dialogs 1.2
PlasmaCore.Dialog {
    id: root

    objectName: "popupWindow"
    flags: Qt.WindowStaysOnTopHint
    location: PlasmaCore.Types.Floating
    hideOnWindowDeactivate: true

    property int iconSize: units.iconSizes.large
    property int iconSizeSide: units.iconSizes.medium
    property int cellWidth: units.gridUnit * 15
    property int cellWidthSide: units.gridUnit * 10
    property int cellHeight: iconSize +  ( Math.max(highlightItemSvg.margins.top + highlightItemSvg.margins.bottom,
                                                    highlightItemSvg.margins.left + highlightItemSvg.margins.right))
    property bool searching: (searchField.text != "")
    property bool allProgramsMode: false
    property int xpVisibleRows: 8
    property int xpHeaderHeight: 76
    property int xpFooterHeight: 48

    onVisibleChanged: {
        if (!visible) {
            reset();
        } else {
            var pos = popupPosition(width, height);
            x = pos.x;
            y = pos.y;
            requestActivate();
        }
    }

    onHeightChanged: {
        var pos = popupPosition(width, height);
        x = pos.x;
        y = pos.y;
    }

    onWidthChanged: {
        var pos = popupPosition(width, height);
        x = pos.x;
        y = pos.y;
    }

    onSearchingChanged: {
        if (searching) {
            pageList.model = runnerModel
            pageList.currentIndex = 0
        } else {
            pageList.model = rootModel.modelForRow(0)
            pageList.currentIndex = 0
        }
    }

    function reset() {
        allProgramsMode = false

        if (!searching) {
            pageList.model = rootModel.modelForRow(0)
            pageList.currentIndex = 0
        }

        searchBox.visible = false
        searchField.text = ""
        pageListScrollArea.focus = true

        if (pageList.currentItem && pageList.currentItem.itemGrid) {
            pageList.currentItem.itemGrid.currentIndex = -1
        }
    }


    function popupPosition(width, height) {
        var screenAvail = plasmoid.availableScreenRect;
        var screenGeom = plasmoid.screenGeometry;
        //QtBug - QTBUG-64115
        var screen = Qt.rect(screenAvail.x + screenGeom.x,
                             screenAvail.y + screenGeom.y,
                             screenAvail.width,
                             screenAvail.height);

        var offset = units.smallSpacing;

        // Fall back to bottom-left of screen area when the applet is on the desktop or floating.
        var x = offset;
        var y = screen.height - height - offset;
        var horizMidPoint;
        var vertMidPoint;
        var appletTopLeft;
        if (plasmoid.location === PlasmaCore.Types.BottomEdge) {
            horizMidPoint = screen.x + (screen.width / 2);
            appletTopLeft = parent.mapToGlobal(0, 0);
            x = (appletTopLeft.x < horizMidPoint) ? screen.x + offset : (screen.x + screen.width) - width - offset;
            y = screen.height - height - offset - panelSvg.margins.top;
        } else if (plasmoid.location === PlasmaCore.Types.TopEdge) {
            horizMidPoint = screen.x + (screen.width / 2);
            var appletBottomLeft = parent.mapToGlobal(0, parent.height);
            x = (appletBottomLeft.x < horizMidPoint) ? screen.x + offset : (screen.x + screen.width) - width - offset;
            y = parent.height + panelSvg.margins.bottom + offset;
        } else if (plasmoid.location === PlasmaCore.Types.LeftEdge) {
            vertMidPoint = screen.y + (screen.height / 2);
            appletTopLeft = parent.mapToGlobal(0, 0);
            x = parent.width + panelSvg.margins.right + offset;
            y = (appletTopLeft.y < vertMidPoint) ? screen.y + offset : (screen.y + screen.height) - height - offset;
        } else if (plasmoid.location === PlasmaCore.Types.RightEdge) {
            vertMidPoint = screen.y + (screen.height / 2);
            appletTopLeft = parent.mapToGlobal(0, 0);
            x = appletTopLeft.x - panelSvg.margins.left - offset - width;
            y = (appletTopLeft.y < vertMidPoint) ? screen.y + offset : (screen.y + screen.height) - height - offset;
        }

        return Qt.point(x, y);
    }


    FocusScope {
        id: contentRoot
        Layout.minimumWidth:  root.cellWidth + root.cellWidthSide + units.smallSpacing*3
        Layout.maximumWidth:  root.cellWidth + root.cellWidthSide + units.smallSpacing*3
        Layout.minimumHeight: root.xpHeaderHeight + (cellHeight * root.xpVisibleRows) + 44 + root.xpFooterHeight
        Layout.maximumHeight: root.xpHeaderHeight + (cellHeight * root.xpVisibleRows) + 44 + root.xpFooterHeight

        focus: true

        KCoreAddons.KUser {   id: kuser  }
        Logic {   id: logic }
        

        PlasmaCore.DataSource {
            id: pmEngine
            engine: "powermanagement"
            connectedSources: ["PowerDevil", "Sleep States"]
            function performOperation(what) {
                var service = serviceForSource("PowerDevil")
                var operation = service.operationDescription(what)
                service.startOperationCall(operation)
            }
        }

        PlasmaCore.DataSource {
            id: executable
            engine: "executable"
            connectedSources: []
            onNewData: {
                var exitCode = data["exit code"]
                var exitStatus = data["exit status"]
                var stdout = data["stdout"]
                var stderr = data["stderr"]
                exited(sourceName, exitCode, exitStatus, stdout, stderr)
                disconnectSource(sourceName)
            }
            function exec(cmd) {
                if (cmd) {
                    connectSource(cmd)
                }
            }
            signal exited(string cmd, int exitCode, int exitStatus, string stdout, string stderr)
        }

        PlasmaComponents.Highlight {
            id: delegateHighlight
            visible: false
            z: -1 // otherwise it shows ontop of the icon/label and tints them slightly
        }

        PlasmaExtras.Heading {
            id: dummyHeading
            visible: false
            width: 0
            level: 5
        }

        TextMetrics {
            id: headingMetrics
            font: dummyHeading.font
        }

        ActionMenu {
            id: actionMenu
            onActionClicked: visualParent.actionTriggered(actionId, actionArgument)
            onClosed: {
                if (pageList.currentItem) {
                    pageList.currentItem.itemGrid.currentIndex = -1;
                }
            }
        }

        Rectangle {
            anchors.fill: parent
            color: "#245edb"
            border.color: "#003399"
            border.width: 2
            z: -10
        }

        Rectangle {
            id: xpHeader
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            height: root.xpHeaderHeight
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#2c82e8" }
                GradientStop { position: 0.22; color: "#1f72dc" }
                GradientStop { position: 0.58; color: "#1761cf" }
                GradientStop { position: 1.0; color: "#0b45ae" }
            }

            Rectangle {
                anchors {
                    left: parent.left
                    right: parent.right
                    top: parent.top
                }
                height: 2
                color: "#8fc5ff"
                opacity: 0.75
            }

            Rectangle {
                anchors {
                    left: parent.left
                    right: parent.right
                    bottom: parent.bottom
                }
                height: 2
                color: "#063c9a"
                opacity: 0.8
            }
        }

        Rectangle {
            id: xpLeftPanelBg
            anchors.top: xpHeader.bottom
            anchors.left: parent.left
            anchors.right: sidePanel.left
            anchors.bottom: xpFooter.top
            color: "white"
            z: -5
        }

        Rectangle {
            id: xpRightPanelBg
            anchors.top: xpHeader.bottom
            anchors.left: sidePanel.left
            anchors.right: parent.right
            anchors.bottom: xpFooter.top
            color: "#d3e5fa"
            z: -5
        }

        Rectangle {
            id: xpColumnDivider
            anchors {
                top: xpHeader.bottom
                bottom: xpFooter.top
                left: sidePanel.left
            }
            width: 2
            color: "#88acd7"
            z: -3
        }

        Rectangle {
            id: xpFooter
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: root.xpFooterHeight
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#1f70d9" }
                GradientStop { position: 1.0; color: "#0848b0" }
            }
            z: -4

            Row {
                anchors {
                    right: parent.right
                    rightMargin: 12
                    verticalCenter: parent.verticalCenter
                }
                spacing: 10

                Rectangle {
                    width: 104
                    height: 38
                    color: logoffMouse.containsMouse ? "#3479d1" : "transparent"

                    Image {
                        width: 30
                        height: 30
                        anchors {
                            left: parent.left
                            verticalCenter: parent.verticalCenter
                        }
                        source: Qt.resolvedUrl("../images/logoff.png")
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        mipmap: true
                    }

                    Text {
                        anchors {
                            left: parent.left
                            leftMargin: 36
                            verticalCenter: parent.verticalCenter
                        }
                        text: "Log Off"
                        color: "white"
                        font.family: "Tahoma"
                        font.pixelSize: 14
                    }

                    MouseArea {
                        id: logoffMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: pmEngine.performOperation("lockScreen")
                    }
                }

                Rectangle {
                    width: 178
                    height: 38
                    color: shutdownMouse.containsMouse ? "#3479d1" : "transparent"

                    Image {
                        width: 30
                        height: 30
                        anchors {
                            left: parent.left
                            verticalCenter: parent.verticalCenter
                        }
                        source: Qt.resolvedUrl("../images/shutdown.svg")
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        mipmap: true
                    }

                    Text {
                        anchors {
                            left: parent.left
                            leftMargin: 36
                            verticalCenter: parent.verticalCenter
                        }
                        text: "Turn Off Computer"
                        color: "white"
                        font.family: "Tahoma"
                        font.pixelSize: 14
                    }

                    MouseArea {
                        id: shutdownMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: pmEngine.performOperation("requestShutDown")
                    }
                }
            }
        }

        Rectangle {
            id: xpUserFrame
            width: 60
            height: 60
            radius: 5
            color: "#f5f5f5"
            border.width: 2
            border.color: "white"
            clip: true

            anchors.left: parent.left
            anchors.leftMargin: 9
            anchors.top: parent.top
            anchors.topMargin: 8

            Image {
                anchors.fill: parent
                anchors.margins: 2
                source: kuser.faceIconUrl.toString()
                fillMode: Image.PreserveAspectCrop
                smooth: true
                mipmap: true
                asynchronous: true
                sourceSize.width: 128
                sourceSize.height: 128

                onStatusChanged: {
                    fallbackAvatar.visible = status !== Image.Ready
                }
            }

            PlasmaCore.IconItem {
                id: fallbackAvatar
                anchors.fill: parent
                anchors.margins: 4
                source: "user-identity"
                usesPlasmaTheme: true
                visible: false
            }
        }

        PlasmaComponents.Label {
            id: xpUserName
            text: kuser.loginName || "User"
            anchors.left: xpUserFrame.right
            anchors.leftMargin: 12
            anchors.verticalCenter: xpUserFrame.verticalCenter
            color: "white"
            font.family: "Tahoma"
            font.pixelSize: 20
            font.bold: true
            style: Text.Raised
            styleColor: "#123d85"
        }


        Rectangle {
            id: searchBox

            visible: false
            z: 20

            anchors {
                left: parent.left
                leftMargin: 8
                bottom: xpAllPrograms.top
                bottomMargin: 4
            }

            width: root.cellWidth - 16
            height: 30
            color: searchInput.activeFocus ? "#ffffff" : "#f4f4f4"
            border.width: 1
            border.color: searchInput.activeFocus ? "#316ac5" : "#8f8f8f"
            radius: 1

            Text {
                anchors {
                    left: parent.left
                    leftMargin: 7
                    verticalCenter: parent.verticalCenter
                }
                visible: searchInput.text.length === 0
                text: "Search"
                color: "#777777"
                font.family: "Tahoma"
                font.pixelSize: 13
            }

            TextInput {
                id: searchField
                anchors {
                    fill: parent
                    leftMargin: 7
                    rightMargin: 7
                    topMargin: 4
                    bottomMargin: 4
                }

                clip: true
                selectByMouse: true
                color: "#111111"
                selectionColor: "#316ac5"
                selectedTextColor: "white"
                font.family: "Tahoma"
                font.pixelSize: 13

                onTextChanged: {
                    runnerModel.query = text;
                }

                Keys.onPressed: {
                    if (event.key == Qt.Key_Down) {
                        event.accepted = true;
                        if (pageList.currentItem.itemGrid.model.count > 1
                                && pageList.currentItem.itemGrid.currentIndex !== -1) {
                            pageList.currentItem.itemGrid.tryActivate(1, 0);
                        } else {
                            pageList.currentItem.itemGrid.tryActivate(0, 0);
                        }
                    } else if (event.key == Qt.Key_Return || event.key == Qt.Key_Enter) {
                        if (text !== "" && pageList.currentItem.itemGrid.count > 0) {
                            event.accepted = true;
                            pageList.currentItem.itemGrid.tryActivate(0, 0);
                            pageList.currentItem.itemGrid.model.trigger(0, "", null);
                            root.visible = false;
                        }
                    } else if (event.key == Qt.Key_Tab) {
                        event.accepted = true;
                    } else if (event.key == Qt.Key_Backtab) {
                        event.accepted = true;
                        if (!searching) {
                            filterList.forceActiveFocus();
                        }
                    }
                }

                function backspace() {
                    if (!root.visible) {
                        return;
                    }

                    focus = true;
                    text = text.slice(0, -1);
                }

                function appendText(newText) {
                    if (!root.visible) {
                        return;
                    }

                    focus = true;
                    text = text + newText;
                }
            }
        }


        PlasmaExtras.ScrollArea {
            id: pageListScrollArea

            anchors {
                top: xpHeader.bottom
                topMargin: 6
                left: parent.left
                leftMargin: units.smallSpacing
                bottom: xpAllPrograms.top
                bottomMargin: 2
            }
            width: root.cellWidth
            focus: true;
            frameVisible: false;
            horizontalScrollBarPolicy: Qt.ScrollBarAlwaysOff
            verticalScrollBarPolicy: Qt.ScrollBarAsNeeded

            ListView {
                id: pageList
                anchors.fill: parent

                snapMode: ListView.SnapOneItem

                onCurrentIndexChanged: {
                    positionViewAtIndex(currentIndex, ListView.Contain)
                    allProgramsMode = !searching && currentIndex === 1
                }

                onCurrentItemChanged: {
                    if (!currentItem) {
                        return;
                    }

                    if (currentItem.itemGrid) {
                        currentItem.itemGrid.focus = true;
                    }
                }

                onModelChanged: {
                    currentIndex = 0;
                }

                onFlickingChanged: {
                    if (!flicking) {
                        var pos = mapToItem(contentItem, root.width / 2, root.height / 2);
                        var itemIndex = indexAt(pos.x, pos.y);
                        currentIndex = itemIndex;
                    }
                }

                function cycle() {
                    enabled = false;
                    enabled = true;
                }

                function activateNextPrev(next) {
                    var newIndex
                    if (next) {
                        newIndex = pageList.currentIndex + 1;
                        if (newIndex === pageList.count) {
                            return
                        }
                        pageList.currentIndex = newIndex;
                    } else {
                        newIndex = pageList.currentIndex - 1;
                        if (newIndex < 0) {
                            return
                        }
                        pageList.currentIndex = newIndex;
                    }
                }

                delegate: Item {
                    width:  root.cellWidth
                    height: {
                        if (!gridView.model) {
                            return 0
                        }

                        return gridView.model.count > root.xpVisibleRows
                            ? root.xpVisibleRows * root.cellHeight
                            : gridView.model.count * root.cellHeight
                    }
                    property Item itemGrid: gridView
                    ItemGridView {
                        id: gridView

                        anchors.fill: parent

                        cellWidth:  root.cellWidth
                        cellHeight: root.cellHeight

                        horizontalScrollBarPolicy: Qt.ScrollBarAlwaysOff
                        verticalScrollBarPolicy: Qt.ScrollBarAlwaysOff

                        dragEnabled: (index == 0)

                        model: searching ? runnerModel.modelForRow(index) : rootModel.modelForRow(0).modelForRow(index)

                        onCurrentIndexChanged: {
                            if (currentIndex != -1 && !searching) {
                                pageListScrollArea.focus = true;
                                focus = true;
                            }
                        }

                        onCountChanged: {
                            if (searching && index == 0) {
                                currentIndex = 0;
                            }
                        }

                        onKeyNavUp: {
                            var newIndex = pageList.currentIndex - 1;
                            if (!searching && newIndex === 0) {
                                currentIndex = -1;
                                searchField.focus = true;
                                return
                            }
                            if(searching && newIndex < 0) {
                                currentIndex = -1;
                                searchField.focus = true;
                                return
                            }
                            pageList.currentIndex = newIndex;
                            pageList.currentItem.itemGrid.tryActivate(pageList.currentItem.itemGrid.model.count-1, 0);

                        }

                        onKeyNavDown: {
                            var newIndex = pageList.currentIndex + 1;
                            if (newIndex === pageList.count) {
                                return
                            }
                            pageList.currentIndex = newIndex;
                            pageList.currentItem.itemGrid.tryActivate(0, 0);
                        }
                    }

                    Kicker.WheelInterceptor {
                        anchors.fill: parent
                        z: 1
                        property int wheelDelta: 0
                        function scrollByWheel(wheelDelta, eventDelta) {
                            // magic number 120 for common "one click"
                            // See: http://qt-project.org/doc/qt-5/qml-qtquick-wheelevent.html#angleDelta-prop
                            wheelDelta += eventDelta;
                            var increment = 0;
                            while (wheelDelta >= 120) {
                                wheelDelta -= 120;
                                increment++;
                            }
                            while (wheelDelta <= -120) {
                                wheelDelta += 120;
                                increment--;
                            }
                            while (increment != 0) {
                                pageList.activateNextPrev(increment < 0);
                                increment += (increment < 0) ? 1 : -1;
                            }
                            return wheelDelta;
                        }
                        onWheelMoved: {
                            wheelDelta = scrollByWheel(wheelDelta, delta.y);
                        }
                    }


                }
            }
        }


        Rectangle {
            id: xpAllPrograms
            anchors {
                left: parent.left
                right: sidePanel.left
                bottom: xpFooter.top
            }
            height: 44
            color: allProgramsMouse.containsMouse ? "#316ac5" : "#fafafa"
            border.color: "#d0d0d0"
            border.width: 1
            z: 5

            Text {
                anchors.centerIn: parent
                text: i18n("All Programs")
                color: allProgramsMouse.containsMouse ? "white" : "#111111"
                font.family: "Tahoma"
                font.pixelSize: 14
                font.bold: true
            }

            Image {
                id: allProgramsArrow
                anchors {
                    right: parent.right
                    rightMargin: 10
                    verticalCenter: parent.verticalCenter
                }
                width: 24
                height: 24
                source: Qt.resolvedUrl("../images/arrow.png")
                fillMode: Image.PreserveAspectFit
                smooth: true
                mipmap: true
                rotation: allProgramsMode ? 180 : 0
            }

            MouseArea {
                id: allProgramsMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    searchBox.visible = false
                    searchField.text = ""
                    pageList.model = rootModel.modelForRow(0)

                    if (allProgramsMode) {
                        pageList.currentIndex = 0
                        allProgramsMode = false
                    } else if (pageList.count > 1) {
                        pageList.currentIndex = 1
                        allProgramsMode = true
                    } else {
                        pageList.currentIndex = 0
                        allProgramsMode = false
                    }

                    pageListScrollArea.forceActiveFocus()
                }
            }
        }

        Item{
            id: sidePanel
            width: root.cellWidthSide
            height: parent.height
            anchors{
                left: pageListScrollArea.right
                right: parent.right
                top: xpHeader.bottom
                topMargin: units.smallSpacing
                bottom: xpFooter.top
                bottomMargin: units.smallSpacing
                leftMargin: units.largeSpacing
                rightMargin: units.smallSpacing
            }

            FileDialog {
                id: folderDialog
                visible: false
                folder: shortcuts.pictures

                function getPath(val){
                    if(val === 1)
                        return shortcuts.pictures
                    else if (val === 2)
                        return shortcuts.documents
                    else if (val === 3)
                        return shortcuts.music
                    else if (val === 4)
                        return shortcuts.home
                    else if (val === 5)
                        return shortcuts.movies
                }
            }

            ColumnLayout{
                spacing: units.smallSpacing
                anchors.top: parent.top
                anchors.topMargin: units.smallSpacing * 2
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right

                ListDelegate {
                    text: "My Computer"
                    highlight: delegateHighlight
                    icon: Qt.resolvedUrl("../images/my_computer.svg")
                    size: 30
                    showIcon: true
                    usesPlasmaTheme: false
                    onClicked: executable.exec("dolphin --new-window "+folderDialog.getPath(4))
                }
                ListDelegate {
                    text: "My Documents"
                    highlight: delegateHighlight
                    icon: Qt.resolvedUrl("../images/my_documents.svg")
                    size: 30
                    showIcon: true
                    usesPlasmaTheme: false
                    onClicked: executable.exec("dolphin --new-window "+folderDialog.getPath(2))
                }
                ListDelegate {
                    text: "My Music"
                    highlight: delegateHighlight
                    icon: Qt.resolvedUrl("../images/my_music.svg")
                    size: 30
                    showIcon: true
                    usesPlasmaTheme: false
                    onClicked: executable.exec("dolphin --new-window "+folderDialog.getPath(3))
                }
                ListDelegate {
                    text: "My Pictures"
                    highlight: delegateHighlight
                    icon: Qt.resolvedUrl("../images/my_pictures.svg")
                    size: 30
                    showIcon: true
                    usesPlasmaTheme: false
                    onClicked: executable.exec("dolphin --new-window "+folderDialog.getPath(1))
                }
                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: "#9eb9d7"
                    Layout.topMargin: 3
                    Layout.bottomMargin: 3
                }

                ListDelegate {
                    text: "Control Panel"
                    highlight: delegateHighlight
                    icon: Qt.resolvedUrl("../images/control_panel.svg")
                    size: 30
                    showIcon: true
                    usesPlasmaTheme: false
                    onClicked: logic.openUrl("file:///usr/share/applications/systemsettings.desktop")
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: "#9eb9d7"
                    Layout.topMargin: 3
                    Layout.bottomMargin: 3
                }

                ListDelegate {
                    text: i18n("Search")
                    highlight: delegateHighlight
                    icon: Qt.resolvedUrl("../images/search.svg")
                    size: 30
                    showIcon: true
                    usesPlasmaTheme: false
                    onClicked: {
                        searchBox.visible = true
                        searchField.forceActiveFocus()
                    }
                }

                ListDelegate {
                    text: i18n("Run...")
                    highlight: delegateHighlight
                    icon: "system-run"
                    size: 30
                    showIcon: true
                    onClicked: executable.exec("krunner")
                }

                Item{
                    Layout.fillHeight: true
                }
            }
        }


        Keys.onPressed: {
            if (event.key == Qt.Key_Escape) {
                event.accepted = true;

                if (searching) {
                    reset();
                } else {
                    root.visible = false;
                }

                return;
            }

            if (searchField.focus) {
                return;
            }

            if (event.key == Qt.Key_Backspace) {
                event.accepted = true;
                searchField.backspace();
            } else if (event.key == Qt.Key_Tab || event.key == Qt.Key_Backtab) {
                if (pageListScrollArea.focus == true && pageList.currentItem.itemGrid.currentIndex == -1) {
                    event.accepted = true;
                    pageList.currentItem.itemGrid.tryActivate(0, 0);
                }
            } else if (event.text != "") {
                event.accepted = true;
                searchField.appendText(event.text);
            }
        }

    }

    Component.onCompleted: {
        kicker.reset.connect(reset);
        dragHelper.dropped.connect(pageList.cycle);
        reset();
    }
}
