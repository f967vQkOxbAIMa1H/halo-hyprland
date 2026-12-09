import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Io

PanelWindow {
    id: win
    function pickScreen() {
        const n = Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : "";
        for (let i = 0; i < Quickshell.screens.length; i++)
            if (Quickshell.screens[i].name === n) return Quickshell.screens[i];
        return Quickshell.screens[0];
    }
    screen: pickScreen()
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: "Ignore"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "wallflow"

    readonly property string wallDir: Quickshell.env("HOME") + "/Pictures/Wallpapers/"
    readonly property string thumbDir: Quickshell.env("HOME") + "/.cache/quickshell/hyprquickpaper/"
    readonly property real cardW: 150      // centre card width  (tweak)
    readonly property real cardH: 410      // centre card height (tweak)
    readonly property real gap: 6          // space between cards
    readonly property real falloff: 0.09   // how fast cards shrink toward the edges
    property int cur: 0
    property real pos: cur
    Behavior on pos { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }

    function s(d) { return Math.max(0.36, 1 - falloff * Math.abs(d)); }
    function xOf(d) {
        const a = Math.abs(d), n = Math.floor(a);
        let x = 0;
        for (let k = 0; k < n; k++) x += cardW * (s(k) + s(k + 1)) / 2 + gap;
        x += (a - n) * (cardW * (s(n) + s(n + 1)) / 2 + gap);
        return d < 0 ? -x : x;
    }
    function move(n) { cur = Math.max(0, Math.min(files.count - 1, cur + n)); }
    function apply() {
        if (files.count <= 0) return;
        Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/wall", "set", wallDir + files.get(cur, "fileName")]);
        Qt.quit();
    }
    function pickCurrent() {
        const name = curFile.text().trim().split("\n")[0].split("/").pop();
        for (let i = 0; i < files.count; i++)
            if (files.get(i, "fileName") === name) { cur = i; return; }
    }
    FolderListModel {
        id: files
        folder: "file://" + win.thumbDir
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.mp4", "*.webm", "*.mkv"]
        showDirs: false
        sortField: FolderListModel.Name
        onCountChanged: win.pickCurrent()
    }
    FileView { id: curFile; path: Quickshell.env("HOME") + "/.cache/wall/current"; blockLoading: true }

    Rectangle {
        anchors.fill: parent; color: "#40000000"
        MouseArea { anchors.fill: parent; onClicked: Qt.quit()
            onWheel: function (w) { win.move(w.angleDelta.y > 0 ? -1 : 1) } }
    }
    Item {
        id: stage
        anchors.fill: parent
        focus: true
        Keys.onPressed: function (e) {
            if (e.key === Qt.Key_A || e.key === Qt.Key_Left) win.move(-1);
            else if (e.key === Qt.Key_D || e.key === Qt.Key_Right) win.move(1);
            else if (e.key === Qt.Key_Space || e.key === Qt.Key_Return || e.key === Qt.Key_Enter) win.apply();
            else if (e.key === Qt.Key_Escape) Qt.quit();
            else return;
            e.accepted = true;
        }
        Repeater {
            model: files
            delegate: Item {
                id: card
                required property int index
                required property url fileUrl
                readonly property real d: index - win.pos
                readonly property real k: win.s(d)
                visible: Math.abs(d) < 12
                width: win.cardW * k; height: win.cardH * k
                x: stage.width / 2 + win.xOf(d) - width / 2
                y: stage.height / 2 - height / 2
                z: 100 - Math.abs(d)
                clip: true
                Image { anchors.fill: parent; source: card.fileUrl; fillMode: Image.PreserveAspectCrop
                        asynchronous: true; sourceSize.height: 440; smooth: true }
                Rectangle { anchors.fill: parent; color: "transparent"
                            border.width: card.index === win.cur ? 2 : 0; border.color: "#ffffff" }
                MouseArea { anchors.fill: parent
                    onClicked: card.index === win.cur ? win.apply() : (win.cur = card.index)
                    onWheel: function (w) { win.move(w.angleDelta.y > 0 ? -1 : 1) } }
            }
        }
    }
}
