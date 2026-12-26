import QtQuick

// Moving M3 tonal gradient + 5 independently morphing shapes + dynamic capsule
// with GPU-composited mouse parallax and subtle typing pulse.
Item {
    id: bg
    anchors.fill: parent
    clip: true

    required property var theme
    required property real bgPhase
    required property real spinPhase
    required property real typingPulse

    property real pointerX: 0.0
    property real pointerY: 0.0

    signal backgroundClicked()

    // Smoothly shifting tonal base gradient (100% periodic)
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            orientation: Gradient.Vertical
            GradientStop {
                position: 0.0
                color: bg.theme.mixColor(bg.theme.surfaceColor, bg.theme.primaryColor, 0.07 + 0.04 * Math.sin(bg.bgPhase))
            }
            GradientStop {
                position: 0.50
                color: bg.theme.mixColor(bg.theme.surfaceLow, bg.theme.surfaceColor, 0.5 + 0.35 * Math.cos(bg.bgPhase))
            }
            GradientStop {
                position: 1.0
                color: bg.theme.mixColor(bg.theme.surfaceColor, bg.theme.surfaceHigh, 0.40 + 0.25 * Math.sin(bg.bgPhase + 1.5))
            }
        }
    }

    MorphBlob {
        width: 340; height: 340
        x: 40 + 44 * Math.sin(bg.bgPhase) + bg.pointerX * 18
        y: 36 + 32 * Math.cos(bg.bgPhase) + bg.pointerY * 14
        rotation: bg.spinPhase
        scale: 1.0 + 0.05 * Math.sin(bg.bgPhase * 2) + 0.025 * bg.typingPulse
        lobeDepth: 0.12
        morphAmount: 0.045
        morphPhase: bg.bgPhase
        blobColor: bg.theme.alpha(bg.theme.primaryColor, 0.075)
        strokeColor: bg.theme.alpha(bg.theme.primaryColor, 0.15)
    }

    MorphBlob {
        width: 360; height: 360
        x: bg.width - 390 - 48 * Math.cos(bg.bgPhase) - bg.pointerX * 22
        y: bg.height - 380 + 30 * Math.sin(bg.bgPhase) - bg.pointerY * 18
        rotation: -bg.spinPhase
        scale: 1.0 + 0.06 * Math.cos(bg.bgPhase) + 0.028 * bg.typingPulse
        lobeDepth: 0.20
        morphAmount: 0.06
        morphPhase: bg.bgPhase + 1.2
        blobColor: bg.theme.alpha(bg.theme.primaryColor, 0.065)
        strokeColor: bg.theme.alpha(bg.theme.primaryColor, 0.14)
    }

    MorphBlob {
        width: 240; height: 240
        x: bg.width - 280 + 28 * Math.sin(bg.bgPhase + 2.0) + bg.pointerX * 14
        y: 78 + 34 * Math.cos(bg.bgPhase + 0.5) - bg.pointerY * 12
        rotation: bg.spinPhase * 2
        scale: 0.96 + 0.07 * Math.sin(bg.bgPhase + 1.0) + 0.022 * bg.typingPulse
        lobeDepth: 0.16
        morphAmount: 0.05
        morphPhase: bg.bgPhase + 2.4
        blobColor: bg.theme.alpha(bg.theme.onSurface, 0.04)
        strokeColor: bg.theme.alpha(bg.theme.primaryColor, 0.13)
    }

    MorphBlob {
        width: 230; height: 230
        x: 78 + 38 * Math.cos(bg.bgPhase + 1.4) - bg.pointerX * 16
        y: bg.height - 300 - 28 * Math.sin(bg.bgPhase + 0.8) + bg.pointerY * 14
        rotation: -bg.spinPhase
        scale: 1.0 + 0.05 * Math.cos(bg.bgPhase * 2) + 0.022 * bg.typingPulse
        lobeDepth: 0.15
        morphAmount: 0.05
        morphPhase: bg.bgPhase + 3.2
        blobColor: bg.theme.alpha(bg.theme.primaryColor, 0.06)
        strokeColor: bg.theme.alpha(bg.theme.onSurface, 0.09)
    }

    MorphBlob {
        width: 132; height: 132
        x: bg.width * 0.21 + 24 * Math.sin(bg.bgPhase + 0.7) + bg.pointerX * 26
        y: bg.height * 0.44 + 26 * Math.cos(bg.bgPhase + 1.9) + bg.pointerY * 20
        rotation: 45 + bg.spinPhase * 2
        scale: 1.0 + 0.032 * bg.typingPulse
        lobeDepth: 0.13
        morphAmount: 0.06
        morphPhase: bg.bgPhase * 2
        blobColor: bg.theme.alpha(bg.theme.primaryColor, 0.085)
        strokeColor: bg.theme.alpha(bg.theme.primaryColor, 0.20)
        strokeW: 1.0
    }

    // Dynamic morphing capsule (pill -> squircle -> circle, 100% GPU)
    Rectangle {
        property real capMorph: 0.5 + 0.5 * Math.sin(bg.bgPhase * 2 + 0.6)
        width: 58 + 44 * capMorph
        height: 58 - 16 * capMorph
        radius: 18 + 11 * (1.0 - Math.abs(capMorph * 2.0 - 1.0))
        x: bg.width * 0.76 - width / 2 - 22 * Math.cos(bg.bgPhase + 1.1) - bg.pointerX * 20
        y: bg.height * 0.48 - height / 2 + 26 * Math.sin(bg.bgPhase + 0.3) + bg.pointerY * 16
        rotation: -18 + 18 * Math.sin(bg.bgPhase) + bg.spinPhase
        scale: 1.0 + 0.03 * bg.typingPulse
        color: bg.theme.alpha(bg.theme.primaryColor, 0.065)
        border.width: 1.2
        border.color: bg.theme.alpha(bg.theme.primaryColor, 0.19)
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onPositionChanged: function(mouse) {
            bg.pointerX = (mouse.x / Math.max(1, bg.width) - 0.5) * 2.0
            bg.pointerY = (mouse.y / Math.max(1, bg.height) - 0.5) * 2.0
        }
        onClicked: bg.backgroundClicked()
    }
}
