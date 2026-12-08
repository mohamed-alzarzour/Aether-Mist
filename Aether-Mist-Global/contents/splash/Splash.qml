import QtQuick
import org.kde.kirigami as Kirigami

Rectangle {
    id: root
    color: "#060a12"

    property int stage: 0
    readonly property real progress: Math.max(0.15, Math.min(1.0, stage / 5.0))

    onStageChanged: {
        if (stage === 1 || stage === 2) fadeIn.running = true
    }

    Canvas {
        width: Math.min(root.width, root.height) * 0.78
        height: width
        anchors.centerIn: parent
        renderTarget: Canvas.Image
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            var r = width / 2
            var g = ctx.createRadialGradient(r, r, 0, r, r, r)
            g.addColorStop(0.0, "rgba(125,211,252,0.18)")
            g.addColorStop(0.48, "rgba(110,231,183,0.08)")
            g.addColorStop(1.0, "rgba(0,0,0,0)")
            ctx.fillStyle = g
            ctx.fillRect(0, 0, width, height)
        }
    }

    Item {
        id: content
        anchors.fill: parent
        opacity: 0

        Column {
            anchors.centerIn: parent
            spacing: 28

            Item {
                width: 220
                height: 220
                anchors.horizontalCenter: parent.horizontalCenter

                Repeater {
                    model: 2
                    Rectangle {
                        required property int index
                        property real wave: 0
                        anchors.centerIn: parent
                        width: 120 + wave * 110
                        height: width
                        radius: width / 2
                        color: "transparent"
                        border.width: 1.5
                        border.color: index === 0 ? "#7dd3fc" : "#6ee7b7"
                        opacity: (1.0 - wave) * 0.45

                        SequentialAnimation on wave {
                            loops: Animation.Infinite
                            running: Kirigami.Units.longDuration > 1
                            PauseAnimation { duration: index * 1400 }
                            NumberAnimation { from: 0; to: 1; duration: 2800; easing.type: Easing.OutCubic }
                        }
                    }
                }

                Image {
                    anchors.centerIn: parent
                    width: 136
                    height: 136
                    source: "images/aether-logo.png"
                    fillMode: Image.PreserveAspectFit
                    mipmap: true
                    smooth: true
                }
            }

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 180
                height: 4
                radius: 2
                color: "#1e293b"

                Rectangle {
                    height: parent.height
                    radius: 2
                    width: parent.width * root.progress
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: "#7dd3fc" }
                        GradientStop { position: 1.0; color: "#6ee7b7" }
                    }
                    Behavior on width { NumberAnimation { duration: 420; easing.type: Easing.OutCubic } }
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "AETHER MIST"
                color: "#94a3b8"
                font.pixelSize: 11
                font.letterSpacing: 4
            }
        }

        OpacityAnimator {
            id: fadeIn
            target: content
            from: 0; to: 1
            duration: 900
            easing.type: Easing.InOutCubic
        }
    }

    Component.onCompleted: fadeIn.running = true
}
