import QtQuick
import QtQuick.Window
import org.kde.plasma.plasmoid

WallpaperItem {
    id: root

    readonly property int themeMode: root.configuration && root.configuration.themeMode !== undefined ? Number(root.configuration.themeMode) : 0
    readonly property int logoMode: root.configuration && root.configuration.logoMode !== undefined ? Number(root.configuration.logoMode) : 0
    readonly property string customLogoPath: root.configuration && root.configuration.customLogoPath !== undefined ? String(root.configuration.customLogoPath) : ""
    readonly property real logoScale: (root.configuration && root.configuration.logoSizePercent !== undefined ? Number(root.configuration.logoSizePercent) : 100) / 100.0
    readonly property bool showLogoGlow: root.configuration && root.configuration.showLogoGlow !== undefined ? Boolean(root.configuration.showLogoGlow) : true
    readonly property bool showClock: root.configuration && root.configuration.showClock !== undefined ? Boolean(root.configuration.showClock) : true
    readonly property bool clock24Hour: root.configuration && root.configuration.clock24Hour !== undefined ? Boolean(root.configuration.clock24Hour) : false
    readonly property bool showDate: root.configuration && root.configuration.showDate !== undefined ? Boolean(root.configuration.showDate) : true
    readonly property int clockPosition: root.configuration && root.configuration.clockPosition !== undefined ? Number(root.configuration.clockPosition) : 0
    readonly property bool enableAnimations: root.configuration && root.configuration.enableAnimations !== undefined ? Boolean(root.configuration.enableAnimations) : true
    readonly property int pauseMode: root.configuration && root.configuration.pauseMode !== undefined ? Number(root.configuration.pauseMode) : 1
    readonly property int driftSpeed: root.configuration && root.configuration.driftSpeed !== undefined ? Number(root.configuration.driftSpeed) : 1
    readonly property bool showMotes: root.configuration && root.configuration.showMotes !== undefined ? Boolean(root.configuration.showMotes) : true
    readonly property int moteCount: Math.max(0, root.configuration && root.configuration.moteCount !== undefined ? Number(root.configuration.moteCount) : 14)

    readonly property bool isLight: themeMode === 1
    readonly property color skyTop: isLight ? "#f2f6fb" : "#060a12"
    readonly property color skyMid: isLight ? "#e4ecf6" : "#0b1322"
    readonly property color skyBottom: isLight ? "#dbe6f4" : "#070b14"
    readonly property color accentPrimary: isLight ? "#0284c7" : "#7dd3fc"
    readonly property color accentSecondary: isLight ? "#0d9488" : "#6ee7b7"
    readonly property color accentSoft: isLight ? "#6366f1" : "#c4b5fd"
    readonly property color textPrimary: isLight ? "#1e293b" : "#f1f5f9"
    readonly property color textSecondary: isLight ? "#64748b" : "#94a3b8"
    readonly property real speedMul: driftSpeed === 0 ? 1.55 : (driftSpeed === 2 ? 0.65 : 1.0)

    readonly property bool onDesktop: root.parent !== null && root.parent.appletsLayout !== undefined
    Loader {
        id: pauseLoader
        active: root.pauseMode > 0 && root.onDesktop
        source: "PauseMonitor.qml"
        onLoaded: {
            item.screenGeometry = Qt.binding(function() { return Qt.rect(root.Screen.virtualX, root.Screen.virtualY, root.Screen.width, root.Screen.height) })
            item.mode = Qt.binding(function() { return root.pauseMode })
        }
    }
    readonly property bool pausedByWindow: pauseLoader.status === Loader.Ready && pauseLoader.item !== null && pauseLoader.item.covered
    readonly property bool motionActive: enableAnimations && !pausedByWindow

    accentColor: accentPrimary

    property string clockTime: ""
    property string clockPeriod: ""
    property string dateStr: ""

    function refreshClock() {
        var now = new Date()
        var h = now.getHours()
        var m = now.getMinutes()
        var hStr = root.clock24Hour ? (h < 10 ? "0" + h : String(h)) : String(h % 12 || 12)
        var mStr = m < 10 ? "0" + m : String(m)
        root.clockTime = hStr + ":" + mStr
        root.clockPeriod = root.clock24Hour ? "24H" : (h < 12 ? "AM" : "PM")
        root.dateStr = Qt.formatDate(now, "dddd, d MMMM").toUpperCase()
        clockTimer.interval = 60000 - now.getSeconds() * 1000 - now.getMilliseconds() + 40
    }

    onClock24HourChanged: refreshClock()
    Timer {
        id: clockTimer
        interval: 1000
        running: (root.showClock || root.showDate) && !root.pausedByWindow
        repeat: true
        onTriggered: root.refreshClock()
    }

    // Background sky gradient
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: root.skyTop }
            GradientStop { position: 0.52; color: root.skyMid }
            GradientStop { position: 1.0; color: root.skyBottom }
        }
    }

    component MistBlob: Canvas {
        id: mb
        property color glowColor: "#7dd3fc"
        property real peakAlpha: 0.18
        renderTarget: Canvas.Image
        onGlowColorChanged: requestPaint()
        onPeakAlphaChanged: requestPaint()
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            var r = Math.min(width, height) / 2
            var g = ctx.createRadialGradient(width / 2, height / 2, 0, width / 2, height / 2, r)
            var rgb = Math.round(glowColor.r * 255) + "," + Math.round(glowColor.g * 255) + "," + Math.round(glowColor.b * 255)
            g.addColorStop(0.0, "rgba(" + rgb + "," + peakAlpha + ")")
            g.addColorStop(0.5, "rgba(" + rgb + "," + (peakAlpha * 0.35) + ")")
            g.addColorStop(1.0, "rgba(" + rgb + ",0)")
            ctx.fillStyle = g
            ctx.fillRect(0, 0, width, height)
        }
    }

    // Drifting ethereal mist blobs
    Item {
        anchors.fill: parent

        MistBlob {
            width: Math.min(root.width, root.height) * 0.92
            height: width
            property real drift: 0.2
            x: root.width * 0.06 + Math.sin(drift) * 55
            y: root.height * 0.02 + Math.cos(drift * 0.8) * 34
            glowColor: root.accentPrimary
            peakAlpha: root.isLight ? 0.24 : 0.16
            NumberAnimation on drift {
                from: 0.2; to: 0.2 + Math.PI * 2
                duration: Math.round(28000 * root.speedMul)
                loops: Animation.Infinite; running: root.motionActive
            }
        }

        MistBlob {
            width: Math.min(root.width, root.height) * 0.78
            height: width
            property real drift: 2.1
            x: root.width * 0.48 + Math.cos(drift) * 48
            y: root.height * 0.34 + Math.sin(drift * 0.9) * 36
            glowColor: root.accentSecondary
            peakAlpha: root.isLight ? 0.20 : 0.13
            NumberAnimation on drift {
                from: 2.1; to: 2.1 + Math.PI * 2
                duration: Math.round(34000 * root.speedMul)
                loops: Animation.Infinite; running: root.motionActive
            }
        }

        MistBlob {
            width: Math.min(root.width, root.height) * 0.65
            height: width
            property real drift: 4.0
            x: root.width * 0.28 + Math.sin(drift * 1.1) * 40
            y: root.height * 0.45 + Math.cos(drift) * 28
            glowColor: root.accentSoft
            peakAlpha: root.isLight ? 0.15 : 0.09
            NumberAnimation on drift {
                from: 4.0; to: 4.0 + Math.PI * 2
                duration: Math.round(38000 * root.speedMul)
                loops: Animation.Infinite; running: root.motionActive
            }
        }
    }

    // Floating calm bokeh light motes
    Repeater {
        model: (root.showMotes && root.motionActive) ? root.moteCount : 0
        Rectangle {
            required property int index
            property real life: 0
            property real baseX: root.width * (((index * 71 + 17) % 97) / 97.0)
            width: 3 + (index % 4) * 1.5
            height: width; radius: width / 2
            color: index % 3 === 0 ? root.accentSecondary : (index % 2 === 0 ? root.accentPrimary : root.textPrimary)
            x: baseX + Math.sin(life * Math.PI * 2 + index) * 22
            y: root.height + 16 - life * (root.height + 32)
            opacity: Math.sin(life * Math.PI) * (root.isLight ? 0.34 : 0.38)

            SequentialAnimation on life {
                loops: Animation.Infinite
                running: root.motionActive && root.showMotes
                PauseAnimation { duration: index * 780 }
                NumberAnimation { from: 0; to: 1; duration: Math.round((15000 + (index % 5) * 3000) * root.speedMul) }
            }
        }
    }

    // Center Emblem + Calm Water Ripple Halo
    Item {
        id: centerStage
        visible: root.logoMode !== 2 || root.showLogoGlow
        width: 320
        height: 320
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.height * 0.44 - height / 2

        // Soft glowing aura disc
        MistBlob {
            visible: root.showLogoGlow
            anchors.centerIn: parent
            width: 280 * root.logoScale
            height: width
            glowColor: root.accentPrimary
            peakAlpha: root.isLight ? 0.18 : 0.20
        }

        // Gentle concentric mist ripples
        Repeater {
            model: root.showLogoGlow ? 2 : 0
            Rectangle {
                required property int index
                property real wave: index * 0.5
                anchors.centerIn: parent
                width: (150 + wave * 150) * root.logoScale
                height: width; radius: width / 2
                color: "transparent"
                border.width: 1.2
                border.color: index === 0 ? root.accentPrimary : root.accentSecondary
                opacity: (1.0 - wave) * (root.isLight ? 0.35 : 0.38)

                SequentialAnimation on wave {
                    loops: Animation.Infinite
                    running: root.motionActive && root.showLogoGlow
                    PauseAnimation { duration: index * 1800 }
                    NumberAnimation { from: 0; to: 1; duration: Math.round(4200 * root.speedMul); easing.type: Easing.OutCubic }
                }
            }
        }

        Image {
            id: emblemImg
            visible: root.logoMode !== 2
            anchors.centerIn: parent
            width: 172 * root.logoScale
            height: 172 * root.logoScale
            source: {
                var p = root.customLogoPath.trim()
                if (root.logoMode === 1 && p.length > 0) {
                    if (p.indexOf("://") !== -1 || p.indexOf("../") === 0) return p
                    if (p.charAt(0) === "/") return "file://" + p
                    return p
                }
                return "../assets/aether-logo.png"
            }
            fillMode: Image.PreserveAspectFit
            mipmap: true
            smooth: true

            SequentialAnimation on scale {
                loops: Animation.Infinite
                running: root.motionActive && root.logoMode !== 2
                NumberAnimation { to: 1.025; duration: Math.round(4500 * root.speedMul); easing.type: Easing.InOutSine }
                NumberAnimation { to: 0.985; duration: Math.round(4500 * root.speedMul); easing.type: Easing.InOutSine }
            }
        }
    }

    // Minimal Serene Clock & Date
    Column {
        id: clockBlock
        visible: root.showClock || root.showDate
        spacing: 6
        x: {
            if (root.clockPosition === 1 || root.clockPosition === 2) return 72
            return (root.width - width) / 2
        }
        y: {
            if (root.clockPosition === 1) return 56
            if (root.clockPosition === 2 || root.clockPosition === 3) return root.height - height - 56
            if (!centerStage.visible) return (root.height - height) / 2
            var emblemBottom = centerStage.y + centerStage.height / 2 + (root.logoMode !== 2 ? Math.max(138, 86 * root.logoScale + 42) : 90)
            return emblemBottom + 16
        }

        Row {
            visible: root.showClock
            anchors.horizontalCenter: (root.clockPosition === 1 || root.clockPosition === 2) ? undefined : parent.horizontalCenter
            spacing: 8

            Text {
                text: root.clockTime
                color: root.textPrimary
                font.pixelSize: 52
                font.weight: Font.ExtraLight
                font.letterSpacing: 2
            }

            Text {
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 10
                text: root.clockPeriod
                color: root.accentPrimary
                font.pixelSize: 13
                font.weight: Font.Medium
                font.letterSpacing: 1.5
            }
        }

        Text {
            visible: root.showDate
            anchors.horizontalCenter: (root.clockPosition === 1 || root.clockPosition === 2) ? undefined : parent.horizontalCenter
            text: root.dateStr
            color: root.textSecondary
            font.pixelSize: 12
            font.letterSpacing: 2.6
        }
    }

    Component.onCompleted: refreshClock()
}
