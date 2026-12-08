import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Dialogs as Dialogs
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    id: root
    twinFormLayouts: parentLayout

    property var configDialog
    property var wallpaperConfiguration
    property alias formLayout: root

    property alias cfg_themeMode: modeCombo.currentIndex
    property alias cfg_logoMode: logoCombo.currentIndex
    property alias cfg_customLogoPath: customLogoInput.text
    property alias cfg_logoSizePercent: logoSizeSlider.value
    property alias cfg_showLogoGlow: glowCheck.checked
    property alias cfg_showClock: clockCheck.checked
    property alias cfg_clock24Hour: hour24Check.checked
    property alias cfg_showDate: dateCheck.checked
    property alias cfg_clockPosition: clockPosCombo.currentIndex
    property alias cfg_enableAnimations: animCheck.checked
    property alias cfg_pauseMode: pauseCombo.currentIndex
    property alias cfg_driftSpeed: speedCombo.currentIndex
    property alias cfg_showMotes: motesCheck.checked
    property alias cfg_moteCount: motesSpin.value

    Dialogs.FileDialog {
        id: logoDialog
        title: "Select Custom Logo"
        nameFilters: ["Images (*.png *.svg *.svgz *.jpg *.jpeg *.webp)", "All files (*)"]
        onAccepted: {
            var url = selectedFile.toString()
            if (url.indexOf("file://") === 0) url = decodeURIComponent(url.slice(7))
            customLogoInput.text = url
            logoCombo.currentIndex = 1
        }
    }

    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: "Appearance & Emblem"
    }

    QQC2.ComboBox {
        id: modeCombo
        Kirigami.FormData.label: "Theme mode:"
        model: ["Dark Twilight", "Light Mist"]
    }

    QQC2.ComboBox {
        id: logoCombo
        Kirigami.FormData.label: "Center emblem:"
        model: ["Aether Mist Logo", "Custom Image", "Hidden"]
    }

    RowLayout {
        Kirigami.FormData.label: "Custom image:"
        enabled: logoCombo.currentIndex !== 2
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing
        QQC2.TextField {
            id: customLogoInput
            placeholderText: "Optional PNG/SVG path..."
            Layout.fillWidth: true
            onTextEdited: if (text.trim().length > 0) logoCombo.currentIndex = 1
        }
        QQC2.Button {
            text: "Browse..."
            onClicked: logoDialog.open()
        }
        QQC2.Button {
            text: "Clear"
            enabled: customLogoInput.text.length > 0
            onClicked: {
                customLogoInput.text = ""
                if (logoCombo.currentIndex === 1) logoCombo.currentIndex = 0
            }
        }
    }

    RowLayout {
        Kirigami.FormData.label: "Emblem size:"
        enabled: logoCombo.currentIndex !== 2
        spacing: Kirigami.Units.smallSpacing
        QQC2.Slider { id: logoSizeSlider; from: 60; to: 150; stepSize: 5; snapMode: QQC2.Slider.SnapAlways }
        QQC2.Label { text: Math.round(logoSizeSlider.value) + "%"; Layout.minimumWidth: 42 }
    }

    QQC2.CheckBox {
        id: glowCheck
        Kirigami.FormData.label: "Atmosphere halo:"
        text: "Show gentle ripple halo behind emblem"
    }

    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: "Clock & Date"
    }

    QQC2.CheckBox { id: clockCheck; Kirigami.FormData.label: "Digital clock:"; text: "Show clock" }
    QQC2.CheckBox { id: hour24Check; enabled: clockCheck.checked; text: "Use 24-hour format" }
    QQC2.CheckBox { id: dateCheck; text: "Show date" }

    QQC2.ComboBox {
        id: clockPosCombo
        Kirigami.FormData.label: "Clock placement:"
        enabled: clockCheck.checked || dateCheck.checked
        model: ["Below Emblem", "Top-Left", "Bottom-Left", "Bottom-Center"]
    }

    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: "Motion & Power Saving"
    }

    QQC2.CheckBox { id: animCheck; Kirigami.FormData.label: "Gentle motion:"; text: "Enable slow mist & ripple animations" }

    QQC2.ComboBox {
        id: speedCombo
        Kirigami.FormData.label: "Drift speed:"
        enabled: animCheck.checked
        model: ["Ultra-Slow", "Calm", "Gentle Breeze"]
    }

    QQC2.ComboBox {
        id: pauseCombo
        Kirigami.FormData.label: "Auto-pause:"
        enabled: animCheck.checked
        model: ["Never pause", "When a window is maximized or fullscreen", "When a window covers 80% of the screen"]
    }

    RowLayout {
        Kirigami.FormData.label: "Floating light motes:"
        enabled: animCheck.checked
        spacing: Kirigami.Units.smallSpacing
        QQC2.CheckBox { id: motesCheck; text: "Show" }
        QQC2.SpinBox { id: motesSpin; enabled: motesCheck.checked; from: 4; to: 24; stepSize: 2 }
    }
}
