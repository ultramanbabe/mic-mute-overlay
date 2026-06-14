import QtQuick
import org.kde.layershell as LayerShell

// Single overlay on the primary monitor (a plain Window maps to the primary
// output by default). Floats above everything, even fullscreen games.
// Root is a plain Window; LayerShell.Window is an *attached* type only.
Window {
    visible: true
    color: "transparent"
    flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.WindowDoesNotAcceptFocus
    width: 240
    height: 70

    // Layer-shell: float above everything (even fullscreen), no focus stealing,
    // pinned to the top edge and horizontally centred.
    LayerShell.Window.layer: LayerShell.Window.LayerOverlay
    LayerShell.Window.anchors: LayerShell.Window.AnchorTop
    LayerShell.Window.exclusionZone: 0
    LayerShell.Window.keyboardInteractivity: LayerShell.Window.KeyboardInteractivityNone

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
