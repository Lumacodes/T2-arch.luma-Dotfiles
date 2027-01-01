import QtQuick
import Quickshell.Io
import qs.Common
import qs.Services
import qs.Modules.Plugins
import qs.DCommon.Widgets

PluginComponent {
    id: root

    // MPRIS state
    readonly property var player: MprisController.activePlayer
    readonly property bool hasPlayer: !!player && (MprisController.stableTitle || "").length > 0
    readonly property bool isPlaying: !!player && player.playbackState === 1
    readonly property string trackTitle: MprisController.stableTitle || "No Media"
    readonly property string trackArtist: MprisController.stableArtist || ""
    readonly property string artUrl: (player && player.trackArtUrl) ? String(player.trackArtUrl) : ""

    // Vibe Engine live telemetry
    property bool vibeEnabled: false
    property bool audioPlaying: false
    property bool beat: false
    property bool drop: false
    property int bpm: 0
    property real bass: 0
    property real kick: 0
    property real mid: 0
    property real high: 0
    property real amp: 0
    property var bars: [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
    property color accentColor: "#86c9da"
    property color accentColor2: "#bb8edc"
    property int activeTab: 0 // 0 = Look, 1 = Audio

    property var cfg: ({
        enabled: false,
        audio_reactive: true,
        preset: "cyberpunk",
        speed: 1.0,
        smoothness: 0.65,
        glow: 0.85,
        glow_style: "aura",
        saturation: 1.0,
        sensitivity: 1.10,
        bass_sensitivity: 1.25,
        beat_reactivity: 1.0,
        border_width: 2,
        border_opacity: 0.90,
        focused_intensity: 1.0,
        unfocused_intensity: 0.36
    })

    readonly property var presetList: [
        { id: "cyberpunk", label: "Cyberpunk", c1: "#f264a0", c2: "#47d7e8" },
        { id: "aurora", label: "Aurora", c1: "#45d396", c2: "#589ce8" },
        { id: "rainbow", label: "Rainbow", c1: "#ff6b81", c2: "#47e2d5" },
        { id: "neon_purple", label: "Violet", c1: "#9f6bff", c2: "#e86ad0" },
        { id: "synthwave", label: "Synthwave", c1: "#ff8552", c2: "#d859c8" },
        { id: "minimal", label: "Minimal", c1: "#7fb8c9", c2: "#9f94c9" }
    ]

    popoutWidth: 360
    popoutHeight: 0

    // Fast, zero-fork live telemetry via FileView (no Python spawning at 12Hz!)
    function applyStatusJson(raw) {
        const line = (raw || "").trim();
        if (!line) return;
        try {
            const obj = JSON.parse(line);
            root.vibeEnabled = !!obj.enabled;
            root.audioPlaying = !!obj.playing;
            root.beat = !!obj.beat;
            root.drop = !!obj.drop;
            root.bpm = obj.bpm || 0;
            root.bass = obj.bass || 0;
            root.kick = obj.kick || 0;
            root.mid = obj.mid || 0;
            root.high = obj.high || 0;
            root.amp = obj.amp || 0;
            if (obj.bars && obj.bars.length >= 16) root.bars = obj.bars;
            if (obj.accent) root.accentColor = obj.accent;
            if (obj.accent2) root.accentColor2 = obj.accent2;
            if (obj.config) root.cfg = obj.config;
        } catch (e) {}
    }

    function refresh() {
        statusFile.reload();
    }

    function refreshFull() {
        if (!statusProc.running) statusProc.running = true;
    }

    function runCmd(args) {
        actionProc.command = ["/home/luma/.local/bin/luma-vibe"].concat(args);
        actionProc.running = true;
    }

    function setCfg(key, val) {
        var copy = Object.assign({}, root.cfg);
        copy[key] = val;
        root.cfg = copy;
        runCmd(["set", key, String(val)]);
    }

    function shortTitle(s, maxLen) {
        if (!s) return "";
        return s.length > maxLen ? s.slice(0, maxLen - 1) + "…" : s;
    }

    // Symmetrical center-weighted band lookup from TRUE mono 16-band spectrum (low->high)
    function waveLevel(i, count) {
        if (!root.vibeEnabled) return root.isPlaying ? (0.28 + 0.14 * ((i === 2) ? 1.0 : (i === 1 || i === 3 ? 0.6 : 0.25))) : 0.20;
        var map5 = [1, 3, 6, 10, 13];
        var idx = count === 5 ? map5[i] : i;
        return Math.max(0.18, Math.min(1.0, Number(root.bars[idx] || 0)));
    }

    Component.onCompleted: {
        refresh();
        refreshFull();
    }

    FileView {
        id: statusFile
        path: "/home/luma/.cache/luma-vibe/status.json"
        printErrors: false
        onLoaded: root.applyStatusJson(text())
    }

    Timer {
        interval: root.vibeEnabled ? 65 : 1400
        repeat: true
        running: true
        onTriggered: root.refresh()
    }

    Process {
        id: statusProc
        command: ["/home/luma/.local/bin/luma-vibe", "status"]
        running: false
        stdout: SplitParser {
            onRead: function (data) { root.applyStatusJson(data); }
        }
    }

    Process {
        id: actionProc
        running: false
        onExited: {
            root.refresh();
            root.refreshFull();
        }
    }

    // Pro Waybar/Caelestia gestures: right-click = Vibe, middle-click = play/pause, wheel = skip!
    pillRightClickAction: function () { root.runCmd(["toggle"]); }
    pillMiddleClickAction: function () { if (root.player) root.player.togglePlaying(); }
    pillWheelAction: function (wheelEvent) {
        if (!root.player) return;
        if (wheelEvent.angleDelta.y > 0) MprisController.next();
        else MprisController.previousOrRewind();
    }

    // ── Sleek Dynamic-Island Horizontal Pill (4 balanced elements max) ───────
    horizontalBarPill: Component {
        Row {
            spacing: 8

            // 1. Squircle album art with live gradient aura when Vibe ON
            //    (no infinite 60fps spin animation to avoid EGL buffer pressure on dms:bar)
            Rectangle {
                width: 20
                height: 20
                radius: root.isPlaying ? 10 : 6
                color: Theme.surfaceContainerHigh
                border.width: root.vibeEnabled ? 1.5 : 0
                border.color: root.drop ? "#ffffff" : root.accentColor
                clip: true
                anchors.verticalCenter: parent.verticalCenter
                Behavior on radius { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }

                Image {
                    anchors.fill: parent
                    source: root.artUrl
                    fillMode: Image.PreserveAspectCrop
                    visible: root.artUrl !== ""
                    smooth: true
                }

                DIcon {
                    anchors.centerIn: parent
                    name: "music_note"
                    size: 11
                    visible: root.artUrl === ""
                    color: root.vibeEnabled ? root.accentColor : Theme.surfaceVariantText
                }
            }

            // 2. Clean single-line title (capped width so track switches never shift the bar)
            StyledText {
                visible: root.hasPlayer
                text: root.shortTitle(root.trackTitle, 14)
                wrapMode: Text.NoWrap
                elide: Text.ElideRight
                font.pixelSize: Theme.barTextSize(root.barThickness, root.barConfig?.fontScale, root.barConfig?.maximizeWidgetText)
                font.weight: Font.Medium
                font.letterSpacing: 0.2
                color: root.isPlaying ? Theme.surfaceText : Theme.surfaceVariantText
                anchors.verticalCenter: parent.verticalCenter
            }

            // 3. Mirror-centered 5-band smooth FFT waveform
            Row {
                spacing: 2
                height: 14
                anchors.verticalCenter: parent.verticalCenter

                Repeater {
                    model: 5
                    Rectangle {
                        width: 3
                        radius: 1.5
                        property real lvl: root.waveLevel(index, 5)
                        height: Math.max(3, Math.round(lvl * 14))
                        anchors.verticalCenter: parent.verticalCenter
                        gradient: Gradient {
                            orientation: Gradient.Vertical
                            GradientStop { position: 0.0; color: root.vibeEnabled ? root.accentColor : Theme.surfaceVariantText }
                            GradientStop { position: 1.0; color: root.vibeEnabled ? root.accentColor2 : Theme.surfaceVariantText }
                        }
                        opacity: root.vibeEnabled ? 0.96 : (root.isPlaying ? 0.55 : 0.30)
                        Behavior on height { NumberAnimation { duration: 90; easing.type: Easing.OutQuad } }
                    }
                }
            }

            // 4. Minimal inline Vibe power dot (clean, quiet when OFF, luminous when ON)
            Item {
                width: 18; height: 18
                anchors.verticalCenter: parent.verticalCenter

                // Soft beat halo
                Rectangle {
                    anchors.centerIn: parent
                    width: root.drop ? 18 : (root.beat ? 15 : 12)
                    height: width
                    radius: width / 2
                    visible: root.vibeEnabled
                    color: Qt.rgba(root.accentColor.r, root.accentColor.g, root.accentColor.b, root.beat ? 0.32 : 0.16)
                    Behavior on width { NumberAnimation { duration: 90; easing.type: Easing.OutQuad } }
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: root.vibeEnabled ? 7 : 6
                    height: width
                    radius: width / 2
                    color: root.vibeEnabled ? root.accentColor : (vibeMa.containsMouse ? Theme.surfaceText : Theme.surfaceVariantText)
                    opacity: root.vibeEnabled ? 1.0 : 0.55
                    Behavior on width { NumberAnimation { duration: 140 } }
                }

                MouseArea {
                    id: vibeMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: function (mouse) {
                        mouse.accepted = true;
                        root.runCmd(["toggle"]);
                    }
                }
            }
        }
    }

    // ── Native Vertical Side Rail Pill (Left / Right Mirrored) ───────────────
    verticalBarPill: Component {
        Column {
            spacing: 7

            Rectangle {
                width: 20; height: 20
                radius: root.isPlaying ? 10 : 6
                color: Theme.surfaceContainerHigh
                border.width: root.vibeEnabled ? 1.5 : 0
                border.color: root.accentColor
                clip: true
                anchors.horizontalCenter: parent.horizontalCenter

                Image { anchors.fill: parent; source: root.artUrl; fillMode: Image.PreserveAspectCrop; visible: root.artUrl !== "" }
                DIcon { anchors.centerIn: parent; name: "music_note"; size: 11; visible: root.artUrl === ""; color: root.vibeEnabled ? root.accentColor : Theme.surfaceVariantText }
            }

            Column {
                spacing: 2
                anchors.horizontalCenter: parent.horizontalCenter
                Repeater {
                    model: 5
                    Rectangle {
                        height: 2.5; radius: 1.5
                        property real lvl: root.waveLevel(index, 5)
                        width: Math.max(4, Math.round(lvl * 16))
                        color: index % 2 === 0 ? (root.vibeEnabled ? root.accentColor : Theme.surfaceVariantText) : (root.vibeEnabled ? root.accentColor2 : Theme.surfaceVariantText)
                        anchors.left: root.isLeftBarEdge ? parent.left : undefined
                        anchors.right: root.isRightBarEdge ? parent.right : undefined
                        anchors.horizontalCenter: (!root.isLeftBarEdge && !root.isRightBarEdge) ? parent.horizontalCenter : undefined
                        Behavior on width { NumberAnimation { duration: 60 } }
                    }
                }
            }

            Item {
                width: 16; height: 16
                anchors.horizontalCenter: parent.horizontalCenter
                Rectangle {
                    anchors.centerIn: parent
                    width: root.vibeEnabled ? 7 : 6; height: width; radius: width / 2
                    color: root.vibeEnabled ? root.accentColor : Theme.surfaceVariantText
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: function (mouse) { mouse.accepted = true; root.runCmd(["toggle"]); }
                }
            }
        }
    }

    // ── Atmospheric Control Center Popout (Album-Art Hero + Progressive Tabs) ─
    popoutContent: Component {
        Column {
            width: parent.width
            spacing: 10
            padding: 14

            property real innerW: width - 28

            // Hero Now Playing Card with atmospheric album-art backdrop
            Rectangle {
                width: parent.innerW
                height: 112
                radius: 14
                color: "#0d0f14"
                clip: true
                border.width: 1
                border.color: root.vibeEnabled
                    ? Qt.rgba(root.accentColor.r, root.accentColor.g, root.accentColor.b, 0.55)
                    : Qt.rgba(1, 1, 1, 0.08)

                // Soft dimmed artwork backdrop
                Image {
                    anchors.fill: parent
                    source: root.artUrl
                    fillMode: Image.PreserveAspectCrop
                    visible: root.artUrl !== ""
                    opacity: 0.30
                    smooth: true
                }

                // Dark scrim + subtle accent wash
                Rectangle {
                    anchors.fill: parent
                    gradient: Gradient {
                        orientation: Gradient.Vertical
                        GradientStop { position: 0.0; color: Qt.rgba(0.05, 0.06, 0.09, 0.45) }
                        GradientStop { position: 1.0; color: Qt.rgba(0.04, 0.05, 0.07, 0.92) }
                    }
                }

                Column {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 10

                    Row {
                        width: parent.width
                        spacing: 11

                        Rectangle {
                            width: 48; height: 48; radius: 10
                            color: Qt.rgba(1, 1, 1, 0.06)
                            clip: true
                            border.width: 1
                            border.color: Qt.rgba(1, 1, 1, 0.12)
                            Image { anchors.fill: parent; source: root.artUrl; fillMode: Image.PreserveAspectCrop; visible: root.artUrl !== "" }
                            DIcon { anchors.centerIn: parent; name: "music_note"; size: 22; visible: root.artUrl === ""; color: root.accentColor }
                        }

                        Column {
                            width: parent.width - 125
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 2
                            StyledText {
                                width: parent.width
                                text: root.shortTitle(root.trackTitle, 24)
                                font.pixelSize: 13
                                font.weight: Font.DemiBold
                                color: "#f2f4f8"
                                elide: Text.ElideRight
                            }
                            StyledText {
                                width: parent.width
                                text: root.hasPlayer
                                    ? (root.trackArtist || (root.vibeEnabled && root.bpm > 0 ? root.bpm + " BPM" : "Playing"))
                                    : "Silent · arm Vibe anytime"
                                font.pixelSize: 11
                                color: Qt.rgba(0.85, 0.88, 0.93, 0.72)
                                elide: Text.ElideRight
                            }
                        }

                        // Sleek Vibe pill switch
                        Rectangle {
                            width: 54; height: 26; radius: 13
                            anchors.verticalCenter: parent.verticalCenter
                            color: root.vibeEnabled ? root.accentColor : Qt.rgba(1, 1, 1, 0.12)
                            Behavior on color { ColorAnimation { duration: 180 } }
                            StyledText {
                                anchors.centerIn: parent
                                text: root.vibeEnabled ? "VIBE" : "OFF"
                                font.pixelSize: 10
                                font.weight: Font.Bold
                                font.letterSpacing: 0.6
                                color: root.vibeEnabled ? "#090b10" : "#d8dde6"
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.runCmd(["toggle"])
                            }
                        }
                    }

                    // Bottom transport strip: Prev · Play/Pause · Next  +  BPM badge
                    Row {
                        width: parent.width
                        spacing: 10

                        Item {
                            width: 28; height: 28
                            anchors.verticalCenter: parent.verticalCenter
                            DIcon { anchors.centerIn: parent; name: "skip_previous"; size: 18; color: "#d8dde6" }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: MprisController.previousOrRewind() }
                        }

                        Rectangle {
                            width: 30; height: 30; radius: 15
                            anchors.verticalCenter: parent.verticalCenter
                            color: root.vibeEnabled ? root.accentColor : "#f2f4f8"
                            DIcon { anchors.centerIn: parent; name: root.isPlaying ? "pause" : "play_arrow"; size: 18; color: "#090b10" }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { if (root.player) root.player.togglePlaying(); } }
                        }

                        Item {
                            width: 28; height: 28
                            anchors.verticalCenter: parent.verticalCenter
                            DIcon { anchors.centerIn: parent; name: "skip_next"; size: 18; color: "#d8dde6" }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: MprisController.next() }
                        }

                        Item { width: parent.width - 178; height: 1 }

                        Rectangle {
                            height: 22
                            width: bpmLbl.implicitWidth + 14
                            radius: 11
                            anchors.verticalCenter: parent.verticalCenter
                            color: Qt.rgba(1, 1, 1, 0.08)
                            StyledText {
                                id: bpmLbl
                                anchors.centerIn: parent
                                text: root.vibeEnabled ? (root.bpm > 0 ? root.bpm + " BPM" : (root.audioPlaying ? "SYNC" : "LIVE")) : "IDLE"
                                font.pixelSize: 10
                                font.weight: Font.Bold
                                font.letterSpacing: 0.4
                                color: root.vibeEnabled ? root.accentColor : "#8b92a0"
                            }
                        }
                    }
                }
            }

            // Segmented animated tab bar: Look | Audio
            Rectangle {
                width: parent.innerW
                height: 30
                radius: 9
                color: Theme.surfaceContainerHigh

                Rectangle {
                    width: (parent.width - 6) / 2
                    height: 24
                    radius: 7
                    y: 3
                    x: root.activeTab === 0 ? 3 : (parent.width / 2)
                    color: Qt.rgba(root.accentColor.r, root.accentColor.g, root.accentColor.b, 0.20)
                    border.width: 1
                    border.color: Qt.rgba(root.accentColor.r, root.accentColor.g, root.accentColor.b, 0.55)
                    Behavior on x { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
                }

                Row {
                    anchors.fill: parent
                    Repeater {
                        model: ["Look", "Audio"]
                        Item {
                            width: parent.width / 2
                            height: parent.height
                            StyledText {
                                anchors.centerIn: parent
                                text: modelData
                                font.pixelSize: 11
                                font.weight: root.activeTab === index ? Font.DemiBold : Font.Medium
                                color: root.activeTab === index ? root.accentColor : Theme.surfaceVariantText
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.activeTab = index
                            }
                        }
                    }
                }
            }

            // ── TAB 0: Look (Wallpaper Match + 2x3 Presets + Sliders) ────────
            Column {
                visible: root.activeTab === 0
                width: parent.innerW
                spacing: 8

                // Full-width Wallpaper Sync hero chip (zero orphan grid slot!)
                Rectangle {
                    width: parent.width
                    height: 30
                    radius: 8
                    property bool active: root.cfg.preset === "wallpaper"
                    color: active ? Qt.rgba(root.accentColor.r, root.accentColor.g, root.accentColor.b, 0.20) : Theme.surfaceContainerHigh
                    border.width: active ? 1 : 0
                    border.color: root.accentColor

                    Row {
                        anchors.centerIn: parent
                        spacing: 7
                        Rectangle {
                            width: 18; height: 6; radius: 3
                            gradient: Gradient {
                                orientation: Gradient.Horizontal
                                GradientStop { position: 0.0; color: root.accentColor }
                                GradientStop { position: 1.0; color: root.accentColor2 }
                            }
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        StyledText {
                            text: "Match Active Wallpaper"
                            font.pixelSize: 11
                            font.weight: parent.parent.active ? Font.DemiBold : Font.Medium
                            color: parent.parent.active ? Theme.surfaceText : Theme.surfaceVariantText
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.runCmd(["preset", "wallpaper"])
                    }
                }

                Grid {
                    width: parent.width
                    columns: 2
                    spacing: 6

                    Repeater {
                        model: root.presetList
                        Rectangle {
                            width: (parent.width - 6) / 2
                            height: 28
                            radius: 8
                            property bool active: root.cfg.preset === modelData.id
                            color: active ? Qt.rgba(root.accentColor.r, root.accentColor.g, root.accentColor.b, 0.16) : Theme.surfaceContainerHigh
                            border.width: active ? 1 : 0
                            border.color: modelData.c1

                            Row {
                                anchors.left: parent.left
                                anchors.leftMargin: 10
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 7
                                Rectangle {
                                    width: 16; height: 6; radius: 3
                                    gradient: Gradient {
                                        orientation: Gradient.Horizontal
                                        GradientStop { position: 0.0; color: modelData.c1 }
                                        GradientStop { position: 1.0; color: modelData.c2 }
                                    }
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                                StyledText {
                                    text: modelData.label
                                    font.pixelSize: 11
                                    font.weight: parent.parent.active ? Font.DemiBold : Font.Normal
                                    color: parent.parent.active ? Theme.surfaceText : Theme.surfaceVariantText
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.runCmd(["preset", modelData.id])
                            }
                        }
                    }
                }

                // Compact 3-mode optical glow profile (Crisp / Aura / Stage)
                Row {
                    width: parent.width
                    spacing: 6
                    Repeater {
                        model: [
                            { id: "crisp", label: "Crisp" },
                            { id: "aura",  label: "Aura" },
                            { id: "stage", label: "Stage" }
                        ]
                        Rectangle {
                            width: (parent.width - 12) / 3
                            height: 26
                            radius: 7
                            property bool active: (root.cfg.glow_style || "aura") === modelData.id
                            color: active
                                ? Qt.rgba(root.accentColor.r, root.accentColor.g, root.accentColor.b, 0.22)
                                : Theme.surfaceContainerHigh
                            border.width: active ? 1 : 0
                            border.color: root.accentColor
                            StyledText {
                                anchors.centerIn: parent
                                text: modelData.label
                                font.pixelSize: 11
                                font.weight: parent.active ? Font.DemiBold : Font.Medium
                                color: parent.active ? Theme.surfaceText : Theme.surfaceVariantText
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.setCfg("glow_style", modelData.id)
                            }
                        }
                    }
                }

                Column {
                    width: parent.width
                    spacing: 3
                    Repeater {
                        model: [
                            { key: "speed", label: "Velocity", min: 20, max: 300, scale: 100, unit: "%" },
                            { key: "smoothness", label: "Smoothness", min: 20, max: 100, scale: 100, unit: "%" },
                            { key: "glow", label: "Ambient Glow", min: 0, max: 150, scale: 100, unit: "%" },
                            { key: "saturation", label: "Saturation", min: 30, max: 130, scale: 100, unit: "%" },
                            { key: "border_width", label: "Border Width", min: 1, max: 5, scale: 1, unit: "px" },
                            { key: "border_opacity", label: "Border Opacity", min: 10, max: 100, scale: 100, unit: "%" },
                            { key: "unfocused_intensity", label: "Unfocused Dim", min: 0, max: 90, scale: 100, unit: "%" }
                        ]
                        Column {
                            width: parent.width
                            StyledText { text: modelData.label; font.pixelSize: 10; color: Theme.surfaceVariantText }
                            DSlider {
                                width: parent.width
                                minimum: modelData.min
                                maximum: modelData.max
                                step: modelData.scale === 1 ? 1 : 5
                                value: Math.round(Number(root.cfg[modelData.key] ?? 0) * modelData.scale)
                                unit: modelData.unit
                                showValue: true
                                onSliderDragFinished: function (finalValue) {
                                    root.setCfg(modelData.key, modelData.scale === 1 ? finalValue : (finalValue / modelData.scale));
                                }
                            }
                        }
                    }
                }
            }

            // ── TAB 1: Audio Intelligence ────────────────────────────────────
            Column {
                visible: root.activeTab === 1
                width: parent.innerW
                spacing: 8

                DToggle {
                    width: parent.width
                    text: "Audio Reactivity"
                    checked: !!root.cfg.audio_reactive
                    onToggled: function (checked) { root.setCfg("audio_reactive", checked); }
                }

                // Live 16-band mirror-gradient FFT analyzer
                Rectangle {
                    width: parent.width
                    height: 60
                    radius: 10
                    color: "#0c0e13"
                    border.width: 1
                    border.color: Qt.rgba(1, 1, 1, 0.06)

                    Row {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 3
                        Repeater {
                            model: 16
                            Rectangle {
                                width: Math.max(2, (parent.width - 15 * 3) / 16)
                                property real lvl: root.vibeEnabled ? Math.max(0.09, Math.min(1.0, Number(root.bars[index] || 0))) : 0.09
                                height: Math.round(lvl * (parent.height - 2))
                                radius: 2
                                anchors.verticalCenter: parent.verticalCenter
                                gradient: Gradient {
                                    orientation: Gradient.Vertical
                                    GradientStop { position: 0.0; color: index < 3 ? root.accentColor : (index < 10 ? root.accentColor2 : "#f0c553") }
                                    GradientStop { position: 1.0; color: Qt.rgba(root.accentColor.r, root.accentColor.g, root.accentColor.b, 0.45) }
                                }
                                Behavior on height { NumberAnimation { duration: 55; easing.type: Easing.OutQuad } }
                            }
                        }
                    }
                }

                // Bass / Kick / Mid / High razor meters
                Row {
                    width: parent.width
                    spacing: 8
                    Repeater {
                        model: [
                            { label: "BASS", val: root.bass, col: root.accentColor },
                            { label: "KICK", val: root.kick, col: "#ff6b81" },
                            { label: "MID", val: root.mid, col: root.accentColor2 },
                            { label: "HIGH", val: root.high, col: "#f0c553" }
                        ]
                        Column {
                            width: (parent.width - 24) / 4
                            spacing: 3
                            Rectangle {
                                width: parent.width; height: 4; radius: 2
                                color: Theme.surfaceContainerHighest
                                Rectangle {
                                    width: Math.max(2, parent.width * Math.min(1.0, modelData.val))
                                    height: parent.height; radius: 2; color: modelData.col
                                    Behavior on width { NumberAnimation { duration: 55 } }
                                }
                            }
                            StyledText { text: modelData.label; font.pixelSize: 9; font.letterSpacing: 0.5; color: Theme.surfaceVariantText }
                        }
                    }
                }

                Column {
                    width: parent.width
                    spacing: 3
                    Repeater {
                        model: [
                            { key: "sensitivity", label: "Audio Sensitivity", min: 40, max: 250, scale: 100, unit: "%" },
                            { key: "bass_sensitivity", label: "Bass Sensitivity", min: 40, max: 250, scale: 100, unit: "%" },
                            { key: "beat_reactivity", label: "Beat Detection", min: 0, max: 200, scale: 100, unit: "%" }
                        ]
                        Column {
                            width: parent.width
                            StyledText { text: modelData.label; font.pixelSize: 10; color: Theme.surfaceVariantText }
                            DSlider {
                                width: parent.width
                                minimum: modelData.min
                                maximum: modelData.max
                                step: 5
                                value: Math.round(Number(root.cfg[modelData.key] ?? 1) * modelData.scale)
                                unit: modelData.unit
                                showValue: true
                                onSliderDragFinished: function (finalValue) {
                                    root.setCfg(modelData.key, finalValue / modelData.scale);
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
