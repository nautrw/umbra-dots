import QtQuick
import Quickshell
import Quickshell.Io
pragma Singleton

Singleton {
    id: root

    property bool wifiEnabled: false
    property var networks: []
    property var savedConnections: []
    property bool savedConnectionsLoaded: false
    property bool savedConnectionsRefreshing: false
    property string connectedSsid: ""
    readonly property int connectedSignal: {
        const connectedNetwork = networks.find((network) => network.active);
        return connectedNetwork ? connectedNetwork.signal : 0;
    }
    property string wifiConnectivity: "unknown"
    property string error: ""
    property bool scanning: networkListProc.running
    property bool busy: commandProc.running
    property bool refreshPending: false
    property bool pendingNetworkListUpdate: false
    property string pendingPassword: ""
    property string pendingSsid: ""
    property bool passwordPromptRunning: passwordPromptProc.running
    property bool pendingRescan: false
    property var savedConnectionsFound: []

    function parseFields(line) {
        const fields = [];
        let field = "";
        let escaped = false;
        for (let i = 0; i < line.length; i++) {
            const character = line[i];
            if (escaped) {
                field += character;
                escaped = false;
            } else if (character === "\\") {
                escaped = true;
            } else if (character === ":") {
                fields.push(field);
                field = "";
            } else {
                field += character;
            }
        }
        if (escaped)
            field += "\\";

        fields.push(field);
        return fields;
    }

    function refresh() {
        if (statusProc.running) {
            refreshPending = true;
            return ;
        }

        statusProc.running = true;

    }

    function refreshSavedConnections() {
        if (savedConnectionsRefreshing)
            return ;

        savedConnectionsLoaded = false;
        savedConnectionsRefreshing = true;
        savedConnectionProc.running = true;
    }

    function readNextSavedConnection() {
        if (savedSsidProc.pendingUuids.length === 0) {
            finishSavedConnections();
            return ;
        }

        savedSsidProc.currentUuid = savedSsidProc.pendingUuids.shift();
        savedSsidProc.foundSsids = [];
        savedSsidProc.command = [
            "nmcli",
            "-t",
            "--escape",
            "yes",
            "-g",
            "802-11-wireless.ssid",
            "connection",
            "show",
            "uuid",
            savedSsidProc.currentUuid
        ];
        savedSsidProc.running = true;
    }

    function finishSavedConnections() {
        savedConnectionsLoaded = true;
        savedConnectionsRefreshing = false;
        savedConnections = savedConnectionsFound;
        networks = networks.map((network) => {
            const saved = savedConnections.find((connection) => connection.ssid === network.ssid);
            return {
                "ssid": network.ssid,
                "signal": network.signal,
                "security": network.security,
                "active": network.active,
                "saved": Boolean(saved)
            };
        });

        if (wifiEnabled)
            updateNetworkList(pendingRescan);
    }

    function updateNetworkList(rescan = false) {
        if (!wifiEnabled)
            return ;

        if (!savedConnectionsLoaded || savedConnectionsRefreshing) {
            pendingRescan = pendingRescan || rescan;
            return ;
        }

        if (networkListProc.running) {
            pendingNetworkListUpdate = true;
            pendingRescan = pendingRescan || rescan;
            return ;
        }

        pendingNetworkListUpdate = false;
        pendingRescan = false;
        networkListProc.command = ["nmcli", "-t", "--escape", "yes", "-f", "IN-USE,SSID,SIGNAL,SECURITY", "device", "wifi", "list", "--rescan", rescan ? "yes" : "no"];
        networkListProc.running = true;
    }

    function scan() {
        error = "";
        updateNetworkList(true);
    }

    function setWifiEnabled(enabled) {
        if (commandProc.running)
            return ;

        error = "";
        commandProc.command = ["nmcli", "radio", "wifi", enabled ? "on" : "off"];
        commandProc.running = true;
    }

    function requestPassword(ssid) {
        if (commandProc.running || passwordPromptProc.running || !wifiEnabled || !ssid)
            return false;

        error = "";
        pendingSsid = ssid;
        passwordPromptProc.command = [
            "zenity",
            "--password",
            "--title=Wi-Fi password",
            "--text",
            `Enter the password for ${ssid}`
        ];
        passwordPromptProc.running = true;
        return true;
    }

    function forgetConnection(ssid) {
        if (commandProc.running || !ssid)
            return ;

        const saved = savedConnections.find((connection) => connection.ssid === ssid);
        if (!saved)
            return ;

        error = "";
        commandProc.command = ["nmcli", "connection", "delete", "uuid", saved.uuid];
        commandProc.running = true;
    }

    function disconnectNetwork(ssid) {
        if (commandProc.running || !wifiEnabled || !ssid)
            return ;

        const saved = savedConnections.find((connection) => connection.ssid === ssid);
        if (!saved) {
            error = "Could not find the saved Wi-Fi profile to disconnect.";
            return ;
        }

        error = "";
        commandProc.command = ["nmcli", "connection", "down", "uuid", saved.uuid];
        commandProc.running = true;
    }

    function connectNetwork(ssid, password) {
        if (commandProc.running || !wifiEnabled || !ssid)
            return ;

        error = "";
        pendingPassword = password;
        commandProc.command = password.length > 0 ? ["nmcli", "--wait", "30", "--ask", "device", "wifi", "connect", ssid] : ["nmcli", "--wait", "30", "device", "wifi", "connect", ssid];
        commandProc.running = true;
    }

    Component.onCompleted: {
        root.refresh();
        root.refreshSavedConnections();
    }

    Timer {
        interval: 10000
        repeat: true
        running: true
        onTriggered: root.refresh()
    }

    Process {
        id: monitorProc

        command: ["nmcli", "monitor"]
        running: true

        stdout: SplitParser {
            splitMarker: "\n"
            onRead: (line) => {
                if (line.trim())
                    root.refresh();
            }
        }
    }

    Process {
        id: statusProc

        command: ["nmcli", "-t", "-f", "WIFI,CONNECTIVITY", "general"]
        onExited: (exitCode) => {
            if (exitCode !== 0 && !root.error) {
                root.error = "Could not read Wi-Fi status.";
            } else if (exitCode === 0 && root.wifiEnabled && root.savedConnectionsLoaded) {
                root.updateNetworkList();
            }

            if (root.refreshPending) {
                root.refreshPending = false;
                Qt.callLater(() => root.refresh());
            }
        }

        stdout: SplitParser {
            splitMarker: "\n"
            onRead: (line) => {
                const fields = root.parseFields(line);
                root.wifiEnabled = fields[0].trim() === "enabled";
                root.wifiConnectivity = fields[1] || "unknown";
                if (!root.wifiEnabled) {
                    root.networks = [];
                    root.connectedSsid = "";
                }
            }
        }

        stderr: SplitParser {
            splitMarker: "\n"
            onRead: (line) => {
                if (line.trim())
                    root.error = line.trim();

            }
        }

    }

    Process {
        id: savedConnectionProc

        property var foundUuids: []

        command: ["nmcli", "-t", "--escape", "yes", "-f", "UUID,TYPE", "connection", "show"]
        onStarted: foundUuids = []
        onExited: (exitCode) => {
            if (exitCode === 0) {
                savedSsidProc.pendingUuids = foundUuids;
                root.savedConnectionsFound = [];
                Qt.callLater(() => root.readNextSavedConnection());
            } else {
                if (!root.error)
                    root.error = "Could not read saved Wi-Fi networks.";

                root.savedConnectionsFound = [];
                root.finishSavedConnections();
            }
        }

        stdout: SplitParser {
            splitMarker: "\n"
            onRead: (line) => {
                const fields = root.parseFields(line);
                if (fields.length < 2 || fields[1] !== "802-11-wireless" || !fields[0])
                    return ;

                savedConnectionProc.foundUuids.push(fields[0]);
            }
        }

        stderr: SplitParser {
            splitMarker: "\n"
            onRead: (line) => {
                if (line.trim())
                    root.error = line.trim().startsWith("Error: unknown connection")
                        ? "A saved Wi-Fi profile is no longer available."
                        : line.trim();
            }
        }
    }

    Process {
        id: savedSsidProc

        property var pendingUuids: []
        property var foundSsids: []
        property string currentUuid: ""

        command: []
        onExited: (exitCode) => {
            if (exitCode === 0) {
                for (const ssid of foundSsids) {
                    root.savedConnectionsFound.push({
                        "uuid": currentUuid,
                        "ssid": ssid
                    });
                }
            } else if (!root.error) {
                root.error = "Could not read a saved Wi-Fi network.";
            }

            Qt.callLater(() => root.readNextSavedConnection());
        }

        stdout: SplitParser {
            splitMarker: "\n"
            onRead: (line) => {
                const fields = root.parseFields(line);
                if (fields.length > 0 && fields[0])
                    savedSsidProc.foundSsids.push(fields[0]);
            }
        }

        stderr: SplitParser {
            splitMarker: "\n"
            onRead: (line) => {
                if (line.trim())
                    root.error = line.trim().startsWith("Error: unknown connection")
                        ? "A saved Wi-Fi profile is no longer available."
                        : line.trim();
            }
        }
    }

    Process {
        id: networkListProc

        property var foundNetworks: []

        command: ["nmcli", "-t", "--escape", "yes", "-f", "IN-USE,SSID,SIGNAL,SECURITY", "device", "wifi", "list", "--rescan", "no"]
        onStarted: foundNetworks = []
        onExited: (exitCode) => {
            if (exitCode === 0) {
                const bestBySsid = new Map();
                for (const network of foundNetworks) {
                    const saved = root.savedConnections.find((connection) => connection.ssid === network.ssid);
                    network.saved = Boolean(saved);
                    const existing = bestBySsid.get(network.ssid);
                    if (!existing || (network.active && !existing.active) || (network.active === existing.active && network.signal > existing.signal))
                        bestBySsid.set(network.ssid, network);

                }
                root.networks = Array.from(bestBySsid.values()).sort((a, b) => {
                    if (a.active !== b.active)
                        return a.active ? -1 : 1;

                    return b.signal - a.signal;
                });
                const active = root.networks.find((network) => {
                    return network.active;
                });
                root.connectedSsid = active ? active.ssid : "";
            } else if (!root.error) {
                root.error = "Could not scan for Wi-Fi networks.";
            }

            if (root.pendingNetworkListUpdate) {
                const rescan = root.pendingRescan;
                root.pendingNetworkListUpdate = false;
                root.pendingRescan = false;
                Qt.callLater(() => root.updateNetworkList(rescan));
            }
        }

        stdout: SplitParser {
            splitMarker: "\n"
            onRead: (line) => {
                const fields = root.parseFields(line);
                if (fields.length < 4 || !fields[1])
                    return ;

                const security = fields[3] === "--" ? "" : fields[3];
                networkListProc.foundNetworks.push({
                    "ssid": fields[1],
                    "signal": Number(fields[2]) || 0,
                    "security": security,
                    "active": fields[0] === "*"
                });
            }
        }

        stderr: SplitParser {
            splitMarker: "\n"
            onRead: (line) => {
                if (line.trim())
                    root.error = line.trim();

            }
        }

    }

    Process {
        id: passwordPromptProc

        command: []
        onExited: (exitCode) => {
            if (exitCode !== 0 && exitCode !== 1 && !root.error)
                root.error = "Could not open the Wi-Fi password dialog.";

            root.pendingSsid = "";
        }

        stdout: SplitParser {
            splitMarker: "\n"
            onRead: (password) => {
                if (password && root.pendingSsid)
                    root.connectNetwork(root.pendingSsid, password);
            }
        }
    }

    Process {
        id: commandProc

        stdinEnabled: true
        onStarted: {
            if (root.pendingPassword) {
                write(root.pendingPassword + "\n");
                root.pendingPassword = "";
            }
        }
        onExited: (exitCode) => {
            root.pendingPassword = "";
            if (exitCode !== 0 && !root.error)
                root.error = "NetworkManager could not complete the request.";

            root.refresh();
            if (exitCode === 0)
                root.refreshSavedConnections();
        }

        stderr: SplitParser {
            splitMarker: "\n"
            onRead: (line) => {
                if (line.trim())
                    root.error = line.trim();

            }
        }

    }

}
