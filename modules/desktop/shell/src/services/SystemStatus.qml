pragma Singleton
import QtQuick
import Quickshell.Io
import "../theme"

QtObject {
    id: root
    property int cpu: -1
    property var cpuHistory: [0, 0, 0, 0]
    property var previousCpu: null
    property string currentInputMethod: ""
    readonly property string keyboard: currentInputMethod === "mozc" ? "jp" : Theme.values.keyboard
    property bool inputMethodAvailable: false
    readonly property bool inputMethodBusy: inputMethodWriter.running
    property string inputMethodError: ""

    function refreshInputMethod() {
        if (!inputMethodReader.running && !inputMethodWriter.running)
            inputMethodReader.running = true;
    }
    function toggleInputMethod() {
        if (!inputMethodAvailable || inputMethodBusy)
            return;
        inputMethodError = "";
        inputMethodWriter.command = [Theme.values.commands.inputMethod, "--check", "-s", currentInputMethod === "mozc" ? "keyboard-" + Theme.values.keyboard : "mozc"];
        inputMethodWriter.running = true;
    }
    property FileView cpuFile: FileView {
        path: "/proc/stat"
        onLoaded: {
            const fields = text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number);
            if (fields.length !== 8 || fields.some(n => !Number.isFinite(n)))
                return;
            const total = fields.reduce((a, b) => a + b, 0);
            const idle = fields[3] + fields[4];
            if (root.previousCpu && total > root.previousCpu.total) {
                root.cpu = Math.max(0, Math.min(100, Math.round(100 * (1 - (idle - root.previousCpu.idle) / (total - root.previousCpu.total)))));
                root.cpuHistory = root.cpuHistory.slice(-3).concat([root.cpu]);
            }
            root.previousCpu = {
                total,
                idle
            };
        }
    }
    property Timer cpuTimer: Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: root.cpuFile.reload()
    }
    property Process inputMethodReader: Process {
        property string result: ""
        command: [Theme.values.commands.inputMethod, "--check", "-n"]
        running: true
        onRunningChanged: if (running)
            result = ""
        stdout: StdioCollector {
            onStreamFinished: root.inputMethodReader.result = text.trim()
        }
        stderr: StdioCollector {}
        onExited: (code, status) => {
            root.inputMethodAvailable = code === 0 && (result === "mozc" || result === "keyboard-" + Theme.values.keyboard);
            if (root.inputMethodAvailable)
                root.currentInputMethod = result;
        }
    }
    property Process inputMethodWriter: Process {
        stdout: StdioCollector {}
        stderr: StdioCollector {}
        onExited: (code, status) => {
            root.inputMethodError = code === 0 ? "" : "Could not switch input method. Check that Fcitx 5 is running.";
            Qt.callLater(root.refreshInputMethod);
        }
    }
    property Timer inputMethodTimer: Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.refreshInputMethod()
    }
}
