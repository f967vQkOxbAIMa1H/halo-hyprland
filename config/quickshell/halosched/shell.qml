import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

ShellRoot {
  id: root
  property var v: ({ next: { text: "loading", when: "" }, events: [], tasks: [], at: "" })
  property string hsPath: Quickshell.env("HOME") + "/.local/bin/halo-sched"
  function hs(args) { Quickshell.execDetached([hsPath].concat(args)) }
  Component.onCompleted: hs(["build"])
  FileView {
    id: vf
    path: Quickshell.env("HOME") + "/.cache/halo-sched/view.json"
    watchChanges: true
    onFileChanged: reload()
    onLoaded: { try { root.v = JSON.parse(vf.text()) } catch (e) {} }
  }
  FloatingWindow {
    id: win
    implicitWidth: 492; implicitHeight: 657
    color: "transparent"
    onVisibleChanged: if (visible == false) Qt.quit()
    Rectangle {
      anchors.fill: parent; radius: 16
      color: "#a60c0c0c"; border.color: "#33ffffff"; border.width: 1
      ColumnLayout {
        anchors.fill: parent; anchors.margins: 16; spacing: 6
        Text { text: "Next task:"; color: "#b3ffffff"; font.family: "Inter"; font.pixelSize: 12 }
        Text {
          Layout.fillWidth: true; wrapMode: Text.WordWrap
          text: root.v.next.text + (root.v.next.when ? "  \u00b7  " + root.v.next.when : "")
          color: "#ff4ade80"; font.family: "Inter"; font.pixelSize: 17; font.bold: true
        }
        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: "#33ffffff" }
        Flickable {
          Layout.fillWidth: true; Layout.fillHeight: true
          contentHeight: col.implicitHeight; clip: true
          Column {
            id: col; width: parent.width; spacing: 4
            Text { text: "UPCOMING"; color: "#80ffffff"; font.family: "Inter"; font.pixelSize: 10; font.letterSpacing: 1.5 }
            Repeater {
              model: root.v.events
              delegate: Row {
                spacing: 8
                Text { width: 110; text: modelData.when; color: "#99ffffff"; font.family: "Inter"; font.pixelSize: 12 }
                Text { width: col.width - 118; text: modelData.title; font.bold: modelData.assign == true; elide: Text.ElideRight; color: "#ffffffff"; font.family: "Inter"; font.pixelSize: 12 }
              }
            }
            Item { width: 1; height: 8 }
            Text { text: "TASKS"; color: "#80ffffff"; font.family: "Inter"; font.pixelSize: 10; font.letterSpacing: 1.5 }
            Repeater {
              model: root.v.tasks
              delegate: Item {
                width: col.width; height: 26
                Rectangle {
                  width: 14; height: 14; radius: 4; anchors.verticalCenter: parent.verticalCenter
                  color: modelData.done ? "#ccffffff" : "transparent"; border.color: "#99ffffff"; border.width: 1
                }
                Text {
                  x: 24; width: parent.width - 130; anchors.verticalCenter: parent.verticalCenter
                  text: modelData.text; elide: Text.ElideRight; font.strikeout: modelData.done
                  color: modelData.done ? "#66ffffff" : "#ffffffff"; font.family: "Inter"; font.pixelSize: 13
                }
                MouseArea { width: parent.width - 100; height: parent.height; onClicked: root.hs(["done", modelData.id]) }
                Text {
                  anchors.right: star.left; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter
                  text: modelData.label; font.family: "Inter"; font.pixelSize: 11
                  color: modelData.label == "overdue" ? "#ffff6b6b" : "#99ffffff"
                }
                Text {
                  id: star; anchors.right: del.left; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter
                  text: modelData.star ? "\u2605" : "\u2606"; color: "#ccffffff"; font.pixelSize: 14
                  MouseArea { anchors.fill: parent; onClicked: root.hs(["star", modelData.id]) }
                }
                Text {
                  id: del; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                  text: "\u00d7"; color: "#99ffffff"; font.pixelSize: 16
                  MouseArea { anchors.fill: parent; onClicked: root.hs(["rm", modelData.id]) }
                }
              }
            }
          }
        }
        Rectangle {
          Layout.fillWidth: true; implicitHeight: 34; radius: 10
          color: "#1affffff"; border.color: "#33ffffff"; border.width: 1
          TextInput {
            id: inp; anchors.fill: parent; anchors.margins: 9; clip: true; focus: true
            color: "#ffffffff"; font.family: "Inter"; font.pixelSize: 13
            Keys.onEscapePressed: Qt.quit()
            onAccepted: { if (text.trim().length > 0) root.hs(["add", text]); text = "" }
            Text { visible: inp.text.length == 0; text: "Add task...   due:12/9   \u0021 = star"; color: "#66ffffff"; font: inp.font }
          }
        }
        RowLayout {
          Layout.fillWidth: true
          Text { text: "updated " + root.v.at; color: "#66ffffff"; font.family: "Inter"; font.pixelSize: 10 }
          Item { Layout.fillWidth: true }
          Text {
            text: "clear done"; color: "#99ffffff"; font.family: "Inter"; font.pixelSize: 10
            MouseArea { anchors.fill: parent; onClicked: root.hs(["cleardone"]) }
          }
        }
      }
    }
  }
}
