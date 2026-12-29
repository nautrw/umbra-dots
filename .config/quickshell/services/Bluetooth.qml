pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string bluezService: "org.bluez"
    readonly property string objectManagerPath: "/"
    readonly property string objectManagerInterface: "org.freedesktop.DBus.ObjectManager"
    readonly property string adapterInterface: "org.bluez.Adapter1"
    readonly property string deviceInterface: "org.bluez.Device1"
    property bool serviceAvailable: false
    property bool available: false
    property bool enabled: false
    property bool discovering: false
    property string adapterPath: ""
    property var pairedDevices: []
    property var availableDevices: []
    readonly property var connectedDevices: pairedDevices.filter((device) => device.connected)
    property string error: ""
    property string notice: ""
    property bool refreshPending: false
    property string refreshOutput: ""
    property string refreshErrorOutput: ""
    property var pendingOperations: []
    property string operationErrorOutput: ""
    property string operationFailureMessage: ""
    property string operationSuccessMessage: ""
    property bool discoveryStopPending: false
    property bool discoveryCommandStarted: false
    readonly property bool busy: operationProc.running || pendingOperations.length > 0

    function propertyData(properties, name, fallback) {
        const property = properties[name];
        return property && property.data !== undefined ? property.data : fallback;
    }

    function refresh() {
        if (refreshProc.running) {
            refreshPending = true;
            return;
        }

        refreshOutput = "";
        refreshErrorOutput = "";
        refreshProc.command = [
            "busctl", "--system", "--json=short", "--timeout=10",
            "call", bluezService, objectManagerPath, objectManagerInterface,
            "GetManagedObjects"
        ];
        refreshProc.running = true;
    }

    function refreshDevices() {
        refresh();
    }

    function updateFromManagedObjects(objects) {
        let foundAdapterPath = "";
        let adapterProperties = {};

        for (const path in objects) {
            const interfaces = objects[path];
            if (interfaces[adapterInterface]) {
                foundAdapterPath = path;
                adapterProperties = interfaces[adapterInterface];
                break;
            }
        }

        serviceAvailable = true;
        adapterPath = foundAdapterPath;
        available = foundAdapterPath !== "";
        enabled = available && Boolean(propertyData(adapterProperties, "Powered", false));
        discovering = enabled && Boolean(propertyData(adapterProperties, "Discovering", false));

        const paired = [];
        const unpaired = [];
        if (available) {
            for (const path in objects) {
                const interfaces = objects[path];
                const properties = interfaces[deviceInterface];
                if (!properties || propertyData(properties, "Adapter", foundAdapterPath) !== foundAdapterPath)
                    continue;

                const address = propertyData(properties, "Address", "");
                if (!address)
                    continue;

                const batteryProperties = interfaces["org.bluez.Battery1"];
                const icon = propertyData(properties, "Icon", "");
                const device = {
                    "path": path,
                    "address": address,
                    "name": propertyData(properties, "Alias", propertyData(properties, "Name", address)),
                    "icon": icon,
                    "paired": Boolean(propertyData(properties, "Paired", false)),
                    "connected": Boolean(propertyData(properties, "Connected", false)),
                    "battery": batteryProperties
                        ? Number(propertyData(batteryProperties, "Percentage", -1))
                        : -1
                };

                if (device.paired)
                    paired.push(device);
                else
                    unpaired.push(device);
            }
        }

        paired.sort((a, b) => a.name.localeCompare(b.name));
        unpaired.sort((a, b) => a.name.localeCompare(b.name));
        pairedDevices = paired;
        availableDevices = unpaired;
        if (available && error === "No Bluetooth adapter is available.")
            error = "";
        if (error === "BlueZ is unavailable. Check that the Bluetooth service is running.")
            error = "";
    }

    function runOperations(commands, failureMessage, successMessage = "") {
        if (busy) {
            error = "Another Bluetooth operation is already in progress.";
            return false;
        }

        if (!available) {
            error = "No Bluetooth adapter is available.";
            return false;
        }

        if (!enabled && commands[0].requiresEnabled !== false) {
            error = "Turn Bluetooth on before managing devices.";
            return false;
        }

        error = "";
        notice = "";
        pendingOperations = commands.map((command) => command.argv);
        operationFailureMessage = failureMessage;
        operationSuccessMessage = successMessage;
        operationErrorOutput = "";
        runNextOperation();
        return true;
    }

    function runNextOperation() {
        if (pendingOperations.length === 0)
            return;

        operationProc.command = pendingOperations[0];
        pendingOperations = pendingOperations.slice(1);
        operationProc.running = true;
    }

    function deviceCall(address, method, failureMessage, successMessage = "") {
        const device = pairedDevices.concat(availableDevices).find((entry) => entry.address === address);
        if (!device) {
            error = "That Bluetooth device is no longer available.";
            return;
        }

        runOperations([{
            "argv": ["busctl", "--system", "--timeout=30", "call", bluezService,
                device.path, deviceInterface, method]
        }], failureMessage, successMessage);
    }

    function toggleBluetooth() {
        setBluetoothEnabled(!enabled);
    }

    function setBluetoothEnabled(value) {
        if (!available) {
            error = "No Bluetooth adapter is available.";
            return;
        }

        if (busy)
            return;

        error = "";
        notice = "";
        if (!value)
            stopDiscovery();
        runOperations([{
            "argv": ["busctl", "--system", "set-property", bluezService, adapterPath,
                adapterInterface, "Powered", "b", value ? "true" : "false"],
            "requiresEnabled": false
        }], `Could not turn Bluetooth ${value ? "on" : "off"}.`);
    }

    function connectDevice(address) {
        deviceCall(address, "Connect", "Could not connect to the Bluetooth device.");
    }

    function disconnectDevice(address) {
        deviceCall(address, "Disconnect", "Could not disconnect the Bluetooth device.");
    }

    function pairDevice(address) {
        const device = availableDevices.find((entry) => entry.address === address);
        if (!device) {
            error = "That device is no longer available to pair.";
            return;
        }

        runOperations([{
            "argv": ["busctl", "--system", "--timeout=60", "call", bluezService,
                device.path, deviceInterface, "Pair"]
        }], "Could not pair with the Bluetooth device.",
        `${device.name} paired successfully.`);
    }

    function removeDevice(address) {
        const device = pairedDevices.find((entry) => entry.address === address);
        if (!device) {
            error = "That paired device is no longer available.";
            return;
        }

        runOperations([{
            "argv": ["busctl", "--system", "call", bluezService,
                adapterPath, adapterInterface,
                "RemoveDevice", "o", device.path]
        }], "Could not forget the Bluetooth device.",
        `${device.name} was forgotten.`);
    }

    function startDiscovery() {
        if (!available || !enabled || busy || discoveryCommandProc.running)
            return;

        error = "";
        notice = "";
        discoveryStopPending = false;
        discoveryCommandProc.command = ["bluetoothctl"];
        discoveryCommandProc.running = true;
    }

    function stopDiscovery() {
        if (!discoveryCommandProc.running)
            return;

        if (!discoveryCommandStarted) {
            discoveryStopPending = true;
            return;
        }

        discoveryStopPending = false;
        discoveryCommandProc.write("scan off\nquit\n");
    }

    Component.onCompleted: refresh()

    Timer {
        interval: 10000
        repeat: true
        running: true
        onTriggered: root.refresh()
    }

    Timer {
        id: monitorRefreshTimer
        interval: 300
        repeat: false
        onTriggered: root.refresh()
    }

    Timer {
        id: monitorRestartTimer
        interval: 2000
        repeat: false
        onTriggered: {
            if (!monitorProc.running)
                monitorProc.running = true;
        }
    }

    Process {
        id: refreshProc

        command: []
        onExited: (exitCode) => {
            if (exitCode === 0) {
                try {
                    const response = JSON.parse(root.refreshOutput);
                    const objects = response.data && response.data.length > 0
                        ? response.data[0]
                        : {};
                    root.updateFromManagedObjects(objects);
                } catch (exception) {
                    root.serviceAvailable = false;
                    root.available = false;
                    root.enabled = false;
                    root.discovering = false;
                    root.adapterPath = "";
                    root.pairedDevices = [];
                    root.availableDevices = [];
                    root.error = "Could not read Bluetooth devices from BlueZ.";
                }
            } else {
                root.serviceAvailable = false;
                root.available = false;
                root.enabled = false;
                root.discovering = false;
                root.adapterPath = "";
                root.pairedDevices = [];
                root.availableDevices = [];
                root.error = "BlueZ is unavailable. Check that the Bluetooth service is running.";
            }

            if (root.refreshPending) {
                root.refreshPending = false;
                Qt.callLater(() => root.refresh());
            }
        }

        stdout: SplitParser {
            splitMarker: "\n"
            onRead: (line) => {
                root.refreshOutput += line;
            }
        }

        stderr: SplitParser {
            splitMarker: "\n"
            onRead: (line) => {
                root.refreshErrorOutput += line + "\n";
            }
        }
    }

    Process {
        id: operationProc

        command: []
        onExited: (exitCode) => {
            if (exitCode !== 0) {
                root.pendingOperations = [];
                root.error = root.operationFailureMessage
                    + (root.operationErrorOutput.trim()
                        ? ` ${root.operationErrorOutput.trim()}`
                        : "");
                root.operationSuccessMessage = "";
                root.refresh();
                return;
            }

            if (root.pendingOperations.length > 0) {
                root.runNextOperation();
                return;
            }

            if (root.operationSuccessMessage)
                root.notice = root.operationSuccessMessage;
            root.operationSuccessMessage = "";
            root.refresh();
        }

        stderr: SplitParser {
            splitMarker: "\n"
            onRead: (line) => {
                if (line.trim())
                    root.operationErrorOutput += line.trim() + " ";
            }
        }
    }

    Process {
        id: discoveryCommandProc

        command: []
        stdinEnabled: true
        onStarted: {
            root.discoveryCommandStarted = true;
            write("scan on\n");
            if (root.discoveryStopPending) {
                root.discoveryStopPending = false;
                write("scan off\nquit\n");
            }
        }
        onExited: (exitCode) => {
            root.discoveryCommandStarted = false;
            root.discoveryStopPending = false;
            if (exitCode !== 0 && root.enabled && !root.error)
                root.error = "Bluetooth discovery stopped unexpectedly.";
            root.refresh();
        }

        stdout: SplitParser {
            splitMarker: "\n"
            onRead: (line) => {
                const message = line.trim();
                const lowerMessage = message.toLowerCase();
                if (lowerMessage.includes("failed to start discovery")
                    || lowerMessage.includes("not available")
                    || lowerMessage.includes("not powered")) {
                    root.error = message;
                    if (discoveryCommandProc.running)
                        discoveryCommandProc.write("quit\n");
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
        id: monitorProc

        command: ["busctl", "--system", "monitor", "org.bluez"]
        running: true
        onExited: monitorRestartTimer.restart()

        stdout: SplitParser {
            splitMarker: "\n"
            onRead: (line) => {
                if (line.trim())
                    monitorRefreshTimer.restart();
            }
        }
    }
}
