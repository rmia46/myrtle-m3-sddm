import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects
import SddmComponents 2.0
import "components"
import "components/Quotes.js" as Quotes

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: theme.surfaceColor

    // -------------------------------------------------------------------------
    // Theme Engine (Dark & Light presets + 10 Hz dynamic color cycle)
    // -------------------------------------------------------------------------
    ThemeEngine {
        id: theme
        themeConfig: config
    }

    readonly property string uiFont: config.FontFamily || "Inter"
    readonly property string clockFont: config.ClockFontFamily || "Inter Display"
    readonly property string clockFormat: config.ClockFormat || "HH:mm"
    readonly property real cardOpacity: Number(config.CardOpacity || 0.78)
    readonly property int cardRadius: Number(config.CardRadius || 32)

    // -------------------------------------------------------------------------
    // State
    // -------------------------------------------------------------------------
    property int userIndex: (userModel.lastIndex >= 0 && userModel.lastIndex < userModel.count) ? userModel.lastIndex : 0
    property int sessionIndex: (sessionModel.lastIndex >= 0 && sessionModel.lastIndex < sessionModel.count) ? sessionModel.lastIndex : 0
    property string selectedSessionName: ""
    property bool loggingIn: false
    property bool showPassword: false
    property bool sessionMenuOpen: false
    property bool powerMenuOpen: false
    property bool presetMenuOpen: false
    property bool showTtyHint: false
    property string errorMessage: ""
    property date now: new Date()
    property int quoteIndex: 0

    // Seamless periodic animation phases (integer harmonic multipliers only)
    property real bgPhase: 0.0
    property real spinPhase: 0.0
    property real typingPulse: 0.0

    function currentUserName() {
        var idx = userModel.index(userIndex, 0)
        return userModel.data(idx, Qt.UserRole + 1) || userModel.lastUser || ""
    }

    function currentUserDisplay() {
        var idx = userModel.index(userIndex, 0)
        var realName = userModel.data(idx, Qt.UserRole + 2)
        if (realName && String(realName).trim().length > 0)
            return String(realName).trim()
        return String(currentUserName()).trim()
    }

    function currentUserIcon() {
        var idx = userModel.index(userIndex, 0)
        var icon = String(userModel.data(idx, Qt.UserRole + 4) || "").trim()
        if (!icon)
            return ""
        var lower = icon.toLowerCase()
        if (lower.endsWith("/sddm/faces/.face.icon") || lower.endsWith("/default.face.icon"))
            return ""
        return icon
    }

    function cleanSessionName(rawName, rawFile) {
        var s = String(rawName || "").trim()
        if (!s || s.indexOf("/") >= 0 || s.toLowerCase().endsWith(".desktop")) {
            s = String(rawFile || s)
            var slash = s.lastIndexOf("/")
            if (slash >= 0) s = s.substring(slash + 1)
            if (s.toLowerCase().endsWith(".desktop"))
                s = s.substring(0, s.length - 8)
            s = s.replace(/[-_]+/g, " ")
        }
        var lower = s.toLowerCase().trim()
        if (lower === "hyprland uwsm" || lower === "hyprland (uwsm-managed)") return "Hyprland UWSM"
        if (lower === "hyprland") return "Hyprland"
        if (lower.indexOf("plasma") >= 0) return "KDE Plasma"
        if (lower.indexOf("gnome") >= 0) return "GNOME"
        if (lower.indexOf("sway") >= 0) return "Sway"
        if (lower.indexOf("river") >= 0) return "River"
        if (lower.indexOf("niri") >= 0) return "Niri"
        if (lower.indexOf("xfce") >= 0) return "XFCE"
        var parts = s.trim().split(/\s+/)
        for (var i = 0; i < parts.length; i++) {
            var p = parts[i]
            if (p.toLowerCase() === "uwsm") parts[i] = "UWSM"
            else if (p.toLowerCase() === "kde") parts[i] = "KDE"
            else if (p.toLowerCase() === "gnome") parts[i] = "GNOME"
            else if (p.length > 0) parts[i] = p.charAt(0).toUpperCase() + p.substring(1)
        }
        return parts.join(" ") || "Desktop"
    }

    function currentSessionName() {
        if (selectedSessionName.length > 0)
            return selectedSessionName
        if (sessionModel.count <= 0)
            return "Desktop"
        var idx = sessionModel.index(sessionIndex, 0)
        var rawName = sessionModel.data(idx, Qt.UserRole + 4) || sessionModel.data(idx, Qt.DisplayRole)
        var rawFile = sessionModel.data(idx, Qt.UserRole + 2) || sessionModel.data(idx, Qt.UserRole + 1)
        return cleanSessionName(rawName, rawFile)
    }

    function userInitial() {
        var name = String(currentUserDisplay()).trim()
        return name.length > 0 ? name.charAt(0).toUpperCase() : "U"
    }

    function closeMenus() {
        sessionMenuOpen = false
        powerMenuOpen = false
        presetMenuOpen = false
    }

    function nextRandomQuote() {
        if (Quotes.list.length <= 1) return
        var n = Math.floor(Math.random() * Quotes.list.length)
        if (n === quoteIndex) n = (n + 1) % Quotes.list.length
        quoteIndex = n
    }

    function attemptLogin() {
        if (loggingIn)
            return
        if (passwordInput.text.length === 0) {
            errorMessage = "Enter your password"
            shakeAnim.restart()
            passwordInput.forceActiveFocus()
            return
        }
        errorMessage = ""
        loggingIn = true
        sddm.login(currentUserName(), passwordInput.text, sessionIndex)
    }

    // -------------------------------------------------------------------------
    // Timers & Seamless Animations
    // -------------------------------------------------------------------------
    Timer { interval: 1000; repeat: true; running: true; onTriggered: root.now = new Date() }
    Timer { id: ttyHintTimer; interval: 4200; repeat: false; onTriggered: root.showTtyHint = false }
    Timer { interval: 45000; repeat: true; running: true; onTriggered: quoteFade.restart() }

    NumberAnimation on bgPhase { from: 0; to: Math.PI * 2; duration: 24000; loops: Animation.Infinite; running: true }
    NumberAnimation on spinPhase { from: 0; to: 360; duration: 48000; loops: Animation.Infinite; running: true }
    NumberAnimation { id: pulseDecay; target: root; property: "typingPulse"; to: 0.0; duration: 420; easing.type: Easing.OutCubic }

    // -------------------------------------------------------------------------
    // SDDM signals
    // -------------------------------------------------------------------------
    Connections {
        target: sddm
        function onLoginFailed() {
            root.loggingIn = false
            root.errorMessage = "Incorrect password"
            passwordInput.text = ""
            shakeAnim.restart()
            passwordInput.forceActiveFocus()
        }
        function onLoginSucceeded() {
            root.errorMessage = ""
            root.loggingIn = false
            pwShapes.clear()
        }
        function onInformationMessage(message) {
            if (message && message.length > 0)
                root.errorMessage = message
        }
    }

    Component.onCompleted: {
        quoteIndex = Math.floor(Math.random() * Quotes.list.length)
        passwordInput.forceActiveFocus()
        introAnim.start()
    }

    // -------------------------------------------------------------------------
    // Ambient Background (modular component)
    // -------------------------------------------------------------------------
    AmbientBackground {
        theme: theme
        bgPhase: root.bgPhase
        spinPhase: root.spinPhase
        typingPulse: root.typingPulse
        onBackgroundClicked: {
            root.closeMenus()
            passwordInput.forceActiveFocus()
        }
    }

    // -------------------------------------------------------------------------
    // Top-left: Active Session Pill
    // -------------------------------------------------------------------------
    Rectangle {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.leftMargin: 28
        anchors.topMargin: 22
        height: 36
        width: infoRow.implicitWidth + 28
        radius: 18
        color: theme.alpha(theme.surfaceCard, 0.60)
        border.width: 1
        border.color: theme.alpha(theme.outlineColor, 0.20)

        RowLayout {
            id: infoRow
            anchors.centerIn: parent
            spacing: 8

            Rectangle { width: 7; height: 7; radius: 3.5; color: theme.primaryColor }
            Text {
                text: root.currentSessionName()
                font.family: root.uiFont
                font.pixelSize: 12
                font.weight: Font.DemiBold
                color: theme.primaryColor
            }
        }
    }

    // -------------------------------------------------------------------------
    // Top-right: Optional Live Light/Dark Toggle + Color Preset Selector
    // Controlled by ShowThemeSwitcher=true|false in theme.conf (default: false)
    // -------------------------------------------------------------------------
    Row {
        visible: String(config.ShowThemeSwitcher || "false").toLowerCase() === "true"
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.rightMargin: 28
        anchors.topMargin: 22
        spacing: 8
        z: 40

        Rectangle {
            width: 36; height: 36; radius: 18
            color: theme.alpha(theme.surfaceCard, modeMouse.containsMouse ? 0.92 : 0.65)
            border.width: 1
            border.color: theme.alpha(theme.outlineColor, 0.22)
            scale: modeMouse.pressed ? 0.93 : 1.0
            Behavior on color { ColorAnimation { duration: 130 } }
            Behavior on scale { NumberAnimation { duration: 110; easing.type: Easing.OutCubic } }

            Canvas {
                anchors.centerIn: parent
                width: 16; height: 16
                property bool light: theme.isLight
                property color icColor: theme.onSurface
                onLightChanged: requestPaint()
                onIcColorChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = icColor
                    ctx.lineWidth = 1.5
                    ctx.lineCap = "round"
                    if (light) {
                        ctx.beginPath()
                        ctx.arc(8.2, 8.2, 4.9, -Math.PI * 0.35, Math.PI * 1.15, false)
                        ctx.arc(10.6, 5.8, 3.8, Math.PI * 0.92, Math.PI * 1.72, true)
                        ctx.closePath()
                        ctx.stroke()
                    } else {
                        ctx.beginPath()
                        ctx.arc(8, 8, 3.0, 0, Math.PI * 2)
                        ctx.stroke()
                        for (var i = 0; i < 8; i++) {
                            var a = (i / 8) * Math.PI * 2
                            ctx.beginPath()
                            ctx.moveTo(8 + Math.cos(a) * 5.0, 8 + Math.sin(a) * 5.0)
                            ctx.lineTo(8 + Math.cos(a) * 6.5, 8 + Math.sin(a) * 6.5)
                            ctx.stroke()
                        }
                    }
                }
            }

            MouseArea {
                id: modeMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    theme.isLight = !theme.isLight
                    passwordInput.forceActiveFocus()
                }
            }
        }

        Item {
            width: presetPill.width
            height: presetPill.height

            Rectangle {
                id: presetPill
                height: 36
                width: presetRow.implicitWidth + 24
                radius: 18
                color: theme.alpha(theme.surfaceCard, presetMouse.containsMouse ? 0.88 : 0.60)
                border.width: 1
                border.color: theme.alpha(root.presetMenuOpen ? theme.primaryColor : theme.outlineColor,
                                          root.presetMenuOpen ? 0.48 : 0.20)
                Behavior on color { ColorAnimation { duration: 130 } }

                RowLayout {
                    id: presetRow
                    anchors.centerIn: parent
                    spacing: 8

                    Rectangle {
                        width: 10; height: 10; radius: 5
                        color: theme.primaryColor
                        border.width: 1
                        border.color: theme.alpha(theme.onSurface, 0.25)
                    }
                    Text {
                        text: theme.activePresetLabel()
                        font.family: root.uiFont
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        color: theme.onSurface
                    }
                    Canvas {
                        width: 8; height: 5
                        property color c: theme.onSurfaceVariant
                        onCChanged: requestPaint()
                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.reset()
                            ctx.strokeStyle = c
                            ctx.lineWidth = 1.4
                            ctx.lineCap = "round"
                            ctx.lineJoin = "round"
                            ctx.beginPath()
                            ctx.moveTo(1, 1); ctx.lineTo(4, 4); ctx.lineTo(7, 1)
                            ctx.stroke()
                        }
                    }
                }

                MouseArea {
                    id: presetMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.presetMenuOpen = !root.presetMenuOpen
                        root.sessionMenuOpen = false
                        root.powerMenuOpen = false
                        passwordInput.forceActiveFocus()
                    }
                }
            }

            Rectangle {
                anchors.right: parent.right
                anchors.top: presetPill.bottom
                anchors.topMargin: 8
                width: 176
                height: presetCol.implicitHeight + 16
                radius: 18
                color: theme.alpha(theme.surfaceHigh, 0.96)
                border.width: 1
                border.color: theme.alpha(theme.outlineColor, 0.28)
                visible: root.presetMenuOpen

                Column {
                    id: presetCol
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 8
                    spacing: 3

                    component PresetItem: Rectangle {
                        property string pid: ""
                        property string label: ""
                        property color swatch: theme.primaryColor
                        width: presetCol.width
                        height: 34
                        radius: 11
                        property bool active: theme.activePreset === pid
                        color: active ? theme.alpha(theme.primaryColor, 0.20)
                                      : (piMouse.containsMouse ? theme.alpha(theme.onSurface, 0.08) : "transparent")
                        RowLayout {
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.leftMargin: 11
                            spacing: 9
                            Rectangle {
                                width: 10; height: 10; radius: 5
                                color: swatch
                                border.width: 1
                                border.color: theme.alpha(theme.onSurface, 0.22)
                            }
                            Text {
                                text: label
                                font.family: root.uiFont
                                font.pixelSize: 12
                                font.weight: active ? Font.DemiBold : Font.Medium
                                color: active ? theme.primaryColor : theme.onSurface
                            }
                        }
                        MouseArea {
                            id: piMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                theme.activePreset = pid
                                root.presetMenuOpen = false
                                passwordInput.forceActiveFocus()
                            }
                        }
                    }

                    PresetItem { pid: "dynamic"; label: "Dynamic"; swatch: theme.primaryColor }
                    Repeater {
                        model: theme.activePalettes
                        PresetItem { pid: modelData.id; label: modelData.name; swatch: modelData.primary }
                    }
                    PresetItem { pid: "custom"; label: "Custom"; swatch: config.Primary || "#9ecafc" }
                }
            }
        }
    }

    // -------------------------------------------------------------------------
    // Center Stack: Clock + Date + M3 Login Card
    // -------------------------------------------------------------------------
    ColumnLayout {
        id: centerStack
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -14
        spacing: 24
        opacity: 0
        transform: Translate { id: introShift; y: 20 }

        ParallelAnimation {
            id: introAnim
            NumberAnimation { target: centerStack; property: "opacity"; from: 0; to: 1; duration: 380; easing.type: Easing.OutCubic }
            NumberAnimation { target: introShift; property: "y"; from: 20; to: 0; duration: 460; easing.type: Easing.OutBack; easing.overshoot: 0.7 }
        }

        ColumnLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 4

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: Qt.formatDateTime(root.now, root.clockFormat)
                font.family: root.clockFont
                font.pixelSize: 88
                font.weight: Font.Medium
                font.letterSpacing: -2.2
                color: theme.onSurface
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: Qt.formatDateTime(root.now, "dddd, d MMMM")
                font.family: root.uiFont
                font.pixelSize: 16
                font.weight: Font.Medium
                color: theme.alpha(theme.onSurface, 0.88)
            }
        }

        Rectangle {
            id: card
            Layout.alignment: Qt.AlignHCenter
            width: 392
            implicitHeight: cardContent.implicitHeight + 56
            radius: root.cardRadius
            color: theme.isLight
                   ? theme.alpha(theme.mixColor(theme.surfaceCard, theme.primaryColor, 0.06), Math.min(root.cardOpacity, 0.62))
                   : theme.alpha(theme.surfaceCard, root.cardOpacity)
            border.width: 1
            border.color: theme.isLight
                          ? theme.alpha(theme.primaryColor, 0.22)
                          : theme.alpha(theme.outlineColor, 0.24)

            transform: Translate { id: cardShake; x: 0 }

            SequentialAnimation {
                id: shakeAnim
                NumberAnimation { target: cardShake; property: "x"; to: -10; duration: 55; easing.type: Easing.OutQuad }
                NumberAnimation { target: cardShake; property: "x"; to: 10;  duration: 65; easing.type: Easing.InOutQuad }
                NumberAnimation { target: cardShake; property: "x"; to: -7;  duration: 60; easing.type: Easing.InOutQuad }
                NumberAnimation { target: cardShake; property: "x"; to: 5;   duration: 55; easing.type: Easing.InOutQuad }
                NumberAnimation { target: cardShake; property: "x"; to: 0;   duration: 75; easing.type: Easing.OutCubic }
            }

            ColumnLayout {
                id: cardContent
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: 26
                anchors.rightMargin: 26
                spacing: 16

                // Inline M3 Expressive Profile Carousel
                ColumnLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 10

                    RowLayout {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 14

                        Rectangle {
                            visible: userModel.count > 1
                            width: 32; height: 32; radius: 16
                            color: prevMouse.containsMouse ? theme.alpha(theme.primaryColor, 0.16) : theme.alpha(theme.surfaceHigh, 0.50)
                            border.width: 1; border.color: theme.alpha(theme.outlineColor, 0.18)
                            scale: prevMouse.pressed ? 0.90 : 1.0
                            Behavior on color { ColorAnimation { duration: 130 } }
                            Behavior on scale { NumberAnimation { duration: 110; easing.type: Easing.OutCubic } }
                            Canvas {
                                anchors.centerIn: parent; width: 8; height: 12
                                property color c: theme.onSurface; onCChanged: requestPaint()
                                onPaint: {
                                    var ctx = getContext("2d"); ctx.reset()
                                    ctx.strokeStyle = c; ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                                    ctx.beginPath(); ctx.moveTo(6.5, 1.5); ctx.lineTo(1.5, 6); ctx.lineTo(6.5, 10.5); ctx.stroke()
                                }
                            }
                            MouseArea {
                                id: prevMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    root.userIndex = (root.userIndex - 1 + userModel.count) % userModel.count
                                    root.errorMessage = ""; userSwapAnim.restart(); passwordInput.forceActiveFocus()
                                }
                            }
                        }

                        Item {
                            id: avatarWrapper
                            width: 108; height: 108

                            SequentialAnimation {
                                id: userSwapAnim
                                ParallelAnimation {
                                    NumberAnimation { target: avatarWrapper; property: "scale"; to: 0.88; duration: 90; easing.type: Easing.InCubic }
                                    NumberAnimation { target: avatarWrapper; property: "opacity"; to: 0.55; duration: 90 }
                                }
                                ParallelAnimation {
                                    NumberAnimation { target: avatarWrapper; property: "scale"; to: 1.0; duration: 220; easing.type: Easing.OutBack; easing.overshoot: 1.25 }
                                    NumberAnimation { target: avatarWrapper; property: "opacity"; to: 1.0; duration: 160 }
                                }
                            }

                            Canvas {
                                anchors.fill: parent; rotation: root.spinPhase
                                property color ringColor: theme.primaryColor; onRingColorChanged: requestPaint()
                                onPaint: {
                                    var ctx = getContext("2d"); ctx.reset()
                                    var cx = width / 2, cy = height / 2, r = width * 0.40
                                    ctx.beginPath()
                                    for (var i = 0; i <= 72; i++) {
                                        var a = (i / 72) * Math.PI * 2, rad = r * (0.93 + 0.08 * Math.cos(8 * a))
                                        if (i === 0) ctx.moveTo(cx + rad * Math.cos(a), cy + rad * Math.sin(a))
                                        else ctx.lineTo(cx + rad * Math.cos(a), cy + rad * Math.sin(a))
                                    }
                                    ctx.closePath(); ctx.strokeStyle = theme.alpha(ringColor, 0.32); ctx.lineWidth = 1.4; ctx.stroke()
                                }
                            }

                            Canvas {
                                anchors.centerIn: parent; width: 92; height: 92
                                property color badgeColor: theme.primaryColor; onBadgeColorChanged: requestPaint()
                                onPaint: {
                                    var ctx = getContext("2d"); ctx.reset()
                                    var cx = width / 2, cy = height / 2, r = width * 0.39
                                    ctx.beginPath()
                                    for (var i = 0; i <= 72; i++) {
                                        var a = (i / 72) * Math.PI * 2, rad = r * (0.91 + 0.11 * Math.cos(8 * a))
                                        if (i === 0) ctx.moveTo(cx + rad * Math.cos(a), cy + rad * Math.sin(a))
                                        else ctx.lineTo(cx + rad * Math.cos(a), cy + rad * Math.sin(a))
                                    }
                                    ctx.closePath()
                                    ctx.fillStyle = theme.alpha(badgeColor, 0.22); ctx.fill()
                                    ctx.strokeStyle = theme.alpha(badgeColor, 0.50); ctx.lineWidth = 1.6; ctx.stroke()
                                }
                            }

                            Image {
                                id: avatarImg
                                anchors.centerIn: parent; width: 66; height: 66
                                sourceSize: Qt.size(132, 132)
                                source: root.currentUserIcon()
                                fillMode: Image.PreserveAspectCrop; visible: false; smooth: true
                            }
                            Rectangle {
                                id: avatarMask
                                anchors.centerIn: parent; width: 66; height: 66; radius: 33
                                visible: false
                                layer.enabled: true
                                layer.smooth: true
                            }
                            MultiEffect {
                                anchors.fill: avatarImg
                                source: avatarImg
                                maskEnabled: true
                                maskSource: avatarMask
                                visible: root.currentUserIcon().length > 0 && avatarImg.status === Image.Ready
                            }

                            Text {
                                anchors.centerIn: parent
                                visible: root.currentUserIcon().length === 0 || avatarImg.status !== Image.Ready
                                text: root.userInitial()
                                font.family: root.clockFont; font.pixelSize: 32; font.weight: Font.DemiBold
                                color: theme.primaryColor
                            }
                        }

                        Rectangle {
                            visible: userModel.count > 1
                            width: 32; height: 32; radius: 16
                            color: nextMouse.containsMouse ? theme.alpha(theme.primaryColor, 0.16) : theme.alpha(theme.surfaceHigh, 0.50)
                            border.width: 1; border.color: theme.alpha(theme.outlineColor, 0.18)
                            scale: nextMouse.pressed ? 0.90 : 1.0
                            Behavior on color { ColorAnimation { duration: 130 } }
                            Behavior on scale { NumberAnimation { duration: 110; easing.type: Easing.OutCubic } }
                            Canvas {
                                anchors.centerIn: parent; width: 8; height: 12
                                property color c: theme.onSurface; onCChanged: requestPaint()
                                onPaint: {
                                    var ctx = getContext("2d"); ctx.reset()
                                    ctx.strokeStyle = c; ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                                    ctx.beginPath(); ctx.moveTo(1.5, 1.5); ctx.lineTo(6.5, 6); ctx.lineTo(1.5, 10.5); ctx.stroke()
                                }
                            }
                            MouseArea {
                                id: nextMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    root.userIndex = (root.userIndex + 1) % userModel.count
                                    root.errorMessage = ""; userSwapAnim.restart(); passwordInput.forceActiveFocus()
                                }
                            }
                        }
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: root.currentUserDisplay()
                        font.family: root.uiFont; font.pixelSize: 16; font.weight: Font.DemiBold
                        color: theme.onSurface
                    }

                    Row {
                        Layout.alignment: Qt.AlignHCenter
                        visible: userModel.count > 1
                        spacing: 6
                        Repeater {
                            model: userModel.count
                            Rectangle {
                                property bool active: index === root.userIndex
                                width: active ? 20 : 6; height: 6; radius: 3
                                color: active ? theme.primaryColor : theme.alpha(theme.onSurfaceVariant, 0.35)
                                Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutBack; easing.overshoot: 1.2 } }
                                Behavior on color { ColorAnimation { duration: 150 } }
                                MouseArea {
                                    anchors.fill: parent; anchors.margins: -4; cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (root.userIndex !== index) {
                                            root.userIndex = index; root.errorMessage = ""; userSwapAnim.restart()
                                        }
                                        passwordInput.forceActiveFocus()
                                    }
                                }
                            }
                        }
                    }
                }

                // Password pill + Morph-shaped Sign In arrow button
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Rectangle {
                        Layout.fillWidth: true
                        height: 52
                        radius: 26
                        color: theme.alpha(theme.surfaceHigh, 0.92)
                        border.width: passwordInput.activeFocus ? 2 : 1
                        border.color: root.errorMessage.length > 0
                                      ? theme.errorColor
                                      : (passwordInput.activeFocus ? theme.primaryColor : theme.alpha(theme.outlineColor, 0.28))
                        Behavior on border.color { ColorAnimation { duration: 140 } }

                        TextInput {
                            id: passwordInput
                            anchors.left: parent.left; anchors.right: eyeBtn.left
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.leftMargin: 20; anchors.rightMargin: 6
                            echoMode: root.showPassword ? TextInput.Normal : TextInput.Password
                            passwordCharacter: "•"
                            font.family: root.uiFont; font.pixelSize: 14
                            color: root.showPassword ? theme.onSurface : "transparent"
                            cursorVisible: root.showPassword && activeFocus
                            selectionColor: root.showPassword ? theme.alpha(theme.primaryColor, 0.35) : "transparent"
                            selectedTextColor: root.showPassword ? theme.onSurface : "transparent"
                            clip: true; enabled: !root.loggingIn

                            Keys.onReturnPressed: root.attemptLogin()
                            Keys.onEnterPressed: root.attemptLogin()
                            Keys.onEscapePressed: root.closeMenus()
                            onTextChanged: {
                                if (root.errorMessage.length > 0 && text.length > 0)
                                    root.errorMessage = ""
                                root.typingPulse = 1.0
                                pulseDecay.restart()
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "Password"
                                font.family: root.uiFont; font.pixelSize: 14
                                color: theme.alpha(theme.onSurfaceVariant, 0.65)
                                visible: passwordInput.text.length === 0
                            }
                        }

                        PasswordShapes {
                            id: pwShapes
                            anchors.left: parent.left; anchors.right: eyeBtn.left
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.leftMargin: 20; anchors.rightMargin: 6
                            height: 28
                            visible: !root.showPassword
                            textLength: passwordInput.text.length
                            showCaret: passwordInput.activeFocus && !root.showPassword
                            fillColor: root.errorMessage.length > 0 ? theme.errorColor : theme.primaryColor
                            caretColor: theme.primaryColor
                        }

                        Item {
                            id: eyeBtn
                            anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                            anchors.rightMargin: 8; width: 34; height: 34
                            Rectangle {
                                anchors.fill: parent; radius: 17
                                color: eyeMouse.containsMouse ? theme.alpha(theme.onSurface, 0.08) : "transparent"
                                Behavior on color { ColorAnimation { duration: 120 } }
                            }
                            Canvas {
                                anchors.centerIn: parent; width: 18; height: 14
                                property bool open: root.showPassword
                                property color c: theme.onSurfaceVariant
                                onOpenChanged: requestPaint(); onCChanged: requestPaint()
                                onPaint: {
                                    var ctx = getContext("2d"); ctx.reset()
                                    ctx.strokeStyle = c; ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round"
                                    ctx.beginPath(); ctx.moveTo(1.5, 7); ctx.quadraticCurveTo(9, 0.5, 16.5, 7); ctx.quadraticCurveTo(9, 13.5, 1.5, 7); ctx.stroke()
                                    ctx.beginPath(); ctx.arc(9, 7, 2.2, 0, Math.PI * 2); ctx.stroke()
                                    if (!open) { ctx.beginPath(); ctx.moveTo(2.5, 12.5); ctx.lineTo(15.5, 1.5); ctx.stroke() }
                                }
                            }
                            MouseArea {
                                id: eyeMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: { root.showPassword = !root.showPassword; passwordInput.forceActiveFocus() }
                            }
                        }
                    }

                    Item {
                        width: 56; height: 56
                        scale: submitMouse.pressed ? 0.90 : (submitMouse.containsMouse ? 1.07 : 1.0)
                        Behavior on scale { NumberAnimation { duration: 170; easing.type: Easing.OutBack; easing.overshoot: 1.4 } }

                        Canvas {
                            anchors.fill: parent
                            rotation: submitMouse.containsMouse ? 22.5 : 0
                            property real morph: submitMouse.containsMouse ? 0.14 : 0.09
                            property color btnColor: root.loggingIn
                                                     ? theme.alpha(theme.primaryColor, 0.65)
                                                     : (submitMouse.pressed
                                                        ? Qt.darker(theme.primaryColor, 1.12)
                                                        : (submitMouse.containsMouse ? Qt.lighter(theme.primaryColor, 1.08) : theme.primaryColor))
                            Behavior on rotation { NumberAnimation { duration: 220; easing.type: Easing.OutBack; easing.overshoot: 1.2 } }
                            Behavior on morph { NumberAnimation { duration: 190; easing.type: Easing.OutCubic } }
                            onMorphChanged: requestPaint(); onBtnColorChanged: requestPaint()
                            onPaint: {
                                var ctx = getContext("2d"); ctx.reset()
                                var cx = width / 2, cy = height / 2, r = width * 0.40
                                ctx.beginPath()
                                for (var i = 0; i <= 72; i++) {
                                    var a = (i / 72) * Math.PI * 2, rad = r * (0.94 + morph * Math.cos(8 * a))
                                    if (i === 0) ctx.moveTo(cx + rad * Math.cos(a), cy + rad * Math.sin(a))
                                    else ctx.lineTo(cx + rad * Math.cos(a), cy + rad * Math.sin(a))
                                }
                                ctx.closePath(); ctx.fillStyle = btnColor; ctx.fill()
                            }
                        }
                        Canvas {
                            anchors.centerIn: parent; width: 20; height: 20
                            property color c: theme.onPrimaryColor; onCChanged: requestPaint()
                            onPaint: {
                                var ctx = getContext("2d"); ctx.reset()
                                ctx.strokeStyle = c; ctx.lineWidth = 2.2; ctx.lineCap = "round"; ctx.lineJoin = "round"
                                ctx.beginPath(); ctx.moveTo(4, 10); ctx.lineTo(15.5, 10); ctx.stroke()
                                ctx.beginPath(); ctx.moveTo(10.5, 5); ctx.lineTo(15.5, 10); ctx.lineTo(10.5, 15); ctx.stroke()
                            }
                        }
                        MouseArea {
                            id: submitMouse; anchors.fill: parent; hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor; enabled: !root.loggingIn
                            onClicked: root.attemptLogin()
                        }
                    }
                }

                Item {
                    Layout.fillWidth: true
                    implicitHeight: (root.errorMessage.length > 0 || keyboard.capsLock) ? 18 : 0
                    clip: true
                    RowLayout {
                        anchors.centerIn: parent; spacing: 10
                        Text { visible: root.errorMessage.length > 0; text: root.errorMessage; font.family: root.uiFont; font.pixelSize: 12; font.weight: Font.Medium; color: theme.errorColor }
                        Text { visible: keyboard.capsLock; text: "Caps Lock is on"; font.family: root.uiFont; font.pixelSize: 12; font.weight: Font.Medium; color: theme.primaryColor }
                    }
                }
            }
        }
    }

    // -------------------------------------------------------------------------
    // Inline TTY Hint Toast
    // -------------------------------------------------------------------------
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom; anchors.bottomMargin: 82
        height: 40; width: ttyText.implicitWidth + 36; radius: 20
        color: theme.alpha(theme.surfaceHigh, 0.94)
        border.width: 1; border.color: theme.alpha(theme.primaryColor, 0.35)
        visible: opacity > 0.01; opacity: root.showTtyHint ? 1.0 : 0.0
        Behavior on opacity { NumberAnimation { duration: 180 } }
        Text {
            id: ttyText; anchors.centerIn: parent
            text: "Press Ctrl+Alt+F2 to open a TTY  ·  Ctrl+Alt+F1 to return"
            font.family: root.uiFont; font.pixelSize: 13; font.weight: Font.Medium
            color: theme.onSurface
        }
    }

    // -------------------------------------------------------------------------
    // Bottom-center: Philosophy Quote Section
    // -------------------------------------------------------------------------
    Item {
        anchors.bottom: parent.bottom; anchors.bottomMargin: 22
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(640, root.width - 520); height: quoteCol.implicitHeight

        SequentialAnimation {
            id: quoteFade
            NumberAnimation { target: quoteCol; property: "opacity"; to: 0.0; duration: 240; easing.type: Easing.InCubic }
            ScriptAction { script: root.nextRandomQuote() }
            NumberAnimation { target: quoteCol; property: "opacity"; to: 1.0; duration: 360; easing.type: Easing.OutCubic }
        }

        Column {
            id: quoteCol; width: parent.width; spacing: 4
            Text {
                width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap
                text: "“" + Quotes.list[root.quoteIndex].text + "”"
                font.family: root.uiFont; font.pixelSize: 12; font.italic: true
                color: theme.alpha(theme.onSurface, 0.42)
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter; spacing: 8
                Text { text: "— " + Quotes.list[root.quoteIndex].author; font.family: root.uiFont; font.pixelSize: 11; font.weight: Font.DemiBold; color: theme.alpha(theme.primaryColor, 0.52) }
                Text { text: "·  " + Quotes.list[root.quoteIndex].topic; font.family: root.uiFont; font.pixelSize: 11; color: theme.alpha(theme.onSurfaceVariant, 0.36) }
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { quoteFade.restart(); passwordInput.forceActiveFocus() } }
    }

    // -------------------------------------------------------------------------
    // Bottom-left: Environment / Session Selector
    // -------------------------------------------------------------------------
    Item {
        anchors.left: parent.left; anchors.bottom: parent.bottom
        anchors.leftMargin: 28; anchors.bottomMargin: 24
        width: sessionPill.width; height: sessionPill.height

        Rectangle {
            anchors.left: parent.left; anchors.bottom: sessionPill.top; anchors.bottomMargin: 10
            width: Math.max(228, sessionPill.width); height: sessionList.contentHeight + 16
            radius: 20; color: theme.alpha(theme.surfaceHigh, 0.96)
            border.width: 1; border.color: theme.alpha(theme.outlineColor, 0.28)
            visible: root.sessionMenuOpen && sessionModel.count > 0

            ListView {
                id: sessionList; anchors.fill: parent; anchors.margins: 8
                model: sessionModel; spacing: 4; interactive: false
                delegate: Rectangle {
                    width: sessionList.width; height: 38; radius: 13
                    property bool isSelected: index === root.sessionIndex
                    property string label: root.cleanSessionName(name, file)
                    Component.onCompleted: { if (isSelected) root.selectedSessionName = label }
                    color: isSelected ? theme.alpha(theme.primaryColor, 0.20)
                                      : (sessItemMouse.containsMouse ? theme.alpha(theme.onSurface, 0.08) : "transparent")
                    Text {
                        anchors.left: parent.left; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                        anchors.leftMargin: 14; anchors.rightMargin: 14
                        text: parent.label; elide: Text.ElideRight
                        font.family: root.uiFont; font.pixelSize: 13
                        font.weight: isSelected ? Font.DemiBold : Font.Medium
                        color: isSelected ? theme.primaryColor : theme.onSurface
                    }
                    MouseArea {
                        id: sessItemMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.sessionIndex = index; root.selectedSessionName = parent.label
                            root.sessionMenuOpen = false; passwordInput.forceActiveFocus()
                        }
                    }
                }
            }
        }

        Rectangle {
            id: sessionPill; height: 42; width: sessionRow.implicitWidth + 32; radius: 21
            color: theme.alpha(theme.surfaceCard, sessionMouse.containsMouse ? 0.92 : 0.72)
            border.width: 1
            border.color: theme.alpha(root.sessionMenuOpen ? theme.primaryColor : theme.outlineColor, root.sessionMenuOpen ? 0.45 : 0.22)
            Behavior on color { ColorAnimation { duration: 130 } }
            RowLayout {
                id: sessionRow; anchors.centerIn: parent; spacing: 9
                Canvas {
                    width: 14; height: 14; property color c: theme.primaryColor; onCChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d"); ctx.reset(); ctx.strokeStyle = c; ctx.lineWidth = 1.5; ctx.lineJoin = "round"
                        ctx.strokeRect(1.5, 2, 11, 8); ctx.beginPath(); ctx.moveTo(4.5, 12.5); ctx.lineTo(9.5, 12.5); ctx.stroke()
                    }
                }
                Text { text: root.currentSessionName(); font.family: root.uiFont; font.pixelSize: 13; font.weight: Font.Medium; color: theme.onSurface }
                Canvas {
                    width: 8; height: 5; property color c: theme.onSurfaceVariant; onCChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d"); ctx.reset(); ctx.strokeStyle = c; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                        ctx.beginPath(); ctx.moveTo(1, 4); ctx.lineTo(4, 1); ctx.lineTo(7, 4); ctx.stroke()
                    }
                }
            }
            MouseArea {
                id: sessionMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                onClicked: {
                    root.sessionMenuOpen = !root.sessionMenuOpen; root.powerMenuOpen = false; root.presetMenuOpen = false
                    passwordInput.forceActiveFocus()
                }
            }
        }
    }

    // -------------------------------------------------------------------------
    // Bottom-right: TTY Pill + Power Menu (Suspend · Restart · Shut down)
    // -------------------------------------------------------------------------
    Row {
        anchors.right: parent.right; anchors.bottom: parent.bottom
        anchors.rightMargin: 28; anchors.bottomMargin: 24; spacing: 10

        Rectangle {
            height: 42; width: ttyBtnRow.implicitWidth + 26; radius: 21
            color: theme.alpha(theme.surfaceCard, ttyBtnMouse.containsMouse ? 0.92 : 0.72)
            border.width: 1; border.color: theme.alpha(theme.outlineColor, 0.22)
            scale: ttyBtnMouse.pressed ? 0.96 : 1.0
            Behavior on color { ColorAnimation { duration: 130 } }
            Behavior on scale { NumberAnimation { duration: 110; easing.type: Easing.OutCubic } }
            RowLayout {
                id: ttyBtnRow; anchors.centerIn: parent; spacing: 7
                Canvas {
                    width: 14; height: 14; property color c: theme.onSurface; onCChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d"); ctx.reset(); ctx.strokeStyle = c; ctx.lineWidth = 1.5; ctx.lineCap = "round"; ctx.lineJoin = "round"
                        ctx.beginPath(); ctx.moveTo(2, 4); ctx.lineTo(6, 7); ctx.lineTo(2, 10); ctx.stroke()
                        ctx.beginPath(); ctx.moveTo(7.5, 10.5); ctx.lineTo(12, 10.5); ctx.stroke()
                    }
                }
                Text { text: "TTY"; font.family: root.uiFont; font.pixelSize: 12; font.weight: Font.Medium; color: theme.onSurface }
            }
            MouseArea {
                id: ttyBtnMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                onClicked: { root.powerMenuOpen = false; root.showTtyHint = true; ttyHintTimer.restart(); passwordInput.forceActiveFocus() }
            }
        }

        Item {
            width: powerMenuPill.width; height: powerMenuPill.height

            Rectangle {
                anchors.right: parent.right; anchors.bottom: powerMenuPill.top; anchors.bottomMargin: 10
                width: 184; height: powerMenuCol.implicitHeight + 16; radius: 20
                color: theme.alpha(theme.surfaceHigh, 0.96)
                border.width: 1; border.color: theme.alpha(theme.outlineColor, 0.28)
                visible: root.powerMenuOpen

                Column {
                    id: powerMenuCol; anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 8; spacing: 4

                    Rectangle {
                        width: parent.width; height: 38; radius: 13
                        color: mSuspMouse.containsMouse ? theme.alpha(theme.onSurface, 0.08) : "transparent"
                        RowLayout {
                            anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter; anchors.leftMargin: 14; spacing: 10
                            Canvas {
                                width: 14; height: 14; property color c: theme.onSurface; onCChanged: requestPaint()
                                onPaint: {
                                    var ctx = getContext("2d"); ctx.reset(); ctx.strokeStyle = c; ctx.lineWidth = 1.5; ctx.lineCap = "round"; ctx.lineJoin = "round"
                                    ctx.beginPath(); ctx.arc(7, 7, 4.8, -Math.PI * 0.35, Math.PI * 1.15, false)
                                    ctx.arc(9.2, 4.8, 3.8, Math.PI * 0.92, Math.PI * 1.72, true); ctx.closePath(); ctx.stroke()
                                }
                            }
                            Text { text: "Suspend"; font.family: root.uiFont; font.pixelSize: 13; font.weight: Font.Medium; color: theme.onSurface }
                        }
                        MouseArea { id: mSuspMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { root.powerMenuOpen = false; sddm.suspend() } }
                    }

                    Rectangle {
                        width: parent.width; height: 38; radius: 13
                        color: mRebMouse.containsMouse ? theme.alpha(theme.onSurface, 0.08) : "transparent"
                        RowLayout {
                            anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter; anchors.leftMargin: 14; spacing: 10
                            Canvas {
                                width: 14; height: 14; property color c: theme.onSurface; onCChanged: requestPaint()
                                onPaint: {
                                    var ctx = getContext("2d"); ctx.reset(); ctx.strokeStyle = c; ctx.lineWidth = 1.5; ctx.lineCap = "round"; ctx.lineJoin = "round"
                                    ctx.beginPath(); ctx.arc(7, 7, 4.6, -Math.PI * 0.2, Math.PI * 1.45, false); ctx.stroke()
                                    ctx.beginPath(); ctx.moveTo(7, 0.9); ctx.lineTo(9.8, 2.6); ctx.lineTo(7.2, 4.6); ctx.stroke()
                                }
                            }
                            Text { text: "Restart"; font.family: root.uiFont; font.pixelSize: 13; font.weight: Font.Medium; color: theme.onSurface }
                        }
                        MouseArea { id: mRebMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { root.powerMenuOpen = false; sddm.reboot() } }
                    }

                    Rectangle {
                        width: parent.width; height: 38; radius: 13
                        color: mOffMouse.containsMouse ? theme.alpha(theme.errorColor, 0.18) : "transparent"
                        RowLayout {
                            anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter; anchors.leftMargin: 14; spacing: 10
                            Canvas {
                                width: 14; height: 14; property color c: theme.errorColor; onCChanged: requestPaint()
                                onPaint: {
                                    var ctx = getContext("2d"); ctx.reset(); ctx.strokeStyle = c; ctx.lineWidth = 1.6; ctx.lineCap = "round"
                                    ctx.beginPath(); ctx.arc(7, 7.6, 4.4, -Math.PI * 0.28, Math.PI * 1.28, false); ctx.stroke()
                                    ctx.beginPath(); ctx.moveTo(7, 1.5); ctx.lineTo(7, 6.2); ctx.stroke()
                                }
                            }
                            Text { text: "Shut down"; font.family: root.uiFont; font.pixelSize: 13; font.weight: Font.DemiBold; color: theme.errorColor }
                        }
                        MouseArea { id: mOffMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { root.powerMenuOpen = false; sddm.powerOff() } }
                    }
                }
            }

            Rectangle {
                id: powerMenuPill; height: 42; width: powerBtnRow.implicitWidth + 30; radius: 21
                color: theme.alpha(theme.surfaceCard, powerBtnMouse.containsMouse ? 0.92 : 0.72)
                border.width: 1
                border.color: theme.alpha(root.powerMenuOpen ? theme.primaryColor : theme.outlineColor, root.powerMenuOpen ? 0.45 : 0.22)
                scale: powerBtnMouse.pressed ? 0.96 : 1.0
                Behavior on color { ColorAnimation { duration: 130 } }
                Behavior on scale { NumberAnimation { duration: 110; easing.type: Easing.OutCubic } }
                RowLayout {
                    id: powerBtnRow; anchors.centerIn: parent; spacing: 8
                    Canvas {
                        width: 15; height: 15; property color c: theme.onSurface; onCChanged: requestPaint()
                        onPaint: {
                            var ctx = getContext("2d"); ctx.reset(); ctx.strokeStyle = c; ctx.lineWidth = 1.6; ctx.lineCap = "round"
                            ctx.beginPath(); ctx.arc(7.5, 8.2, 4.8, -Math.PI * 0.28, Math.PI * 1.28, false); ctx.stroke()
                            ctx.beginPath(); ctx.moveTo(7.5, 1.6); ctx.lineTo(7.5, 6.8); ctx.stroke()
                        }
                    }
                    Text { text: "Power"; font.family: root.uiFont; font.pixelSize: 13; font.weight: Font.Medium; color: theme.onSurface }
                    Canvas {
                        width: 8; height: 5; property color c: theme.onSurfaceVariant; onCChanged: requestPaint()
                        onPaint: {
                            var ctx = getContext("2d"); ctx.reset(); ctx.strokeStyle = c; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                            ctx.beginPath(); ctx.moveTo(1, 4); ctx.lineTo(4, 1); ctx.lineTo(7, 4); ctx.stroke()
                        }
                    }
                }
                MouseArea {
                    id: powerBtnMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.powerMenuOpen = !root.powerMenuOpen; root.sessionMenuOpen = false; root.presetMenuOpen = false
                        passwordInput.forceActiveFocus()
                    }
                }
            }
        }
    }
}
