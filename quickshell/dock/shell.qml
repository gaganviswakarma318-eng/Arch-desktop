import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Modular macOS Sequoia-style floating dock for Hyprland
ShellRoot {
    id: root

    DockConfig {
        id: dockConfig
    }

    DockModel {
        id: dockModel
        cfg: dockConfig
    }

    // IPC target for `quickshell ipc -c dock call dock toggle` (bound to SUPER + M)
    IpcHandler {
        target: "dock"

        function toggle(): void {
            dockWindow.toggleDock();
        }
        function show(): void {
            dockWindow.showDock();
        }
        function hide(): void {
            dockWindow.hideDock();
        }
    }

    PanelWindow {
        id: dockWindow

        anchors {
            bottom: true
            left: true
            right: true
        }
        implicitHeight: dockConfig.windowHeight
        color: "transparent"

        // Reserve the dock height like Waybar so tiled windows do not overlap it
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "quickshell-dock"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        exclusionMode: dockConfig.reserveSpace ? ExclusionMode.Normal : ExclusionMode.Ignore
        exclusiveZone: dockConfig.reserveSpace && dockWindow.shouldShow
            ? dockConfig.reservedHeight
            : 0

        // Only capture pointer input over the hotspot (when hidden) or the dock hitbox (when shown)
        mask: Region {
            item: dockStage.dockShown ? dockHitbox : hotspotRect
        }

        property bool pointerInsideDock: dockHover.hovered || hotspotHover.hovered || contextMenu.visible
        property bool hideHold: false
        property bool forceVisible: false
        property bool forceHidden: false

        function showDock() {
            forceHidden = false;
            forceVisible = true;
            hideHold = false;
            hideTimer.stop();
        }

        function hideDock() {
            contextMenu.dismiss();
            forceVisible = false;
            forceHidden = true;
            hideHold = false;
            hideTimer.stop();
        }

        function toggleDock() {
            if (dockStage.dockShown)
                hideDock();
            else
                showDock();
        }

        readonly property bool shouldShow: {
            if (forceHidden)
                return false;
            if (forceVisible)
                return true;
            if (dockConfig.hideWhenFullscreen && dockModel.activeWorkspaceFullscreen)
                return false;
            if (pointerInsideDock || hideHold)
                return true;
            if (!dockConfig.autoHide)
                return true;
            if (dockConfig.smartHide)
                return !dockModel.activeWorkspaceOccupied;
            return false;
        }

        onPointerInsideDockChanged: {
            if (pointerInsideDock) {
                if (hotspotHover.hovered)
                    forceHidden = false;
                hideTimer.stop();
                hideHold = true;
            } else {
                hideTimer.restart();
            }
        }

        Timer {
            id: hideTimer
            interval: dockConfig.hideDelayMs
            repeat: false
            onTriggered: dockWindow.hideHold = false
        }

        // Bottom-edge trigger zone active when dock is auto-hidden
        Item {
            id: hotspotRect
            z: 10
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.max(dockPill.width + 48, 360)
            height: dockConfig.hotspotHeight

            HoverHandler {
                id: hotspotHover
            }
        }

        // Keep the input area close to the visible dock so it does not block the window above
        // Placed above dockStage (z: 10) using passive HoverHandler so icons never block it
        Item {
            id: dockHitbox
            z: 10
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            width: dockPill.width + 40
            height: dockPill.height + dockConfig.bottomMargin

            HoverHandler {
                id: dockHover
                onPointChanged: {
                    if (dockHover.hovered) {
                        const restingLeftX = (dockStage.width - dockRow.restingWidth) * 0.5;
                        dockStage.pointerX = dockHitbox.x + point.position.x - restingLeftX;
                    }
                }
            }
        }

        Item {
            id: dockStage
            anchors.fill: parent

            readonly property bool dockShown: dockWindow.shouldShow
            property real pointerX: 0

            // Smooth vertical slide + opacity fade on reveal/hide
            property real slideOffset: dockShown ? 0 : (dockPill.height + dockConfig.bottomMargin + 28)
            Behavior on slideOffset {
                NumberAnimation {
                    duration: dockConfig.revealDurationMs
                    easing.type: dockStage.dockShown ? Easing.OutCubic : Easing.InCubic
                }
            }

            // Soft layered drop shadow under the floating glass dock
            Rectangle {
                anchors.centerIn: dockPill
                anchors.verticalCenterOffset: 4
                width: dockPill.width + 10
                height: dockPill.height + 6
                radius: dockConfig.cornerRadius + 3
                color: "#4d04060a"
                opacity: dockPill.opacity * 0.85
            }

            Rectangle {
                id: dockPill
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: dockConfig.bottomMargin - dockStage.slideOffset

                width: dockRow.implicitWidth + dockConfig.dockPaddingX * 2
                height: dockConfig.iconSize + dockConfig.dockPaddingY * 2 + 12
                radius: dockConfig.cornerRadius
                color: dockConfig.backgroundColor
                border.width: 1
                border.color: dockConfig.borderColor
                opacity: dockStage.dockShown ? 1.0 : 0.0

                Behavior on opacity {
                    NumberAnimation {
                        duration: Math.round(dockConfig.revealDurationMs * 0.85)
                        easing.type: Easing.OutQuad
                    }
                }

                // Subtle top inner glass specular highlight
                Rectangle {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.topMargin: 1
                    anchors.leftMargin: dockConfig.cornerRadius * 0.42
                    anchors.rightMargin: dockConfig.cornerRadius * 0.42
                    height: Math.max(18, dockPill.height * 0.34)
                    radius: dockConfig.cornerRadius
                    opacity: 0.8
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#20ffffff" }
                        GradientStop { position: 1.0; color: "#00ffffff" }
                    }
                }

                // Fine inner edge catches light like a polished glass surface
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 1
                    radius: Math.max(0, dockConfig.cornerRadius - 1)
                    color: "transparent"
                    border.width: 1
                    border.color: "#12ffffff"
                }

                Row {
                    id: dockRow
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: dockConfig.dockPaddingY - 1
                    spacing: dockConfig.iconSpacing

                    readonly property real restingWidth: {
                        const list = dockModel.items;
                        if (!list || list.length === 0)
                            return 0;
                        let total = 0;
                        for (let i = 0; i < list.length; i++) {
                            const w = (list[i] && list[i].kind === "separator") ? 14 : (dockConfig.iconSize + 12);
                            total += w;
                            if (i < list.length - 1)
                                total += dockConfig.iconSpacing;
                        }
                        return total;
                    }

                    function computeRestCenterX(idx) {
                        const list = dockModel.items;
                        let x = 0;
                        for (let i = 0; i < idx; i++) {
                            const w = (list[i] && list[i].kind === "separator") ? 14 : (dockConfig.iconSize + 12);
                            x += w + dockConfig.iconSpacing;
                        }
                        const selfW = (list[idx] && list[idx].kind === "separator") ? 14 : (dockConfig.iconSize + 12);
                        return x + selfW * 0.5;
                    }

                    Repeater {
                        model: dockModel.items
                        delegate: DockIcon {
                            required property var modelData
                            required property int index

                            cfg: dockConfig
                            itemData: modelData
                            itemIndex: index
                            restCenterX: dockRow.computeRestCenterX(index)
                            pointerX: dockStage.pointerX
                            hoverActive: dockHover.hovered && !contextMenu.visible

                            onClicked: function(item) {
                                contextMenu.dismiss();
                                dockModel.activateItem(item);
                            }
                            onMiddleClicked: function(item) {
                                contextMenu.dismiss();
                                dockModel.launchNewInstance(item);
                            }
                            onRightClicked: function(item, anchorItem) {
                                contextMenu.openFor(item, anchorItem);
                            }
                        }
                    }
                }
            }
        }

        ContextMenu {
            id: contextMenu
            cfg: dockConfig
            onLaunchRequested: function(item) { dockModel.launchNewInstance(item); }
            onFocusRequested: function(item) { dockModel.activateItem(item); }
            onCloseRequested: function(item) { dockModel.closeItemWindows(item); }
        }
    }
}
