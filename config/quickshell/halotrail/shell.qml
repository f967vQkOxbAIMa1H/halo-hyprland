import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
  id: root
  readonly property int len: 16       // trail length (points)
  readonly property real dot: 11      // biggest trail dot (px), roughly the cursor size
  readonly property real glow: 0.90  // brightness of the trail
  property var pts: []
  property bool lightBg: false
  Process { running: true; command: [Quickshell.env("HOME") + "/.local/bin/halo-trail-feed"]
    stdout: SplitParser { onRead: d => { if (d.startsWith("mode ")) { root.lightBg = d == "mode light"; return }
      const m = d.split(","); if (m.length < 2) return
      const a = root.pts.slice(1 - root.len); a.push({ x: Number(m[0]), y: Number(m[1]) }); root.pts = a } } }
  Timer { interval: 25; repeat: true; running: true
    onTriggered: if (root.pts.length > 1) root.pts = root.pts.slice(1) }
  Variants { model: Quickshell.screens
    PanelWindow { id: w; required property var modelData; screen: modelData
      anchors { top: true; bottom: true; left: true; right: true }
      color: "transparent"; exclusionMode: ExclusionMode.Ignore
      WlrLayershell.layer: WlrLayer.Overlay; WlrLayershell.namespace: "halotrail"
      mask: Region {}
      Repeater { model: root.len
        Rectangle { required property int index
          readonly property int n: root.pts.length
          readonly property real t: n > 1 ? index / (n - 1) : 0
          visible: index < n - 1
          width: root.dot * (0.2 + 0.8 * t); height: width; radius: width / 2
          color: Qt.rgba(1, 1, 1, root.glow * t * t); border.width: t > 0.5 ? 1 : 0; border.color: Qt.rgba(0, 0, 0, 0.35 * t)
          x: visible ? root.pts[index].x - w.modelData.x - width / 2 : -50
          y: visible ? root.pts[index].y - w.modelData.y - height / 2 : -50 } } } }
}
