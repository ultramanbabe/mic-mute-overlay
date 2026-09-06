import QtQuick
import org.kde.layershell as LayerShell

// Single overlay, pinned to one output. Floats above everything, even
// fullscreen games. Root is a plain Window; LayerShell.Window is an
// *attached* type only.
//
// The target output is passed in by the watcher:  qml6 overlay.qml -- --screen DP-1
// Without it the surface lands on Qt's default screen, which is NOT necessarily
// Plasma's primary monitor — that's exactly the bug this argument exists to fix.
Window {
    id: root

    // Stay unmapped until the target screen is assigned: a layer-shell surface
    // is pinned to whatever output it is committed on and can't be moved after.
    visible: false
    color: "transparent"
    flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.WindowDoesNotAcceptFocus
    width: 240
    height: 70

    // Layer-shell: float above everything (even fullscreen), no focus stealing,
    // pinned to the top edge of the chosen output and horizontally centred.
    LayerShell.Window.layer: LayerShell.Window.LayerOverlay
    LayerShell.Window.anchors: LayerShell.Window.AnchorTop
    LayerShell.Window.exclusionZone: 0
    LayerShell.Window.keyboardInteractivity: LayerShell.Window.KeyboardInteractivityNone
    // Do NOT let the compositor drop this on whatever output currently has
    // focus (layer-shell-qt's default) — that is what put the pill on the
    // wrong monitor. With this off the surface maps onto QWindow::screen().
    LayerShell.Window.wantsToBeOnActiveScreen: false

    function screenFromArgs() {
        var args = Qt.application.arguments
        var wanted = ""
        for (var i = 0; i < args.length; i++) {
            if (args[i] === "--screen" && i + 1 < args.length)
                wanted = args[i + 1]
            else if (args[i].indexOf("--screen=") === 0)
                wanted = args[i].substring("--screen=".length)
        }
        if (wanted === "")
            return null
        var screens = Qt.application.screens
        for (var j = 0; j < screens.length; j++) {
            if (screens[j].name === wanted)
                return screens[j]
        }
        return null   // named output is gone — fall back to Qt's default
    }

    Component.onCompleted: {
        // layer-shell-qt passes QWindow::screen() to get_layer_surface(), so the
        // window must be sitting on the target output *before* it is shown.
        //
        // LayerShell.Window.screen would say this directly but is unusable from
        // QML: it takes a QScreen*, while Qt.application.screens (and
        // Window.screen) hand out QQuickScreenInfo. Assigning root.screen alone
        // was verified NOT to move the surface; moving the still-unmapped
        // window into the output's geometry is what actually does it, because
        // QWindow::setGeometry re-resolves the screen for an uncreated window.
        var s = screenFromArgs()
        if (s) {
            root.screen = s
            root.x = s.virtualX + (s.width - root.width) / 2
            root.y = s.virtualY
        }
        root.visible = true
    }

    Rectangle {
        id: pill
        anchors.top: parent.top
        anchors.topMargin: 14            // small gap below the screen top
        anchors.horizontalCenter: parent.horizontalCenter
        width: 196
        height: 44
        radius: height / 2
        color: "#d32f2f"

        // TV-style blink
        SequentialAnimation on opacity {
            loops: Animation.Infinite
            running: true
            NumberAnimation { to: 0.22; duration: 1100; easing.type: Easing.InOutSine }
            NumberAnimation { to: 1.00; duration: 1100; easing.type: Easing.InOutSine }
        }

        Row {
            anchors.centerIn: parent
            spacing: 10
            Rectangle {
                width: 16; height: 16; radius: 8; color: "white"
                anchors.verticalCenter: parent.verticalCenter
            }
            Text {
                text: "MIC MUTED"
                color: "white"
                font.family: "SF Pro Display"
                font.pixelSize: 19
                font.bold: true
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }
}
