import QtQuick
import Quickshell.Io

// Loads and live-reloads ~/.config/quickshell/dock/config.json
QtObject {
    id: cfg

    // Launcher shortcut shown at the start of the dock
    property bool launcherEnabled: true
    property string launcherName: "Applications"
    property string launcherIcon: "view-app-grid-symbolic"
    property var launcherCommand: ["python3", Qt.resolvedUrl("../../hypr/scripts/wofi-launcher.py").toLocalFile()]

    // Ordered list of pinned .desktop file IDs (missing apps are skipped automatically)
    property var pinnedApps: [
        "org.kde.dolphin.desktop",
        "google-chrome.desktop",
        "kitty.desktop",
        "com.microsoft.VSCode.desktop",
        "chatgpt.desktop",
        "org.pulseaudio.pavucontrol.desktop",
        "nm-connection-editor.desktop"
    ]
    property bool showRunningUnpinned: true

    // Appearance settings
    property int iconSize: 44
    property real magnificationScale: 1.42
    property real magnificationRadius: 155
    property int iconSpacing: 16
    property int dockPaddingX: 20
    property int dockPaddingY: 10
    property int bottomMargin: 10
    property int cornerRadius: 22
    property color backgroundColor: "#b318202b"
    property color borderColor: "#6696a8c6"
    property color highlightColor: "#3896a8c6"
    property color indicatorColor: "#b8c8de"
    property color activeIndicatorColor: "#e0e9f4"
    property color tooltipBackground: "#eb141822"
    property color tooltipBorder: "#4596a8c6"

    // Behavior & animation settings
    property bool reserveSpace: true
    property bool autoHide: true
    property bool smartHide: true
    property bool hideWhenFullscreen: true
    property int hotspotHeight: 6
    property int hideDelayMs: 380
    property int revealDurationMs: 280
    property int magnifyDurationMs: 165

    // Extra vertical room in the layer window for magnified icons + floating tooltip
    readonly property int windowHeight: Math.round(iconSize * magnificationScale) + dockPaddingY * 2 + bottomMargin + 54
    readonly property int reservedHeight: iconSize + dockPaddingY * 2 + bottomMargin + 12

    readonly property FileView configFile: FileView {
        path: Qt.resolvedUrl("config.json").toString().replace("file://", "")
        blockLoading: true
        watchChanges: true
        printErrors: true

        onFileChanged: {
            reload();
            cfg.applyJson(text());
        }
        onLoaded: cfg.applyJson(text())
    }

    Component.onCompleted: applyJson(configFile.text())

    function applyJson(rawText) {
        if (!rawText || rawText.trim().length === 0)
            return;
        try {
            const parsed = JSON.parse(rawText);

            if (parsed.launcher) {
                if (parsed.launcher.enabled !== undefined) launcherEnabled = !!parsed.launcher.enabled;
                if (parsed.launcher.name) launcherName = String(parsed.launcher.name);
                if (parsed.launcher.icon) launcherIcon = String(parsed.launcher.icon);
                if (Array.isArray(parsed.launcher.command)) launcherCommand = parsed.launcher.command;
            }

            if (Array.isArray(parsed.pinnedApps))
                pinnedApps = parsed.pinnedApps;
            if (parsed.showRunningUnpinned !== undefined)
                showRunningUnpinned = !!parsed.showRunningUnpinned;

            if (parsed.appearance) {
                const a = parsed.appearance;
                if (a.iconSize !== undefined) iconSize = Number(a.iconSize);
                if (a.magnificationScale !== undefined) magnificationScale = Number(a.magnificationScale);
                if (a.magnificationRadius !== undefined) magnificationRadius = Number(a.magnificationRadius);
                if (a.iconSpacing !== undefined) iconSpacing = Number(a.iconSpacing);
                if (a.dockPaddingX !== undefined) dockPaddingX = Number(a.dockPaddingX);
                if (a.dockPaddingY !== undefined) dockPaddingY = Number(a.dockPaddingY);
                if (a.bottomMargin !== undefined) bottomMargin = Number(a.bottomMargin);
                if (a.cornerRadius !== undefined) cornerRadius = Number(a.cornerRadius);
                if (a.backgroundColor) backgroundColor = a.backgroundColor;
                if (a.borderColor) borderColor = a.borderColor;
                if (a.highlightColor) highlightColor = a.highlightColor;
                if (a.indicatorColor) indicatorColor = a.indicatorColor;
                if (a.activeIndicatorColor) activeIndicatorColor = a.activeIndicatorColor;
                if (a.tooltipBackground) tooltipBackground = a.tooltipBackground;
                if (a.tooltipBorder) tooltipBorder = a.tooltipBorder;
            }

            if (parsed.behavior) {
                const b = parsed.behavior;
                if (b.reserveSpace !== undefined) reserveSpace = !!b.reserveSpace;
                if (b.autoHide !== undefined) autoHide = !!b.autoHide;
                if (b.smartHide !== undefined) smartHide = !!b.smartHide;
                if (b.hideWhenFullscreen !== undefined) hideWhenFullscreen = !!b.hideWhenFullscreen;
                if (b.hotspotHeight !== undefined) hotspotHeight = Number(b.hotspotHeight);
                if (b.hideDelayMs !== undefined) hideDelayMs = Number(b.hideDelayMs);
                if (b.revealDurationMs !== undefined) revealDurationMs = Number(b.revealDurationMs);
                if (b.magnifyDurationMs !== undefined) magnifyDurationMs = Number(b.magnifyDurationMs);
            }
        } catch (err) {
            console.warn("Dock config.json parse error:", err);
        }
    }
}
