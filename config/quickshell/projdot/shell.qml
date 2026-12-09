import QtQuick
import Quickshell
import Quickshell.Wayland

ShellRoot {
  PanelWindow {
    screen: {
      const want = Quickshell.env("PROJ_MON"); const all = Quickshell.screens
      for (let i = 0; i < all.length; i++) if (all[i].name == want) return all[i]
      return all[0]
    }
    anchors { top: true; left: true }
    margins { top: 56; left: 14 }
    implicitWidth: 12; implicitHeight: 12
    color: "transparent"; exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay; WlrLayershell.namespace: "projdot"
    mask: Region {}
    Rectangle {
      anchors.fill: parent; radius: 6
      color: Quickshell.env("PROJ_STATE") == "on" ? "#ff2ecc71" : "#ffe74c3c"
      border.width: 1; border.color: "#55ffffff"
      opacity: 0
      Component.onCompleted: opacity = 1
      Behavior on opacity { NumberAnimation { duration: 250 } }
    }
    Timer { interval: 5000; running: true; onTriggered: Qt.quit() }
  }
}
