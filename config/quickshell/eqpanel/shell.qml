import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
  PanelWindow {
    id: win
    anchors { top: true; left: true }
    margins { top: 52; left: 10 }
    implicitWidth: 420; implicitHeight: 310
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    WlrLayershell.namespace: "eqpanel"

    readonly property string ctl: Quickshell.env("HOME") + "/.local/bin/eqctl"
    property bool on: false
    property bool dark: true
    property var gains: [0, 0, 0, 0, 0, 0]
    property string preset: "Flat"
    readonly property color fg:    dark ? "#ffffffff" : "#ff111111"
    readonly property color dim:   dark ? "#99ffffff" : "#99111111"
    readonly property color line:  dark ? "#33ffffff" : "#33000000"
    readonly property color idle:  dark ? "#1fffffff" : "#1f000000"
    readonly property color acc:   dark ? "#ffffffff" : "#ff2a2a2a"
    readonly property color acc2:  dark ? "#ffbdbdbd" : "#ff000000"
    readonly property color onAcc: dark ? "#ff141414" : "#ffffffff"
    readonly property color glass: dark ? "#d9181818" : "#d9f0f0f0"
    readonly property var freqs: ["60", "150", "400", "1K", "2.4K", "15K"]
    readonly property var presets: ({
      "Flat": [0, 0, 0, 0, 0, 0],            "Bass Booster": [6, 4, 1, 0, 0, 0],
      "Bass Reducer": [-6, -4, -1, 0, 0, 0], "Treble Booster": [0, 0, 0, 1, 4, 6],
      "Treble Reducer": [0, 0, 0, -1, -4, -6], "Vocal Booster": [-2, -1, 2, 4, 3, 0],
      "Rock": [4, 2, -2, -1, 2, 4],          "Pop": [-1, 1, 3, 3, 1, -1],
      "Hip-Hop": [5, 4, 0, -1, 1, 2],        "Electronic": [4, 3, 0, -1, 2, 4],
      "Acoustic": [3, 2, 1, 1, 2, 2],        "Loudness": [5, 2, 0, 0, 2, 5],
      "Small Speakers": [4, 3, 1, 0, -1, -2]
    })

    component Shine: Rectangle {
      border.width: 1; border.color: win.dark ? "#66ffffff" : "#66000000"
      gradient: Gradient {
        GradientStop { position: 0.0; color: win.acc }
        GradientStop { position: 1.0; color: win.acc2 }
      }
    }

    function eq(args) { Quickshell.execDetached([win.ctl].concat(args)) }
    function setGain(i, v) { const g = win.gains.slice(); g[i] = v; win.gains = g; win.preset = "Custom"; sendTimer.restart() }
    function usePreset(name) { win.gains = win.presets[name].slice(); win.preset = name; win.on = true
      eq(["preset", name.replace(/ /g, "_")].concat(win.gains.map(String))) }
    Timer { id: sendTimer; interval: 90
      onTriggered: { win.on = true; win.eq(["preset", "Custom"].concat(win.gains.map(String))) } }

    Process { running: true; command: [win.ctl, "theme"]
      stdout: StdioCollector { onStreamFinished: win.dark = this.text.trim() == "dark" } }
    Process { running: true; command: [win.ctl, "state"]
      stdout: StdioCollector { onStreamFinished: {
        const f = this.text.trim().split(/\s+/)
        win.on = f[0] == "on"; win.gains = f.slice(1, 7).map(Number)
        win.preset = (f[7] || "Flat").replace(/_/g, " "); win.eq(["apply"]) } } }

    Rectangle {
      anchors.fill: parent; radius: 14
      color: win.glass; border.color: win.line; border.width: 1
      focus: true
      Keys.onEscapePressed: Qt.quit()
      ColumnLayout {
        anchors.fill: parent; anchors.margins: 14; spacing: 10
        RowLayout {
          Layout.fillWidth: true; spacing: 8
          Text { text: "Equalizer"; color: win.fg; font.family: "Inter"; font.pixelSize: 14; font.bold: true }
          Text { text: win.preset; color: win.dim; font.family: "Inter"; font.pixelSize: 11 }
          Item { Layout.fillWidth: true }
          Rectangle {
            implicitWidth: 38; implicitHeight: 20; radius: 10; color: win.idle
            Shine { anchors.fill: parent; radius: 10; visible: win.on }
            Rectangle { width: 16; height: 16; radius: 8; y: 2
              x: win.on ? parent.width - width - 2 : 2
              color: win.on ? win.onAcc : win.dim
              Behavior on x { NumberAnimation { duration: 120 } } }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor
              onClicked: { win.on = (win.on == false); win.eq([win.on ? "on" : "off"]) } }
          }
        }
        RowLayout {
          Layout.fillWidth: true; spacing: 0
          Repeater { model: 6
            ColumnLayout {
              required property int index
              Layout.fillWidth: true; spacing: 4
              Text { Layout.alignment: Qt.AlignHCenter; color: win.dim; font.family: "Inter"; font.pixelSize: 10
                text: (win.gains[index] > 0 ? "+" : "") + win.gains[index] }
              Item { Layout.alignment: Qt.AlignHCenter; implicitWidth: 28; implicitHeight: 120
                Rectangle { anchors.horizontalCenter: parent.horizontalCenter; width: 4; height: parent.height; radius: 2; color: win.line }
                Rectangle { width: parent.width; height: 1; y: parent.height / 2; color: win.line }
                Shine { width: 16; height: 16; radius: 8; anchors.horizontalCenter: parent.horizontalCenter
                  y: (1 - (win.gains[index] + 12) / 24) * (parent.height - height) }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                  function pick(my) { const v = Math.round((0.5 - my / height) * 48) / 2
                    win.setGain(index, Math.max(-12, Math.min(12, v))) }
                  onPressed: m => pick(m.y)
                  onPositionChanged: m => pick(m.y)
                  onDoubleClicked: win.setGain(index, 0) } }
              Text { Layout.alignment: Qt.AlignHCenter; text: win.freqs[index]; color: win.dim; font.family: "Inter"; font.pixelSize: 10 }
            } } }
        Flow { Layout.fillWidth: true; spacing: 6
          Repeater { model: Object.keys(win.presets)
            Rectangle { required property string modelData
              width: lbl.implicitWidth + 16; height: 22; radius: 11; color: win.idle
              Shine { anchors.fill: parent; radius: 11; visible: win.preset == parent.modelData }
              Text { id: lbl; anchors.centerIn: parent; text: parent.modelData; font.family: "Inter"; font.pixelSize: 10
                color: win.preset == parent.modelData ? win.onAcc : win.fg }
              MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.usePreset(parent.modelData) }
            } } }
      }
    }
  }
}
