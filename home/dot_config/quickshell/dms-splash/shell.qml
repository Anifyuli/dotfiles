pragma ComponentBehavior: Bound

//@ pragma Env QT_WAYLAND_DISABLE_WINDOWDECORATION=1
//@ pragma IgnoreSystemSettings

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: root

    property real angle: 0
    property string dmsVersion: ""

    PanelWindow {
        anchors {
            left: true
            right: true
            top: true
            bottom: true
        }

        visible: true
        color: "#000000"

        WlrLayershell.layer: WlrLayershell.Overlay
        WlrLayershell.exclusiveZone: -1
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: -24
            spacing: 12

            Image {
                id: fedoraLogo
                anchors.horizontalCenter: parent.horizontalCenter
                source: "file:///usr/share/icons/hicolor/256x256/apps/fedora-logo-icon.png"
                width: 128
                height: 128
                fillMode: Image.PreserveAspectFit
                smooth: true
            }

            Canvas {
                id: spinner
                anchors.horizontalCenter: parent.horizontalCenter
                width: 32
                height: 32
                antialiasing: true

                onPaint: {
                    const ctx = getContext("2d");
                    ctx.reset();
                    const cx = width / 2;
                    const cy = height / 2;
                    const radius = cx - 5;

                    ctx.lineWidth = 4;
                    ctx.lineCap = "round";
                    ctx.strokeStyle = "rgba(255,255,255,0.25)";
                    ctx.beginPath();
                    ctx.arc(cx, cy, radius, 0, Math.PI * 2);
                    ctx.stroke();

                    ctx.strokeStyle = "#ffffff";
                    ctx.beginPath();
                    ctx.arc(cx, cy, radius, root.angle * Math.PI / 180,
                        (root.angle + 235) * Math.PI / 180);
                    ctx.stroke();
                }
            }
        }

        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 32
            spacing: 8

            Image {
                id: duxLogo
                anchors.horizontalCenter: parent.horizontalCenter
                source: "file:///usr/share/quickshell/dms/assets/danklogo.svg"
                width: 48
                height: 48
                fillMode: Image.PreserveAspectFit
                smooth: true
            }

            Column {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 2

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "Dux Modular Shell"
                    color: "#ebdbb2"
                    font.family: "IBM Plex Sans"
                    font.pixelSize: 14
                    font.weight: Font.Bold
                    renderType: Text.NativeRendering
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.dmsVersion
                    color: "#ebdbb2"
                    font.family: "IBM Plex Sans"
                    font.pixelSize: 14
                    font.weight: Font.Normal
                    renderType: Text.NativeRendering
                }
            }
        }
    }

    Timer {
        interval: 16
        running: true
        repeat: true
        onTriggered: {
            root.angle = (root.angle + 8) % 360;
            spinner.requestPaint();
        }
    }

    Timer {
        interval: 60000
        running: true
        repeat: false
        onTriggered: Qt.exit(0)
    }

    Process {
        running: true
        command: ["dms", "version"]
        stdout: StdioCollector {
            onStreamFinished: {
                const match = /^dms\s+v(\S+)/.exec(text.trim());
                if (match)
                    root.dmsVersion = match[1];
            }
        }
        stderr: StdioCollector {}
    }

    Process {
        id: dmsReady
        running: true
        command: ["sh", "-c", "i=0; while [ $i -lt 120 ]; do if timeout 1 dms ipc call theme getMode >/dev/null 2>&1; then sleep 0.5; exit 0; fi; i=$((i + 1)); sleep 0.25; done; exit 0"]
        stdout: StdioCollector {}
        stderr: StdioCollector {}
        onExited: Qt.exit(0)
    }
}
