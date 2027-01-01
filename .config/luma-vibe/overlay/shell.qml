import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: root

    // Live 60fps visual state streamed directly from `luma-vibe stream` stdout (<5ms latency)
    property bool vibeOn: false
    property bool playing: false
    property bool overviewOpen: false
    property color c1: "#45d396"
    property color c2: "#589ce8"
    property color ic1: "#254d3f"
    property color ic2: "#263f5a"
    property color glowColor: "#45d396"
    property real angle: 45
    property real borderW: 2
    property real borderOpacity: 0.90
    property real coreGlow: 0.45
    property real washGlow: 0.25
    property int coreBlur: 11
    property int washBlur: 28
    property real crestBoost: 0.18
    property real bass: 0
    property real kick: 0
    property real dropEnv: 0
    property real unfocMul: 0.36

    // Tracked Niri window geometry (event-driven, zero polling!)
    property int activeWorkspaceId: -1
    property var allWindows: []
    property int focusedId: -1
    property bool transitioning: false

    Timer {
        id: transitionTimer
        interval: 260
        repeat: false
        onTriggered: root.transitioning = false
    }

    function triggerTransition() {
        root.transitioning = true;
        transitionTimer.restart();
    }

    readonly property var visibleWindows: {
        var out = [];
        if (root.overviewOpen || root.activeWorkspaceId < 0) return out;
        for (var i = 0; i < root.allWindows.length; i++) {
            var w = root.allWindows[i];
            if (w.workspace_id !== root.activeWorkspaceId) continue;
            var lay = w.layout;
            if (!lay || !lay.tile_pos_in_workspace_view || !lay.tile_size) continue;
            // Align to tile bounds so the RGB border occupies Niri's exact native border slot
            var x = lay.tile_pos_in_workspace_view[0];
            var y = lay.tile_pos_in_workspace_view[1];
            var ww = lay.tile_size[0];
            var hh = lay.tile_size[1];
            if (ww <= 10 || hh <= 10) continue;
            if (x + ww < -20 || x > 4000) continue;
            // Matches config.kdl geometry-corner-radius 12 (+ outer stroke alignment)
            out.push({
                id: w.id,
                x: x,
                y: y,
                w: ww,
                h: hh,
                r: 13,
                focused: (w.id === root.focusedId) || !!w.is_focused
            });
        }
        return out;
    }

    function applyNiriEvent(line) {
        if (!line) return;
        try {
            var ev = JSON.parse(line);
            if (ev.WorkspacesChanged) {
                var ws = ev.WorkspacesChanged.workspaces || [];
                for (var i = 0; i < ws.length; i++) {
                    if (ws[i].is_focused) {
                        root.activeWorkspaceId = ws[i].id;
                        if (ws[i].active_window_id !== null && ws[i].active_window_id !== undefined)
                            root.focusedId = ws[i].active_window_id;
                    }
                }
            } else if (ev.WorkspaceActivated) {
                if (ev.WorkspaceActivated.focused) {
                    if (root.activeWorkspaceId !== ev.WorkspaceActivated.id)
                        root.triggerTransition();
                    root.activeWorkspaceId = ev.WorkspaceActivated.id;
                }
            } else if (ev.OverviewOpenedOrClosed) {
                root.overviewOpen = !!ev.OverviewOpenedOrClosed.is_open;
            } else if (ev.WindowsChanged) {
                root.allWindows = ev.WindowsChanged.windows || [];
                for (var j = 0; j < root.allWindows.length; j++) {
                    if (root.allWindows[j].is_focused) {
                        root.focusedId = root.allWindows[j].id;
                        root.activeWorkspaceId = root.allWindows[j].workspace_id;
                    }
                }
            } else if (ev.WindowFocusChanged) {
                var fid = ev.WindowFocusChanged.id;
                root.focusedId = (fid === null || fid === undefined) ? -1 : fid;
                var copy = root.allWindows.slice();
                for (var k = 0; k < copy.length; k++) {
                    var nw = Object.assign({}, copy[k]);
                    nw.is_focused = (nw.id === root.focusedId);
                    copy[k] = nw;
                }
                root.allWindows = copy;
            } else if (ev.WindowOpenedOrChanged) {
                var w = ev.WindowOpenedOrChanged.window;
                if (w) {
                    var arr = root.allWindows.slice();
                    var found = false;
                    for (var m = 0; m < arr.length; m++) {
                        if (arr[m].id === w.id) { arr[m] = w; found = true; break; }
                    }
                    if (!found) arr.push(w);
                    if (w.is_focused) {
                        root.focusedId = w.id;
                        root.activeWorkspaceId = w.workspace_id;
                    }
                    root.allWindows = arr;
                }
            } else if (ev.WindowClosed) {
                var cid = ev.WindowClosed.id;
                var kept = [];
                for (var n = 0; n < root.allWindows.length; n++) {
                    if (root.allWindows[n].id !== cid) kept.push(root.allWindows[n]);
                }
                root.allWindows = kept;
            } else if (ev.WindowLayoutsChanged) {
                var changes = ev.WindowLayoutsChanged.changes || [];
                if (changes.length > 0) {
                    root.triggerTransition();
                    var map = {};
                    for (var c = 0; c < changes.length; c++) map[changes[c][0]] = changes[c][1];
                    var updated = root.allWindows.slice();
                    for (var u = 0; u < updated.length; u++) {
                        var id = updated[u].id;
                        if (map[id]) {
                            var uw = Object.assign({}, updated[u]);
                            uw.layout = map[id];
                            updated[u] = uw;
                        }
                    }
                    root.allWindows = updated;
                }
            }
        } catch (e) {}
    }

    function applyFrame(line) {
        if (!line) return;
        try {
            var f = JSON.parse(line);
            root.vibeOn = true;
            root.playing = !!f.playing;
            if (f.c1) root.c1 = f.c1;
            if (f.c2) root.c2 = f.c2;
            if (f.ic1) root.ic1 = f.ic1;
            if (f.ic2) root.ic2 = f.ic2;
            if (f.gc) root.glowColor = f.gc;
            if (f.a !== undefined) root.angle = f.a;
            if (f.w !== undefined) root.borderW = f.w;
            if (f.o !== undefined) root.borderOpacity = f.o;
            if (f.cg !== undefined) root.coreGlow = f.cg;
            if (f.wg !== undefined) root.washGlow = f.wg;
            if (f.cb !== undefined) root.coreBlur = f.cb;
            if (f.wb !== undefined) root.washBlur = f.wb;
            if (f.cr !== undefined) root.crestBoost = f.cr;
            if (f.b !== undefined) root.bass = f.b;
            if (f.k !== undefined) root.kick = f.k;
            if (f.d !== undefined) root.dropEnv = f.d;
            if (f.u !== undefined) root.unfocMul = f.u;
        } catch (e) {}
    }

    Process {
        id: niriStream
        command: ["niri", "msg", "--json", "event-stream"]
        running: true
        stdout: SplitParser {
            onRead: function (data) { root.applyNiriEvent(data.trim()); }
        }
        onExited: restartNiri.start()
    }

    Timer {
        id: restartNiri
        interval: 800
        repeat: false
        onTriggered: niriStream.running = true
    }

    Process {
        id: vibeStream
        command: ["/home/luma/.local/bin/luma-vibe", "stream"]
        running: true
        stdout: SplitParser {
            onRead: function (data) { root.applyFrame(data.trim()); }
        }
        onExited: function (exitCode) {
            if (exitCode === 0) Qt.quit();
        }
    }

    // 100% click-through Top-layer overlay (never covers DMS popouts, OSD, or launcher)
    PanelWindow {
        id: overlay
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "luma-vibe-overlay"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.exclusiveZone: -1
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        mask: Region {}

        Repeater {
            model: root.visibleWindows

            Item {
                id: winBox
                readonly property bool foc: !!modelData.focused
                readonly property real rad: modelData.r
                // 64px transparent buffer margin so even wide 48px Gaussian wash decays cleanly to alpha=0
                readonly property real pad: 64
                readonly property real strokeW: foc ? root.borderW : Math.max(1, root.borderW * 0.65)
                readonly property real diag: Math.hypot(width + pad * 2, height + pad * 2) * 1.15
                readonly property real finalOpacity: foc
                    ? root.borderOpacity
                    : (root.borderOpacity * Math.max(0.18, root.unfocMul))
                readonly property color crestColor: Qt.lighter(
                    Qt.tint(root.c1, Qt.rgba(root.c2.r, root.c2.g, root.c2.b, 0.35)),
                    1.0 + root.crestBoost
                )

                x: modelData.x
                y: modelData.y
                width: modelData.w
                height: modelData.h
                visible: false
                opacity: root.transitioning ? 0.0 : 1.0
                Behavior on opacity {
                    NumberAnimation { duration: 110; easing.type: Easing.OutCubic }
                }

                // Padded 3-stop traveling-crest liquid gradient source
                Item {
                    id: gradSource
                    x: -winBox.pad
                    y: -winBox.pad
                    width: winBox.width + winBox.pad * 2
                    height: winBox.height + winBox.pad * 2
                    clip: true
                    visible: false
                    layer.enabled: true

                    Rectangle {
                        width: winBox.diag
                        height: winBox.diag
                        anchors.centerIn: parent
                        rotation: root.angle
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0.0; color: winBox.foc ? root.c1 : root.ic1 }
                            GradientStop { position: 0.48; color: winBox.foc ? winBox.crestColor : root.ic1 }
                            GradientStop { position: 1.0; color: winBox.foc ? root.c2 : root.ic2 }
                        }
                    }
                }

                Item {
                    id: ringMask
                    x: -winBox.pad
                    y: -winBox.pad
                    width: winBox.width + winBox.pad * 2
                    height: winBox.height + winBox.pad * 2
                    visible: false
                    layer.enabled: true

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: winBox.pad
                        radius: winBox.rad
                        color: "transparent"
                        border.width: winBox.strokeW
                        border.color: "#ffffff"
                    }
                }

                // Slightly thicker mask so wide atmospheric wash feels genuinely emissive
                Item {
                    id: washMask
                    x: -winBox.pad
                    y: -winBox.pad
                    width: winBox.width + winBox.pad * 2
                    height: winBox.height + winBox.pad * 2
                    visible: false
                    layer.enabled: true

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: winBox.pad
                        radius: winBox.rad
                        color: "transparent"
                        border.width: winBox.strokeW + 2.5
                        border.color: "#ffffff"
                    }
                }

                // Lobe 2 — Wide Atmospheric Wall Wash (slow ~300ms bass/drop swell)
                MultiEffect {
                    anchors.fill: washMask
                    source: gradSource
                    maskEnabled: true
                    maskSource: washMask
                    autoPaddingEnabled: false
                    blurEnabled: true
                    blur: 1.0
                    blurMax: Math.max(12, Math.min(48, root.washBlur))
                    visible: winBox.foc && root.washGlow > 0.02
                    opacity: Math.min(0.75, root.washGlow * Math.sqrt(root.borderOpacity))
                }

                // Lobe 1 — Tight Hot Specular Rim (fast ~90ms kick phosphor flash)
                MultiEffect {
                    anchors.fill: ringMask
                    source: gradSource
                    maskEnabled: true
                    maskSource: ringMask
                    autoPaddingEnabled: false
                    blurEnabled: true
                    blur: 0.78
                    blurMax: Math.max(6, Math.min(18, root.coreBlur))
                    visible: winBox.foc && root.coreGlow > 0.02
                    opacity: Math.min(0.95, root.coreGlow * Math.sqrt(root.borderOpacity))
                }

                // Core — Razor-crisp 60fps main gradient border with independent Border Opacity
                MultiEffect {
                    anchors.fill: ringMask
                    source: gradSource
                    maskEnabled: true
                    maskSource: ringMask
                    autoPaddingEnabled: false
                    opacity: winBox.finalOpacity
                }
            }
        }
    }
}
