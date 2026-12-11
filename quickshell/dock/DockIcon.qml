import QtQuick

// Single dock icon with macOS-style parabolic neighbor magnification, tooltip & dot indicator
Item {
    id: slot

    required property var cfg
    required property var itemData
    required property int itemIndex
    required property real restCenterX
    required property real pointerX
    required property bool hoverActive

    signal clicked(var itemData)
    signal middleClicked(var itemData)
    signal rightClicked(var itemData, Item anchorItem)

    readonly property bool isSeparator: itemData.kind === "separator"

    // Parabolic cosine magnification based on resting center X (avoids layout feedback jitter)
    readonly property real dist: (hoverActive && !isSeparator) ? Math.abs(pointerX - restCenterX) : 99999
    readonly property real proximity: (!isSeparator && hoverActive && dist < cfg.magnificationRadius)
        ? 0.5 * (1.0 + Math.cos(Math.PI * dist / cfg.magnificationRadius))
        : 0.0
    readonly property real targetScale: 1.0 + (cfg.magnificationScale - 1.0) * proximity

    property real visualScale: 1.0
    Behavior on visualScale {
        NumberAnimation {
            duration: cfg.magnifyDurationMs
            easing.type: Easing.OutCubic
        }
    }
    onTargetScaleChanged: visualScale = targetScale

    // Smooth slot expansion pushes neighbors gracefully with generous breathing space
    readonly property real baseWidth: isSeparator ? 14 : (cfg.iconSize + 12)
    width: isSeparator ? 14 : (cfg.iconSize * visualScale + 12)
    height: Math.round(cfg.iconSize * cfg.magnificationScale) + 20

    property bool selfHovered: iconHover.hovered
    property real pressScale: 1.0

    SequentialAnimation {
        id: pressAnim
        NumberAnimation {
            target: slot
            property: "pressScale"
            to: 0.78
            duration: 90
            easing.type: Easing.OutQuad
        }
        NumberAnimation {
            target: slot
            property: "pressScale"
            to: 1.0
            duration: 220
            easing.type: Easing.OutBack
        }
    }

    // Subtle vertical divider between pinned apps and unpinned running apps
    Rectangle {
        visible: slot.isSeparator
        anchors.centerIn: parent
        width: 1
        height: Math.round(cfg.iconSize * 0.68)
        radius: 1
        color: "#4596a8c6"
    }

    // Floating macOS-style pill label above hovered icon
    Rectangle {
        id: tooltipPill
        visible: !slot.isSeparator && slot.selfHovered
        opacity: visible ? 1.0 : 0.0
        anchors.horizontalCenter: iconBox.horizontalCenter
        anchors.bottom: iconBox.top
        anchors.bottomMargin: 10
        width: tooltipLabel.implicitWidth + 20
        height: 26
        radius: 9
        color: cfg.tooltipBackground
        border.width: 1
        border.color: cfg.tooltipBorder
        z: 20

        Behavior on opacity {
            NumberAnimation { duration: 110 }
        }

        Text {
            id: tooltipLabel
            anchors.centerIn: parent
            text: slot.itemData.name || ""
            color: "#e4e8f0"
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 11
            font.weight: Font.Medium
        }
    }

    // Active window subtle frosted glass highlight behind the icon
    Rectangle {
        id: activeBacking
        visible: !slot.isSeparator && (slot.itemData.isActive || slot.selfHovered)
        anchors.horizontalCenter: iconBox.horizontalCenter
        anchors.verticalCenter: iconBox.verticalCenter
        width: iconBox.width + 8
        height: iconBox.height + 8
        radius: Math.round((iconBox.width + 8) * 0.28)
        color: slot.itemData.isActive ? cfg.highlightColor : "#14ffffff"
        border.width: slot.itemData.isActive ? 1 : 0
        border.color: "#3396a8c6"
    }

    // Icon container lifts smoothly upward as it magnifies
    Item {
        id: iconBox
        visible: !slot.isSeparator
        readonly property real scaledDim: cfg.iconSize * slot.visualScale
        width: scaledDim
        height: scaledDim
        scale: slot.pressScale
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 9 + (slot.visualScale - 1.0) * cfg.iconSize * 0.42

        Image {
            visible: slot.itemData.kind !== "launcher"
            anchors.fill: parent
            source: slot.itemData.iconSource || ""
            sourceSize: Qt.size(128, 128)
            fillMode: Image.PreserveAspectFit
            smooth: true
            mipmap: true
            asynchronous: true
        }

        // Crisp macOS Launchpad-inspired rounded tile icon for the launcher shortcut
        Rectangle {
            visible: slot.itemData.kind === "launcher"
            anchors.fill: parent
            anchors.margins: 2
            radius: Math.round(width * 0.24)
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#2b354a" }
                GradientStop { position: 1.0; color: "#191e2b" }
            }
            border.width: 1
            border.color: "#4596a8c6"

            Grid {
                anchors.centerIn: parent
                columns: 3
                spacing: Math.max(2, Math.round(parent.width * 0.08))

                Repeater {
                    model: ["#7aa2f7", "#9ece6a", "#e0af68", "#bb9af7", "#7dcfff", "#f7768e", "#e95420", "#73daca", "#c0caf5"]
                    delegate: Rectangle {
                        required property string modelData
                        width: Math.max(4, Math.round(iconBox.scaledDim * 0.16))
                        height: width
                        radius: Math.max(2, Math.round(width * 0.28))
                        color: modelData
                    }
                }
            }
        }
    }

    // Running / active application indicator dot below the icon
    Rectangle {
        visible: !slot.isSeparator && slot.itemData.isRunning
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 0
        width: slot.itemData.isActive ? 12 : (slot.itemData.windows.length > 1 ? 8 : 5)
        height: 4
        radius: 2
        color: slot.itemData.isActive ? cfg.activeIndicatorColor : cfg.indicatorColor

        Behavior on width {
            NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
        }
        Behavior on color {
            ColorAnimation { duration: 160 }
        }
    }

    Item {
        id: hitArea
        enabled: !slot.isSeparator
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        width: slot.width
        height: iconBox.height + 16

        HoverHandler {
            id: iconHover
            cursorShape: Qt.PointingHandCursor
        }

        TapHandler {
            acceptedButtons: Qt.LeftButton
            onTapped: {
                pressAnim.restart();
                slot.clicked(slot.itemData);
            }
        }

        TapHandler {
            acceptedButtons: Qt.MiddleButton
            onTapped: {
                pressAnim.restart();
                slot.middleClicked(slot.itemData);
            }
        }

        TapHandler {
            acceptedButtons: Qt.RightButton
            onTapped: {
                slot.rightClicked(slot.itemData, slot);
            }
        }
    }
}
