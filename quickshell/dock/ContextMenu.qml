import QtQuick
import Quickshell

// Right-click action popup for dock applications
PopupWindow {
    id: menuPopup

    required property var cfg
    property var targetItem: null
    property Item targetAnchorItem: null

    signal launchRequested(var itemData)
    signal focusRequested(var itemData)
    signal closeRequested(var itemData)

    visible: false
    color: "transparent"
    grabFocus: true
    implicitWidth: 184
    implicitHeight: menuColumn.implicitHeight + 16

    anchor.item: targetAnchorItem
    anchor.rect.x: targetAnchorItem ? Math.round((targetAnchorItem.width - implicitWidth) / 2) : 0
    anchor.rect.y: -(implicitHeight + 12)

    function openFor(itemData, anchorItem) {
        targetItem = itemData;
        targetAnchorItem = anchorItem;
        visible = true;
    }

    function dismiss() {
        visible = false;
    }

    Rectangle {
        anchors.fill: parent
        radius: 12
        color: cfg.tooltipBackground
        border.width: 1
        border.color: cfg.tooltipBorder

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: 11
            color: "transparent"
            border.width: 1
            border.color: "#12ffffff"
        }

        Rectangle {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 1
            height: 22
            radius: 11
            opacity: 0.7
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#18ffffff" }
                GradientStop { position: 1.0; color: "#00ffffff" }
            }
        }

        Column {
            id: menuColumn
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 8
            spacing: 4

            Text {
                width: parent.width - 12
                anchors.horizontalCenter: parent.horizontalCenter
                text: menuPopup.targetItem ? menuPopup.targetItem.name : ""
                color: "#8f99ad"
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 11
                font.weight: Font.DemiBold
                elide: Text.ElideRight
                leftPadding: 4
                bottomPadding: 2
            }

            Rectangle {
                width: parent.width
                height: 1
                color: "#2896a8c6"
            }

            // Open / New Window
            Rectangle {
                visible: menuPopup.targetItem !== null && (menuPopup.targetItem.entry !== null || menuPopup.targetItem.kind === "launcher")
                width: parent.width
                height: 28
                radius: 7
                color: openMa.containsMouse ? "#2696a8c6" : "transparent"

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    text: (menuPopup.targetItem && menuPopup.targetItem.isRunning) ? "New Window" : "Open"
                    color: "#e4e8f0"
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 12
                }

                MouseArea {
                    id: openMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        menuPopup.launchRequested(menuPopup.targetItem);
                        menuPopup.dismiss();
                    }
                }
            }

            // Focus / Minimize toggle
            Rectangle {
                visible: menuPopup.targetItem !== null && menuPopup.targetItem.isRunning
                width: parent.width
                height: 28
                radius: 7
                color: focusMa.containsMouse ? "#2696a8c6" : "transparent"

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    text: (menuPopup.targetItem && menuPopup.targetItem.isActive) ? "Minimize / Hide" : "Focus Window"
                    color: "#e4e8f0"
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 12
                }

                MouseArea {
                    id: focusMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        menuPopup.focusRequested(menuPopup.targetItem);
                        menuPopup.dismiss();
                    }
                }
            }

            // Close all windows of app
            Rectangle {
                visible: menuPopup.targetItem !== null && menuPopup.targetItem.isRunning
                width: parent.width
                height: 28
                radius: 7
                color: closeMa.containsMouse ? "#35e06c75" : "transparent"

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    text: (menuPopup.targetItem && menuPopup.targetItem.windows && menuPopup.targetItem.windows.length > 1)
                        ? "Close All Windows"
                        : "Quit / Close"
                    color: "#e06c75"
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 12
                }

                MouseArea {
                    id: closeMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        menuPopup.closeRequested(menuPopup.targetItem);
                        menuPopup.dismiss();
                    }
                }
            }
        }
    }
}
