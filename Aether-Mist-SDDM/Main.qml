import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import SddmComponents 2.0

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#060a12"

    function cfgStr(k, d) { return (typeof config !== "undefined" && config && config[k] !== undefined && String(config[k]).length > 0) ? String(config[k]) : d }
    function cfgBool(k, d) {
        if (typeof config === "undefined" || !config || config[k] === undefined) return d
        var v = String(config[k]).toLowerCase()
        return v === "true" || v === "1" || v === "yes"
    }
    function cfgInt(k, d) {
        if (typeof config === "undefined" || !config || config[k] === undefined) return d
        var n = parseInt(config[k], 10)
        return isNaN(n) ? d : n
    }
    function cfgReal(k, d) {
        if (typeof config === "undefined" || !config || config[k] === undefined) return d
        var n = parseFloat(config[k])
        return isNaN(n) ? d : n
    }

    property string logoPath: cfgStr("LogoPath", "assets/aether-logo.png")
    property bool showLogo: cfgBool("ShowLogo", true)
    property string subtitleText: cfgStr("SubtitleText", "AETHER MIST")
    property bool clock24Hour: cfgBool("Clock24Hour", false)
    property bool enableEffects: cfgBool("EnableEffects", true)
    property int idleDimSeconds: Math.max(10, cfgInt("IdleDimSeconds", 45))
    property real cardOpacity: Math.max(0.3, Math.min(0.96, cfgReal("BackgroundOpacity", 0.78)))

    readonly property color accent: "#7dd3fc"
    readonly property color accentMint: "#6ee7b7"
    readonly property color accentSoft: "#bae6fd"
    readonly property color textPrimary: "#f1f5f9"
    readonly property color textSecondary: "#94a3b8"

    property bool idleDimmed: false
    property string errorMsg: ""
    property int userIdx: (typeof userModel !== "undefined" && userModel && userModel.lastIndex >= 0) ? userModel.lastIndex : 0
    property int sessionIdx: (typeof sessionModel !== "undefined" && sessionModel && sessionModel.lastIndex >= 0) ? sessionModel.lastIndex : 0

    property string clockTime: ""
    property string clockPeriod: ""
    property string dateStr: ""

    function updateClock() {
        var now = new Date()
        var h = now.getHours()
        var m = now.getMinutes()
        var hStr = root.clock24Hour ? (h < 10 ? "0" + h : String(h)) : String(h % 12 || 12)
        var mStr = m < 10 ? "0" + m : String(m)
        root.clockTime = hStr + ":" + mStr
        root.clockPeriod = root.clock24Hour ? "24H" : (h < 12 ? "AM" : "PM")
        root.dateStr = Qt.formatDate(now, "dddd, d MMMM").toUpperCase()
    }

    function currentUserName() {
        if (typeof userModel === "undefined" || !userModel) return "user"
        var idx = userModel.index(root.userIdx, 0)
        return userModel.data(idx, Qt.UserRole + 1) || userModel.data(idx, Qt.DisplayRole) || "user"
    }

    function currentUserRealName() {
        if (typeof userModel === "undefined" || !userModel) return "User"
        var idx = userModel.index(root.userIdx, 0)
        return userModel.data(idx, Qt.UserRole + 2) || currentUserName()
    }

    function currentSessionName() {
        if (typeof sessionModel === "undefined" || !sessionModel) return "Plasma"
        var idx = sessionModel.index(root.sessionIdx, 0)
        return sessionModel.data(idx, Qt.DisplayRole) || "Plasma"
    }

    function attemptLogin() {
        if (typeof sddm === "undefined" || !sddm) return
        root.errorMsg = ""
        sddm.login(currentUserName(), passwordField.text, root.sessionIdx)
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.updateClock()
    }

    Timer {
        id: idleTimer
        interval: root.idleDimSeconds * 1000
        running: true
        repeat: false
        onTriggered: root.idleDimmed = true
    }

    function wake() {
        root.idleDimmed = false
        idleTimer.restart()
    }

    Connections {
        target: typeof sddm !== "undefined" ? sddm : null
        ignoreUnknownSignals: true
        function onLoginFailed() {
            root.errorMsg = "Authentication failed. Try again."
            passwordField.text = ""
            passwordField.forceActiveFocus()
            shakeAnim.start()
        }
        function onLoginSucceeded() {
            root.errorMsg = ""
        }
    }

    Keys.onPressed: function(event) {
        wake()
        if (event.key === Qt.Key_F3) {
            root.enableEffects = !root.enableEffects
            event.accepted = true
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        propagateComposedEvents: true
        onPositionChanged: function(mouse) { wake(); mouse.accepted = false }
        onPressed: function(mouse) { wake(); mouse.accepted = false }
    }

    // Serene twilight gradient background
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#060a12" }
            GradientStop { position: 0.5; color: "#0b1322" }
            GradientStop { position: 1.0; color: "#070b14" }
        }
    }

    component MistBlob: Canvas {
        property color glowColor: "#38bdf8"
        property real peakAlpha: 0.16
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

    // Drifting ethereal aurora blobs
    Item {
        anchors.fill: parent
        visible: root.enableEffects

        MistBlob {
            id: mistBlob1
            width: Math.min(root.width, root.height) * 0.90
            height: width
            property real drift: 0
            x: root.width * 0.08 + Math.sin(drift) * 45
            y: root.height * 0.02 + Math.cos(drift) * 28
            glowColor: "#38bdf8"
            peakAlpha: 0.17
            NumberAnimation on drift {
                from: 0; to: Math.PI * 2; duration: 24000
                loops: Animation.Infinite; running: root.enableEffects
            }
        }

        MistBlob {
            id: mistBlob2
            width: Math.min(root.width, root.height) * 0.78
            height: width
            property real drift: 1.5
            x: root.width * 0.45 + Math.cos(drift) * 40
            y: root.height * 0.32 + Math.sin(drift) * 32
            glowColor: "#34d399"
            peakAlpha: 0.13
            NumberAnimation on drift {
                from: 1.5; to: 1.5 + Math.PI * 2; duration: 30000
                loops: Animation.Infinite; running: root.enableEffects
            }
        }

        Repeater {
            model: 12
            Rectangle {
                required property int index
                property real phase: 0
                property real bx: root.width * (((index * 79 + 13) % 97) / 97.0)
                width: (index % 3) + 3
                height: width
                radius: width / 2
                color: index % 2 === 0 ? root.accentSoft : root.accentMint
                x: bx + Math.sin(phase * Math.PI * 2 + index) * 18
                y: root.height + 12 - phase * (root.height + 24)
                opacity: Math.sin(phase * Math.PI) * 0.35

                SequentialAnimation on phase {
                    loops: Animation.Infinite
                    running: root.enableEffects
                    PauseAnimation { duration: index * 900 }
                    NumberAnimation { from: 0; to: 1; duration: 15000 + (index % 4) * 3000 }
                }
            }
        }
    }

    // Center Clock & Frosted Login Card
    Column {
        id: centerColumn
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -20
        spacing: 24

        // Emblem + Clock Block (stays softly visible even in idle screensaver)
        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 12

            Image {
                visible: root.showLogo
                anchors.horizontalCenter: parent.horizontalCenter
                width: 96
                height: 96
                source: root.logoPath.charAt(0) === "/" ? ("file://" + root.logoPath) : root.logoPath
                fillMode: Image.PreserveAspectFit
                mipmap: true
                smooth: true

                SequentialAnimation on scale {
                    loops: Animation.Infinite
                    running: root.enableEffects && root.showLogo
                    NumberAnimation { to: 1.03; duration: 4000; easing.type: Easing.InOutSine }
                    NumberAnimation { to: 0.98; duration: 4000; easing.type: Easing.InOutSine }
                }
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 8
                Text {
                    text: root.clockTime
                    color: root.textPrimary
                    font.pixelSize: 64
                    font.weight: Font.ExtraLight
                    font.letterSpacing: 2
                }
                Text {
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 12
                    text: root.clockPeriod
                    color: root.accent
                    font.pixelSize: 15
                    font.weight: Font.Medium
                    font.letterSpacing: 1.5
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.dateStr
                color: root.textSecondary
                font.pixelSize: 12
                font.letterSpacing: 2.5
            }
        }

        // Frosted Glass Login Card
        Rectangle {
            id: loginCard
            anchors.horizontalCenter: parent.horizontalCenter
            width: 360
            height: 198
            radius: 18
            color: Qt.rgba(0.055, 0.086, 0.145, root.cardOpacity)
            border.width: 1
            border.color: Qt.rgba(0.49, 0.83, 0.99, 0.28)
            opacity: root.idleDimmed ? 0.0 : 1.0
            scale: root.idleDimmed ? 0.96 : 1.0
            visible: opacity > 0.01

            Behavior on opacity { NumberAnimation { duration: 450; easing.type: Easing.OutCubic } }
            Behavior on scale { NumberAnimation { duration: 450; easing.type: Easing.OutCubic } }

            SequentialAnimation on x {
                id: shakeAnim
                running: false
                NumberAnimation { to: loginCard.x - 10; duration: 55 }
                NumberAnimation { to: loginCard.x + 10; duration: 55 }
                NumberAnimation { to: loginCard.x - 6; duration: 55 }
                NumberAnimation { to: loginCard.x; duration: 55 }
            }

            Column {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 14

                // User row
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 8

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.currentUserRealName()
                        color: root.textPrimary
                        font.pixelSize: 16
                        font.weight: Font.Medium
                    }

                    Rectangle {
                        visible: typeof userModel !== "undefined" && userModel && userModel.count > 1
                        anchors.verticalCenter: parent.verticalCenter
                        width: 24; height: 24; radius: 12
                        color: Qt.rgba(0.49, 0.83, 0.99, 0.12)
                        border.width: 1; border.color: Qt.rgba(0.49, 0.83, 0.99, 0.3)
                        Text { anchors.centerIn: parent; text: "›"; color: root.accent; font.pixelSize: 14 }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: root.userIdx = (root.userIdx + 1) % userModel.count
                        }
                    }
                }

                // Password Field + Enter pill
                Rectangle {
                    width: parent.width
                    height: 44
                    radius: 12
                    color: Qt.rgba(0.03, 0.05, 0.09, 0.85)
                    border.width: 1
                    border.color: passwordField.activeFocus ? Qt.rgba(0.49, 0.83, 0.99, 0.72) : Qt.rgba(0.58, 0.64, 0.72, 0.25)

                    QQC2.TextField {
                        id: passwordField
                        anchors.left: parent.left
                        anchors.right: submitBtn.left
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.leftMargin: 14
                        anchors.rightMargin: 8
                        echoMode: TextInput.Password
                        placeholderText: "Password"
                        placeholderTextColor: "#64748b"
                        color: root.textPrimary
                        font.pixelSize: 14
                        background: Item {}
                        focus: true
                        onAccepted: root.attemptLogin()
                        onTextChanged: root.wake()
                    }

                    Rectangle {
                        id: submitBtn
                        anchors.right: parent.right
                        anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        width: 32; height: 32; radius: 9
                        color: submitMouse.containsMouse ? Qt.rgba(0.49, 0.83, 0.99, 0.28) : Qt.rgba(0.49, 0.83, 0.99, 0.14)
                        Text { anchors.centerIn: parent; text: "→"; color: root.accentSoft; font.pixelSize: 15; font.weight: Font.Bold }
                        MouseArea {
                            id: submitMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: root.attemptLogin()
                        }
                    }
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.errorMsg.length > 0 ? root.errorMsg : root.subtitleText
                    color: root.errorMsg.length > 0 ? "#fb7185" : root.textSecondary
                    opacity: root.errorMsg.length > 0 ? 1.0 : 0.75
                    font.pixelSize: 11
                    font.letterSpacing: root.errorMsg.length > 0 ? 0.4 : 2.2
                }
            }
        }
    }

    // Bottom quiet bar (Session + Power options)
    Row {
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 28
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 14
        opacity: root.idleDimmed ? 0.15 : 0.88
        Behavior on opacity { NumberAnimation { duration: 400 } }

        Rectangle {
            height: 30
            width: sessTxt.implicitWidth + 24
            radius: 15
            color: Qt.rgba(0.06, 0.09, 0.16, 0.72)
            border.width: 1; border.color: Qt.rgba(0.49, 0.83, 0.99, 0.22)
            Text { id: sessTxt; anchors.centerIn: parent; text: root.currentSessionName(); color: root.textSecondary; font.pixelSize: 11 }
            MouseArea {
                anchors.fill: parent
                onClicked: if (typeof sessionModel !== "undefined" && sessionModel && sessionModel.count > 0) root.sessionIdx = (root.sessionIdx + 1) % sessionModel.count
            }
        }

        Repeater {
            model: [
                { label: "Sleep", act: "suspend" },
                { label: "Restart", act: "reboot" },
                { label: "Shut Down", act: "poweroff" }
            ]
            Rectangle {
                required property var modelData
                height: 30
                width: pLbl.implicitWidth + 22
                radius: 15
                color: pMouse.containsMouse ? Qt.rgba(0.49, 0.83, 0.99, 0.18) : Qt.rgba(0.06, 0.09, 0.16, 0.72)
                border.width: 1; border.color: Qt.rgba(0.49, 0.83, 0.99, 0.22)
                Text { id: pLbl; anchors.centerIn: parent; text: modelData.label; color: root.textSecondary; font.pixelSize: 11 }
                MouseArea {
                    id: pMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: {
                        if (typeof sddm === "undefined" || !sddm) return
                        if (modelData.act === "suspend" && sddm.canSuspend) sddm.suspend()
                        else if (modelData.act === "reboot" && sddm.canReboot) sddm.reboot()
                        else if (modelData.act === "poweroff" && sddm.canPowerOff) sddm.powerOff()
                    }
                }
            }
        }
    }

    Component.onCompleted: {
        updateClock()
        passwordField.forceActiveFocus()
    }
}
