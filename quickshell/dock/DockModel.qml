import QtQuick
import Quickshell
import Quickshell.Hyprland

// Combines installed pinned .desktop apps with live Hyprland running windows
QtObject {
    id: modelRoot

    required property var cfg

    // Array of dock item descriptors consumed by Repeater in shell.qml
    property var items: []
    property bool activeWorkspaceOccupied: false
    property bool activeWorkspaceFullscreen: false

    function norm(str) {
        return (str || "").toLowerCase().replace(/\.desktop$/, "").trim();
    }

    function resolveIcon(iconName) {
        if (!iconName)
            return Quickshell.iconPath("application-x-executable", true) || "";
        if (Quickshell.hasThemeIcon(iconName))
            return Quickshell.iconPath(iconName);
        if (Quickshell.hasThemeIcon(iconName + "-symbolic"))
            return Quickshell.iconPath(iconName + "-symbolic");
        if (iconName === "preferences-system-network")
            return "file:///usr/share/icons/breeze-dark/apps/48/preferences-system.svg";
        return Quickshell.iconPath(iconName, "application-x-executable") || "";
    }

    function formatAddress(addr) {
        if (!addr)
            return "";
        return addr.startsWith("0x") ? addr : ("0x" + addr);
    }

    function resolveDesktopEntry(appId) {
        let entry = DesktopEntries.byId(appId);
        if (!entry && appId.endsWith(".desktop"))
            entry = DesktopEntries.byId(appId.slice(0, -8));
        if (!entry)
            entry = DesktopEntries.heuristicLookup(appId);
        return entry;
    }

    function toplevelClass(tl) {
        const ipc = tl && tl.lastIpcObject ? tl.lastIpcObject : null;
        if (ipc && ipc["class"])
            return String(ipc["class"]);
        if (tl && tl.wayland && tl.wayland.appId)
            return String(tl.wayland.appId);
        return "";
    }

    function toplevelWorkspaceName(tl) {
        const ipc = tl && tl.lastIpcObject ? tl.lastIpcObject : null;
        if (ipc && ipc.workspace && ipc.workspace.name)
            return String(ipc.workspace.name);
        if (tl && tl.workspace && tl.workspace.name)
            return String(tl.workspace.name);
        return "";
    }

    function entryMatchesClass(entry, wmClass) {
        if (!entry || !wmClass)
            return false;
        const c = norm(wmClass);
        const id = norm(entry.id);
        const sc = norm(entry.startupClass);
        const nm = norm(entry.name);

        if (c === id || (sc && c === sc) || c === nm)
            return true;

        // Handle reverse-DNS IDs (e.g., com.microsoft.VSCode <-> code / com.microsoft.VSCode)
        const idTail = id.includes(".") ? id.split(".").pop() : id;
        if (c === idTail)
            return true;
        if (id === "google-chrome" && (c === "google-chrome" || c === "google-chrome-stable"))
            return true;
        if (id === "com.microsoft.vscode" && (c === "code" || c === "code-oss"))
            return true;
        return false;
    }

    function rebuild() {
        const toplevelList = Hyprland.toplevels ? Hyprland.toplevels.values : [];
        const activeTl = Hyprland.activeToplevel;
        const activeWs = Hyprland.focusedWorkspace;
        const activeWsId = activeWs ? activeWs.id : -1;

        let occupied = false;
        let hasFs = activeWs ? !!activeWs.hasFullscreen : false;

        for (let i = 0; i < toplevelList.length; i++) {
            const tl = toplevelList[i];
            const wsName = toplevelWorkspaceName(tl);
            if (wsName && !wsName.startsWith("special:") && tl.workspace && tl.workspace.id === activeWsId) {
                occupied = true;
                const ipc = tl.lastIpcObject;
                if (ipc && ipc.fullscreen && Number(ipc.fullscreen) > 0)
                    hasFs = true;
            }
        }
        activeWorkspaceOccupied = occupied;
        activeWorkspaceFullscreen = hasFs;

        const nextItems = [];
        const matchedAddresses = ({});

        // 1. Optional launcher shortcut
        if (cfg.launcherEnabled) {
            nextItems.push({
                kind: "launcher",
                itemKey: "__launcher__",
                name: cfg.launcherName,
                iconSource: "",
                command: cfg.launcherCommand,
                entry: null,
                windows: [],
                isRunning: false,
                isActive: false
            });
        }

        // 2. Pinned installed applications (skip missing .desktop files)
        const pinned = cfg.pinnedApps || [];
        for (let p = 0; p < pinned.length; p++) {
            const appId = pinned[p];
            const entry = resolveDesktopEntry(appId);
            if (!entry)
                continue;

            const wins = [];
            let appActive = false;

            for (let t = 0; t < toplevelList.length; t++) {
                const tl = toplevelList[t];
                const wmClass = toplevelClass(tl);
                if (entryMatchesClass(entry, wmClass)) {
                    wins.push(tl);
                    matchedAddresses[tl.address] = true;
                    if (activeTl && tl.address === activeTl.address)
                        appActive = true;
                }
            }

            nextItems.push({
                kind: "app",
                itemKey: "pinned:" + entry.id,
                name: entry.name || appId,
                iconSource: resolveIcon(entry.icon),
                command: null,
                entry: entry,
                windows: wins,
                isRunning: wins.length > 0,
                isActive: appActive
            });
        }

        // 3. Running unpinned apps grouped by class after a divider
        if (cfg.showRunningUnpinned) {
            const unpinnedGroups = [];
            const groupMap = ({});

            for (let t = 0; t < toplevelList.length; t++) {
                const tl = toplevelList[t];
                if (matchedAddresses[tl.address])
                    continue;

                const wmClass = toplevelClass(tl);
                const groupKey = norm(wmClass) || tl.address;
                if (!groupMap[groupKey]) {
                    const entry = wmClass ? DesktopEntries.heuristicLookup(wmClass) : null;
                    const displayName = (entry && entry.name) ? entry.name : (wmClass || tl.title || "Window");
                    const iconName = (entry && entry.icon) ? entry.icon : wmClass;
                    const grp = {
                        kind: "app",
                        itemKey: "running:" + groupKey,
                        name: displayName,
                        iconSource: resolveIcon(iconName),
                        command: null,
                        entry: entry,
                        windows: [],
                        isRunning: true,
                        isActive: false
                    };
                    groupMap[groupKey] = grp;
                    unpinnedGroups.push(grp);
                }

                groupMap[groupKey].windows.push(tl);
                if (activeTl && tl.address === activeTl.address)
                    groupMap[groupKey].isActive = true;
            }

            if (unpinnedGroups.length > 0 && nextItems.length > 0) {
                nextItems.push({
                    kind: "separator",
                    itemKey: "__separator__",
                    name: "",
                    iconSource: "",
                    command: null,
                    entry: null,
                    windows: [],
                    isRunning: false,
                    isActive: false
                });
            }

            for (let u = 0; u < unpinnedGroups.length; u++)
                nextItems.push(unpinnedGroups[u]);
        }

        items = nextItems;
    }

    function dispatchFocus(win) {
        if (!win)
            return;
        const addr = formatAddress(win.address);
        Hyprland.dispatch('hl.dsp.focus({ window = "address:' + addr + '" })');
    }

    function dispatchClose(win) {
        if (!win)
            return;
        if (win.wayland) {
            win.wayland.close();
            return;
        }
        const addr = formatAddress(win.address);
        Hyprland.dispatch('hl.dsp.window.close({ window = "address:' + addr + '" })');
    }

    function dispatchMoveToWorkspace(win, wsId) {
        if (!win)
            return;
        const addr = formatAddress(win.address);
        Hyprland.dispatch('hl.dsp.window.move({ workspace = ' + wsId + ', window = "address:' + addr + '" })');
    }

    function activateItem(item) {
        if (!item)
            return;
        if (item.kind === "launcher") {
            if (item.command && item.command.length > 0)
                Quickshell.execDetached(item.command);
            return;
        }

        const wins = item.windows || [];
        if (wins.length === 0) {
            if (item.entry)
                item.entry.execute();
            return;
        }

        const activeTl = Hyprland.activeToplevel;
        const activeWs = Hyprland.focusedWorkspace;
        const activeWsId = activeWs ? activeWs.id : 1;

        if (wins.length === 1) {
            const win = wins[0];
            if (toplevelWorkspaceName(win) === "special:minimized")
                dispatchMoveToWorkspace(win, activeWsId);
            dispatchFocus(win);
            return;
        }

        // Multiple windows open: cycle to the next window (restoring minimized ones first)
        let activeIdx = -1;
        for (let i = 0; i < wins.length; i++) {
            if (activeTl && wins[i].address === activeTl.address) {
                activeIdx = i;
                break;
            }
        }
        const nextWin = wins[(activeIdx + 1) % wins.length];
        if (toplevelWorkspaceName(nextWin) === "special:minimized")
            dispatchMoveToWorkspace(nextWin, activeWsId);
        dispatchFocus(nextWin);
    }

    function launchNewInstance(item) {
        if (!item)
            return;
        if (item.kind === "launcher" && item.command && item.command.length > 0) {
            Quickshell.execDetached(item.command);
        } else if (item.entry) {
            item.entry.execute();
        }
    }

    function closeItemWindows(item) {
        if (!item || !item.windows)
            return;
        for (let i = 0; i < item.windows.length; i++)
            dispatchClose(item.windows[i]);
    }

    readonly property Connections hyprEvents: Connections {
        target: Hyprland
        function onActiveToplevelChanged() { modelRoot.rebuild(); }
        function onFocusedWorkspaceChanged() { modelRoot.rebuild(); }
        function onRawEvent(event) {
            const n = event.name;
            if (n === "openwindow" || n === "closewindow" || n === "movewindow"
                || n === "movewindowv2" || n === "activewindow" || n === "activewindowv2"
                || n === "workspace" || n === "workspacev2" || n === "fullscreen") {
                refreshDebounce.restart();
            }
        }
    }

    readonly property Connections toplevelModelConns: Connections {
        target: Hyprland.toplevels
        function onValuesChanged() { modelRoot.rebuild(); }
    }

    readonly property Connections desktopConns: Connections {
        target: DesktopEntries.applications
        function onValuesChanged() { modelRoot.rebuild(); }
    }

    readonly property Connections cfgConns: Connections {
        target: cfg
        function onPinnedAppsChanged() { modelRoot.rebuild(); }
        function onLauncherEnabledChanged() { modelRoot.rebuild(); }
        function onShowRunningUnpinnedChanged() { modelRoot.rebuild(); }
    }

    readonly property Timer refreshDebounce: Timer {
        interval: 45
        repeat: false
        onTriggered: {
            Hyprland.refreshToplevels();
            modelRoot.rebuild();
        }
    }

    Component.onCompleted: rebuild()
}
