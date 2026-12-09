import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire

PanelWindow {
    id: win
    function pickScreen() {
        const n = Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : "";
        for (let i = 0; i < Quickshell.screens.length; i++)
            if (Quickshell.screens[i].name === n) return Quickshell.screens[i];
        return Quickshell.screens[0];
    }
    screen: pickScreen()
    anchors { top: true; left: true }
    margins { top: 54; left: 22 }
    implicitWidth: 420
    implicitHeight: outputsOpen ? 214 + sinks.length * 28 + 10 : 214
    color: "transparent"
    exclusionMode: "Ignore"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    WlrLayershell.namespace: "mediapanel"

    property bool outputsOpen: false
    readonly property string home: Quickshell.env("HOME")
    readonly property var player: {
        const ps = Mpris.players.values;
        for (let i = 0; i < ps.length; i++) if (ps[i].isPlaying) return ps[i];
        return ps.length > 0 ? ps[0] : null;
    }
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var sinks: Pipewire.nodes.values.filter(n => n.isSink && n.isStream === false && n.audio)
    PwObjectTracker { objects: win.sinks }

    Timer { interval: 1000; repeat: true; running: win.player !== null
            onTriggered: if (win.player) win.player.positionChanged() }

    function fmt(s) { s = Math.max(0, Math.floor(s || 0)); return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0"); }
    function nudge(d) { if (sink && sink.audio) sink.audio.volume = Math.max(0, Math.min(1, sink.audio.volume + d)); }

    component Btn: Rectangle {
        id: b
        property string label
        property bool big: false
        signal clicked()
        width: big ? 44 : 34; height: big ? 44 : 34; radius: height / 2
        color: ma.containsMouse ? "#40ffffff" : (big ? "#26ffffff" : "transparent")
        border.width: big ? 1 : 0; border.color: "#55ffffff"
        Text { anchors.centerIn: parent; text: b.label; color: "white"
               font.pixelSize: b.big ? 18 : 14; font.family: "JetBrainsMono Nerd Font" }
        MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; onClicked: b.clicked() }
    }
    Rectangle {
        anchors.fill: parent; radius: 14
        color: "#8c0e0e0e"; border.width: 1; border.color: "#33ffffff"
        focus: true
        Keys.onEscapePressed: Qt.quit()
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 14; spacing: 10
            RowLayout {
                spacing: 12
                Rectangle { width: 92; height: 92; radius: 8; color: "#22ffffff"; clip: true
                    Image { anchors.fill: parent; fillMode: Image.PreserveAspectCrop; asynchronous: true
                            source: win.player ? win.player.trackArtUrl : "" } }
                ColumnLayout {
                    Layout.fillWidth: true; spacing: 2
                    Text { text: win.player ? win.player.identity : "Nothing playing"; color: "#99ffffff"; font.pixelSize: 11; font.family: "Inter" }
                    Text { Layout.fillWidth: true; elide: Text.ElideRight; text: win.player ? win.player.trackTitle : ""
                           color: "white"; font.pixelSize: 16; font.bold: true; font.family: "Inter" }
                    Text { Layout.fillWidth: true; elide: Text.ElideRight; text: win.player ? win.player.trackArtist : ""
                           color: "#ccffffff"; font.pixelSize: 12; font.family: "Inter" }
                    Rectangle { Layout.fillWidth: true; Layout.topMargin: 6; height: 4; radius: 2; color: "#33ffffff"
                        Rectangle { height: parent.height; radius: 2; color: "white"
                            width: (win.player && win.player.length > 0) ? parent.width * win.player.position / win.player.length : 0 } }
                    Text { text: win.player ? win.fmt(win.player.position) + " / " + win.fmt(win.player.length) : ""
                           color: "#99ffffff"; font.pixelSize: 10; font.family: "Inter" }
                }
            }
            RowLayout {
                Layout.alignment: Qt.AlignHCenter; spacing: 4
                Btn { label: "󰒮"; onClicked: if (win.player) win.player.previous() }
                Btn { big: true; label: (win.player && win.player.isPlaying) ? "󰏤" : "󰐊"; onClicked: if (win.player) win.player.togglePlaying() }
                Btn { label: "󰒭"; onClicked: if (win.player) win.player.next() }
                Item { width: 12 }
                Btn { label: "󰝞"; onClicked: win.nudge(-0.05) }
                Text { Layout.preferredWidth: 40; horizontalAlignment: Text.AlignHCenter; color: "white"; font.pixelSize: 12; font.family: "Inter"
                       text: (win.sink && win.sink.audio) ? Math.round(win.sink.audio.volume * 100) + "%" : "--" }
                Btn { label: "󰝝"; onClicked: win.nudge(0.05) }
                Item { width: 12 }
                Btn { label: "󰓃"; onClicked: win.outputsOpen = (win.outputsOpen === false) }
                Btn { label: "EQ"; onClicked: Quickshell.execDetached([win.home + "/.local/bin/eqpanel"]) }
            }
            Column {
                visible: win.outputsOpen; spacing: 4; Layout.fillWidth: true
                Repeater {
                    model: win.sinks
                    delegate: Rectangle {
                        required property var modelData
                        width: parent.width; height: 24; radius: 6
                        color: modelData === win.sink ? "#33ffffff" : (om.containsMouse ? "#1affffff" : "transparent")
                        Text { anchors.verticalCenter: parent.verticalCenter; x: 10; width: parent.width - 20; elide: Text.ElideRight
                               color: "white"; font.pixelSize: 12; font.family: "Inter"
                               text: modelData.description || modelData.nickname || modelData.name }
                        MouseArea { id: om; anchors.fill: parent; hoverEnabled: true
                                    onClicked: Pipewire.preferredDefaultAudioSink = modelData }
                    }
                }
            }
        }
    }
}
