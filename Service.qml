import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import qs.Commons
import qs.Commons as Commons

// A title bar for full-screen windows: while a window is full screen in a
// Space of its own (omarchy-spaces' fullscreen.lua tags those "space-fullscreen"),
// a few invisible pixels wait along the top of its screen. Touching them slides
// down a bar with the window's title, exit full screen and close. Games and
// videos that go full screen by themselves carry no tag and are left alone.
Item {
  id: root

  property var shell: null

  readonly property int hotHeight: 3
  readonly property int barHeight: Math.max(Style.space(36), Style.font.body + Style.space(20))

  Commons.Translations {
    id: strings
    directory: Qt.resolvedUrl("i18n")
  }

  function addressOf(toplevel) {
    var address = String(toplevel && toplevel.address || "").trim()
    if (address && address.indexOf("0x") !== 0) address = "0x" + address
    return /^0x[0-9a-f]+$/i.test(address) ? address : ""
  }

  function isSpaceFullscreen(toplevel) {
    var ipc = toplevel ? toplevel.lastIpcObject : null
    if (!ipc || (Number(ipc.fullscreen) & 2) === 0) return false
    var tags = ipc.tags || []
    for (var i = 0; i < tags.length; i++) {
      if (String(tags[i]).indexOf("space-fullscreen") === 0) return true
    }
    return false
  }

  // The tagged full-screen window on a monitor's visible workspace, if any.
  function targetOn(monitor) {
    var workspace = monitor ? monitor.activeWorkspace : null
    if (!workspace) return null
    var list = workspace.toplevels ? workspace.toplevels.values : []
    for (var i = 0; i < list.length; i++) {
      if (root.isSpaceFullscreen(list[i])) return list[i]
    }
    return null
  }

  function exitFullscreen(toplevel) {
    var address = root.addressOf(toplevel)
    if (!address) return
    exitProcess.command = ["hyprctl", "eval", "o.space_fullscreen(\"" + address + "\")"]
    exitProcess.running = true
  }

  function closeWindow(toplevel) {
    var address = root.addressOf(toplevel)
    if (!address) return
    Hyprland.dispatch("hl.dsp.window.close({ window = \"address:" + address + "\" })")
  }

  Process { id: exitProcess }

  // Tags and full-screen state live in the IPC snapshot, which Hyprland only
  // sends when asked; ask again shortly after anything that can change them.
  Timer {
    id: refresh
    interval: 80
    onTriggered: Hyprland.refreshToplevels()
  }

  Connections {
    target: Hyprland
    function onRawEvent(event) {
      var name = event ? String(event.name) : ""
      if (name === "fullscreen" || name === "workspace" || name === "workspacev2"
          || name === "movewindow" || name === "movewindowv2" || name === "closewindow"
          || name === "openwindow" || name === "windowtitle" || name === "windowtitlev2"
          || name === "focusedmon" || name === "focusedmonv2")
        refresh.restart()
    }
  }

  Component.onCompleted: Hyprland.refreshToplevels()

  Variants {
    model: Quickshell.screens

    PanelWindow {
      id: strip

      required property var modelData

      readonly property var monitor: Hyprland.monitorFor(modelData)
      readonly property var target: root.targetOn(monitor)
      property bool revealed: false

      screen: modelData
      visible: target !== null
      anchors { top: true; left: true; right: true }
      implicitHeight: revealed ? root.barHeight : root.hotHeight
      color: "transparent"
      exclusionMode: ExclusionMode.Ignore
      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
      WlrLayershell.namespace: "omarchy-fullscreen-bar"

      onTargetChanged: if (!target) revealed = false

      // Leaving the bar hides it after a moment, so a quick overshoot doesn't.
      Timer {
        id: hideLater
        interval: 350
        onTriggered: if (!hover.hovered) strip.revealed = false
      }

      // A HoverHandler, unlike a MouseArea, stays hovered while the pointer is
      // over the buttons, whose own MouseAreas would otherwise take the hover.
      // The bar sits inside the hover area, so hovering its buttons counts too.
      Item {
        id: area
        anchors.fill: parent

        HoverHandler {
          id: hover
          onHoveredChanged: {
            if (hovered) {
              hideLater.stop()
              strip.revealed = true
            } else {
              hideLater.restart()
            }
          }
        }

      Rectangle {
        id: bar
        width: parent.width
        height: root.barHeight
        y: strip.revealed ? 0 : -root.barHeight
        color: Commons.Color.menu.background
        border.width: 0

        Behavior on y {
          NumberAnimation { duration: Style.duration(160); easing.type: Easing.Bezier; easing.bezierCurve: Style.easeOut }
        }

        Rectangle {
          anchors.bottom: parent.bottom
          width: parent.width
          height: 1
          color: Util.alpha(Commons.Color.menu.text, 0.12)
        }

        Row {
          id: buttons
          anchors.left: parent.left
          anchors.leftMargin: Style.space(12)
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space(6)

          Repeater {
            model: [
              { key: "close", glyph: "\u{F0156}", label: "button.close" },
              { key: "exit", glyph: "\u{F0294}", label: "button.exit" }
            ]

            delegate: Rectangle {
              id: button
              required property var modelData

              width: Math.round(root.barHeight * 0.78)
              height: width
              radius: Style.cornerRadius
              color: buttonArea.containsMouse
                ? (modelData.key === "close" ? Util.alpha(Commons.Color.urgent, 0.85) : Util.alpha(Commons.Color.menu.text, 0.14))
                : "transparent"

              Text {
                anchors.centerIn: parent
                textFormat: Text.PlainText
                text: button.modelData.glyph
                color: buttonArea.containsMouse && button.modelData.key === "close" ? Commons.Color.menu.background : Commons.Color.menu.text
                font.family: Style.font.family
                font.pixelSize: Math.round(root.barHeight * 0.46)
              }

              MouseArea {
                id: buttonArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                  var target = strip.target
                  strip.revealed = false
                  if (button.modelData.key === "close") root.closeWindow(target)
                  else root.exitFullscreen(target)
                }
              }
            }
          }
        }

        Text {
          anchors.centerIn: parent
          width: parent.width - (buttons.width + Style.space(24)) * 2
          horizontalAlignment: Text.AlignHCenter
          elide: Text.ElideRight
          textFormat: Text.PlainText
          text: strip.target ? String(strip.target.title || "") : ""
          color: Commons.Color.menu.text
          font.family: Style.font.family
          font.pixelSize: Style.font.body
        }
      }
      }
    }
  }
}
