import QtQuick
import Quickshell
import Quickshell.Io
pragma Singleton

Singleton {
    id: root

    property date currentTime: systemClock.date
    property int cpuUsage: 0
    property int cpuCores: 0
    property real memoryUsed: 0
    property real memoryTotal: 0
    property real diskUsed: 0
    property real diskTotal: 0
    property real previousCpuTotal: -1
    property real previousCpuIdle: -1
    property bool cpuUsageReady: false
    property bool diagnosticsAvailable: false
    property string diagnosticsError: ""
    property bool webcamInUse: false
    property bool webcamDetectionFailed: false

    function refreshDiagnostics() {
        memoryFile.reload();
        statFile.reload();

        const memoryText = memoryFile.text();
        const memoryTotalMatch = memoryText.match(/^MemTotal:\s+(\d+)/m);
        const memoryAvailableMatch = memoryText.match(/^MemAvailable:\s+(\d+)/m);
        if (!memoryTotalMatch || !memoryAvailableMatch) {
            diagnosticsError = "Could not read memory usage.";
            diagnosticsAvailable = false;
            return;
        }

        memoryTotal = Number(memoryTotalMatch[1]);
        const memoryAvailable = Number(memoryAvailableMatch[1]);
        if (!Number.isFinite(memoryTotal) || !Number.isFinite(memoryAvailable)
                || memoryTotal <= 0 || memoryAvailable < 0 || memoryAvailable > memoryTotal) {
            diagnosticsError = "Received invalid memory diagnostics.";
            diagnosticsAvailable = false;
            return;
        }
        memoryUsed = memoryTotal - memoryAvailable;

        const statText = statFile.text();
        const cpuLine = statText.match(/^cpu\s+((?:\d+\s+){7}\d+)/m);
        if (!cpuLine) {
            diagnosticsError = "Could not read CPU usage.";
            diagnosticsAvailable = false;
            return;
        }

        const cpuStats = cpuLine[1].trim().split(/\s+/).map(Number);
        const cpuTotal = cpuStats.reduce((total, value) => total + value, 0);
        const cpuIdle = cpuStats[3] + cpuStats[4];
        const coreMatches = statText.match(/^cpu\d+/gm);
        cpuCores = coreMatches ? coreMatches.length : 0;

        if (previousCpuTotal >= 0) {
            const totalDifference = cpuTotal - previousCpuTotal;
            const idleDifference = cpuIdle - previousCpuIdle;
            if (totalDifference > 0) {
                cpuUsage = Math.max(0, Math.min(100,
                    Math.round(100 * (1 - idleDifference / totalDifference))));
                cpuUsageReady = true;
            }
        }
        previousCpuTotal = cpuTotal;
        previousCpuIdle = cpuIdle;

        if (!diskProcess.running)
            diskProcess.running = true;

        diagnosticsAvailable = cpuUsageReady && cpuCores > 0 && diskTotal > 0;
        diagnosticsError = "";
    }

    function formatSize(kibibytes) {
        const gibibytes = kibibytes / 1024 / 1024;
        return gibibytes >= 1
            ? `${gibibytes.toFixed(1)} GiB`
            : `${(kibibytes / 1024).toFixed(0)} MiB`;
    }

    function refreshWebcamUsage() {
        if (!webcamProcess.running)
            webcamProcess.running = true;
    }

    Component.onCompleted: {
        refreshDiagnostics();
        refreshWebcamUsage();
    }

    SystemClock {
        id: systemClock
        precision: SystemClock.Minutes
    }

    Timer {
        interval: 2000
        repeat: true
        running: true
        onTriggered: {
            root.refreshDiagnostics();
            root.refreshWebcamUsage();
        }
    }

    FileView {
        id: memoryFile
        path: "/proc/meminfo"
    }

    FileView {
        id: statFile
        path: "/proc/stat"
    }

    Process {
        id: diskProcess

        command: ["df", "-Pk", "/"]
        onExited: (exitCode) => {
            if (exitCode !== 0) {
                root.diagnosticsError = "Could not read disk usage.";
                root.diagnosticsAvailable = false;
            }
        }

        stdout: SplitParser {
            splitMarker: "\n"
            onRead: (line) => {
                if (line.startsWith("Filesystem"))
                    return;

                const fields = line.trim().split(/\s+/);
                const total = Number(fields[1]);
                const used = Number(fields[2]);
                if (fields.length < 6 || !Number.isFinite(total) || !Number.isFinite(used)
                        || total <= 0 || used < 0 || used > total) {
                    root.diagnosticsError = "Received invalid disk diagnostics.";
                    root.diagnosticsAvailable = false;
                    return;
                }

                root.diskTotal = total;
                root.diskUsed = used;
                root.diagnosticsAvailable = root.cpuUsageReady && root.cpuCores > 0;
                root.diagnosticsError = "";
            }
        }

        stderr: SplitParser {
            splitMarker: "\n"
            onRead: (line) => {
                if (line.trim())
                    root.diagnosticsError = line.trim();
            }
        }
    }

    Process {
        id: webcamProcess

        command: ["sh", "-c", `
if ! command -v fuser >/dev/null 2>&1; then exit 127; fi
used=0
for device in /dev/video*; do
    [ -e "$device" ] || continue
    if fuser -s "$device" >/dev/null 2>&1; then
        used=1
        break
    fi
done
printf '%s\\n' "$used"
`]
        onExited: (exitCode) => {
            if (exitCode !== 0) {
                root.webcamInUse = false;
                if (!root.webcamDetectionFailed)
                    console.warn("Could not detect webcam use; check that fuser is installed.");
                root.webcamDetectionFailed = true;
            } else {
                root.webcamDetectionFailed = false;
            }
        }

        stdout: SplitParser {
            splitMarker: "\n"
            onRead: (line) => {
                const result = line.trim();
                if (result === "1")
                    root.webcamInUse = true;
                else if (result === "0")
                    root.webcamInUse = false;
            }
        }
    }
}
