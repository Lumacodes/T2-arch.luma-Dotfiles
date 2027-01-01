import QtQuick
import Quickshell.Io
import qs.Common
import qs.Services
import qs.Modules.Plugins
import qs.DCommon.Widgets

PluginComponent {
    id: root

    property string gpuLabel: "ECO"
    property string gpuClass: "igpu"
    property double _lastToggleMs: 0

    // Prevent DMS DBarHoverController from triggering pillClickAction on hover!
    function triggerHoverPopout() {
        return;
    }

    function refreshStatus() {
        if (!statusProc.running) {
            statusProc.running = true;
        }
    }

    function toggleGpu() {
        const now = Date.now();
        if (toggleProc.running || (now - root._lastToggleMs) < 1500) {
            return;
        }
        root._lastToggleMs = now;
        toggleProc.running = true;
    }

    function labelColor() {
        if (root.gpuClass === "hot") return Theme.error;
        if (root.gpuClass === "dgpu") return Theme.warning;
        return Theme.surfaceText;
    }

    Component.onCompleted: {
        refreshStatus();
    }

    Timer {
        id: pollTimer
        interval: 4000
        repeat: true
        running: true
        onTriggered: root.refreshStatus()
    }

    Process {
        id: statusProc
        command: ["/home/luma/.local/bin/t2-gpu-status"]
        running: false

        stdout: SplitParser {
            onRead: function (data) {
                const line = data.trim();
                if (!line) return;
                try {
                    const obj = JSON.parse(line);
                    root.gpuLabel = obj.text || "ECO";
                    root.gpuClass = obj.class || "igpu";
                } catch (e) {
                    root.gpuLabel = line;
                }
            }
        }
    }

    Process {
        id: toggleProc
        command: ["/home/luma/.local/bin/t2-gpu-toggle"]
        running: false

        onExited: function () {
            root.refreshStatus();
        }
    }

    pillClickAction: function () {
        root.toggleGpu();
    }

    horizontalBarPill: Component {
        Row {
            spacing: Theme.spacingXS

            DIcon {
                name: root.gpuClass === "dgpu" || root.gpuClass === "hot" ? "bolt" : "memory"
                size: Theme.iconSize - 6
                color: root.labelColor()
                anchors.verticalCenter: parent.verticalCenter
            }

            StyledText {
                text: root.gpuLabel
                wrapMode: Text.NoWrap
                font.pixelSize: Theme.barTextSize(root.barThickness, root.barConfig?.fontScale, root.barConfig?.maximizeWidgetText)
                font.weight: Font.Medium
                color: root.labelColor()
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }

    verticalBarPill: Component {
        Column {
            spacing: Theme.spacingXS

            DIcon {
                name: root.gpuClass === "dgpu" || root.gpuClass === "hot" ? "bolt" : "memory"
                size: Theme.iconSize - 6
                color: root.labelColor()
                anchors.horizontalCenter: parent.horizontalCenter
            }

            StyledText {
                text: root.gpuLabel
                wrapMode: Text.NoWrap
                font.pixelSize: Theme.barTextSize(root.barThickness, root.barConfig?.fontScale, root.barConfig?.maximizeWidgetText)
                font.weight: Font.Medium
                color: root.labelColor()
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }
    }
}
