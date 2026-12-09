import QtQuick
import QtQuick.Layouts
import Quickshell

ShellRoot {
  id: root
  property string dir: Quickshell.env("HOME") + "/.local/share/halo-quick/cmds/"
  property string copied: ""
  property var cmds: [
    { n: "Boot Windows next restart", c: "sudo efibootmgr --bootnext 0000", f: "01-boot-windows.sh" },
    { n: "Boot Windows NOW (reboots)", c: "sudo efibootmgr --bootnext 0000 && systemctl reboot", f: "02-boot-windows-now.sh" },
    { n: "JBL: 45s scan + pair + connect", c: "bluetoothctl --timeout 45 scan on ... pair / trust / connect", f: "03-jbl-scan.sh" },
    { n: "JBL: quick reconnect", c: "bluetoothctl connect 78:66:F3:06:43:35", f: "04-jbl-connect.sh" },
    { n: "Restart audio", c: "systemctl --user restart pipewire pipewire-pulse wireplumber", f: "05-audio-restart.sh" },
    { n: "Reload Hyprland + Waybar", c: "hyprctl reload; pkill waybar; setsid -f waybar", f: "06-reload-ui.sh" },
    { n: "Start Wazuh lab", c: "docker start wazuh (x3) && sudo systemctl start wazuh-agent", f: "07-wazuh-start.sh" },
    { n: "Stop Wazuh lab", c: "sudo systemctl stop wazuh-agent; docker stop wazuh (x3)", f: "08-wazuh-stop.sh" },
    { n: "System update", c: "sudo pacman -Syu && spicetify backup apply", f: "09-update.sh" },
    { n: "Errors since boot", c: "journalctl -p 3 -b | tail -n 60", f: "10-errors.sh" },
    { n: "Sync Tasksheet", c: "halo-sched sync", f: "11-tasks-sync.sh" },
    { n: "Rice backup to Documents", c: "tar czf ~/Documents/halo-rice-DATE.tar.gz (configs)", f: "12-rice-backup.sh" }
  ]
  function run(f) { Quickshell.execDetached(["kitty", "--class", "halo-quick-run", "--hold", "bash", root.dir + f]); Qt.quit() }
  function copy(f) { Quickshell.execDetached(["sh", "-c", "wl-copy < \"$1\"", "sh", root.dir + f]); root.copied = f }
  FloatingWindow {
    title: "halo-quick"
    implicitWidth: 492; implicitHeight: 657
    color: "transparent"
    onVisibleChanged: if (visible == false) Qt.quit()
    Rectangle {
      anchors.fill: parent; radius: 16
      color: "#a60c0c0c"; border.color: "#33ffffff"; border.width: 1
      focus: true; Component.onCompleted: forceActiveFocus()
      Keys.onEscapePressed: Qt.quit()
      ColumnLayout {
        anchors.fill: parent; anchors.margins: 16; spacing: 6
        RowLayout {
          Layout.fillWidth: true
          Text { text: "Quick commands"; color: "#ffffffff"; font.family: "Inter"; font.pixelSize: 17; font.bold: true }
          Item { Layout.fillWidth: true }
          Text { text: "SUPER + X"; color: "#99ffffff"; font.family: "Inter"; font.pixelSize: 11 }
        }
        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: "#33ffffff" }
        Flickable {
          Layout.fillWidth: true; Layout.fillHeight: true
          contentHeight: col.implicitHeight; clip: true
          Column {
            id: col; width: parent.width; spacing: 2
            Repeater {
              model: root.cmds
              delegate: Rectangle {
                width: col.width; height: 44; radius: 10
                color: ma.containsMouse ? "#1affffff" : "transparent"
                MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; onClicked: root.run(modelData.f) }
                Column {
                  x: 10; width: parent.width - 150; anchors.verticalCenter: parent.verticalCenter; spacing: 2
                  Text { width: parent.width; text: modelData.n; elide: Text.ElideRight; color: "#ffffffff"; font.family: "Inter"; font.pixelSize: 13 }
                  Text { width: parent.width; text: modelData.c; elide: Text.ElideRight; color: "#80ffffff"; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10 }
                }
                Rectangle {
                  id: cp; anchors.right: rn.left; anchors.rightMargin: 6; anchors.verticalCenter: parent.verticalCenter
                  width: 60; height: 24; radius: 8; color: "#1affffff"; border.color: "#33ffffff"; border.width: 1
                  Text { anchors.centerIn: parent; text: root.copied == modelData.f ? "copied" : "copy"; color: "#ccffffff"; font.family: "Inter"; font.pixelSize: 11 }
                  MouseArea { anchors.fill: parent; onClicked: root.copy(modelData.f) }
                }
                Rectangle {
                  id: rn; anchors.right: parent.right; anchors.rightMargin: 8; anchors.verticalCenter: parent.verticalCenter
                  width: 60; height: 24; radius: 8; color: "#26ffffff"; border.color: "#4dffffff"; border.width: 1
                  Text { anchors.centerIn: parent; text: "run"; color: "#ffffffff"; font.family: "Inter"; font.pixelSize: 11; font.bold: true }
                  MouseArea { anchors.fill: parent; onClicked: root.run(modelData.f) }
                }
              }
            }
          }
        }
        Text { text: "click row or run = open in terminal  \u00b7  copy = clipboard  \u00b7  esc closes"; color: "#66ffffff"; font.family: "Inter"; font.pixelSize: 10 }
      }
    }
  }
}
