import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects
import SddmComponents 2.0

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: surfaceColor

    // -------------------------------------------------------------------------
    // Theme presets & dynamic fluid color engine
    // -------------------------------------------------------------------------
    readonly property var palettePresets: [
        {
            id: "fjord", name: "Fjord",
            surface: "#101418", surfaceLow: "#191c20", surfaceCard: "#1d2024", surfaceHigh: "#272a2f",
            onSurface: "#e0e2e8", onSurfaceVariant: "#b9bec7",
            primary: "#9ecafc", onPrimary: "#003355", outline: "#8c9199", error: "#ff9797"
        },
        {
            id: "wisteria", name: "Wisteria",
            surface: "#141219", surfaceLow: "#1b1822", surfaceCard: "#211e28", surfaceHigh: "#2c2834",
            onSurface: "#e7e1ee", onSurfaceVariant: "#c4bccd",
            primary: "#cbbcff", onPrimary: "#32245f", outline: "#91899c", error: "#ff9aa7"
        },
        {
            id: "blossom", name: "Blossom",
            surface: "#181114", surfaceLow: "#20171b", surfaceCard: "#261c21", surfaceHigh: "#31262b",
            onSurface: "#efe0e5", onSurfaceVariant: "#cbb8be",
            primary: "#f7b1cb", onPrimary: "#521d35", outline: "#9b8890", error: "#ff9e9e"
        },
        {
            id: "terracotta", name: "Terracotta",
            surface: "#181210", surfaceLow: "#201916", surfaceCard: "#261e1b", surfaceHigh: "#312824",
            onSurface: "#f0e1da", onSurfaceVariant: "#cbbab2",
            primary: "#ffb596", onPrimary: "#54210c", outline: "#9a8880", error: "#ff948f"
        },
        {
            id: "moss", name: "Moss",
            surface: "#111512", surfaceLow: "#171c18", surfaceCard: "#1d231e", surfaceHigh: "#272e28",
            onSurface: "#dfe5df", onSurfaceVariant: "#b8c1b8",
            primary: "#a4d3a7", onPrimary: "#11381b", outline: "#879288", error: "#ff9b93"
        },
        {
            id: "obsidian", name: "Obsidian",
            surface: "#111214", surfaceLow: "#181a1d", surfaceCard: "#1e2024", surfaceHigh: "#292c31",
            onSurface: "#e6e8ec", onSurfaceVariant: "#b6bcc5",
            primary: "#d8dde6", onPrimary: "#1c1e22", outline: "#858b94", error: "#ff9c9c"
        }
    ]

    readonly property var lightPresets: [
        {
            id: "fjord", name: "Fjord",
            surface: "#f3f6fb", surfaceLow: "#eaeff7", surfaceCard: "#ffffff", surfaceHigh: "#e4eaf4",
            onSurface: "#171c22", onSurfaceVariant: "#4a5360",
            primary: "#1e63a6", onPrimary: "#ffffff", outline: "#727b88", error: "#ba1a1a"
        },
        {
            id: "wisteria", name: "Wisteria",
            surface: "#f7f4fb", surfaceLow: "#efeaf6", surfaceCard: "#ffffff", surfaceHigh: "#e9e2f2",
            onSurface: "#1c1824", onSurfaceVariant: "#524a5e",
            primary: "#5b45a3", onPrimary: "#ffffff", outline: "#787086", error: "#b3263e"
        },
        {
            id: "blossom", name: "Blossom",
            surface: "#fbf4f6", surfaceLow: "#f4eaee", surfaceCard: "#ffffff", surfaceHigh: "#efe1e6",
            onSurface: "#22181c", onSurfaceVariant: "#5b4b51",
            primary: "#9a3962", onPrimary: "#ffffff", outline: "#847279", error: "#b8252b"
        },
        {
            id: "terracotta", name: "Terracotta",
            surface: "#fbf5f1", surfaceLow: "#f4ebe5", surfaceCard: "#ffffff", surfaceHigh: "#eee3db",
            onSurface: "#231a16", onSurfaceVariant: "#5c4d46",
            primary: "#9d4623", onPrimary: "#ffffff", outline: "#84736b", error: "#b8231d"
        },
        {
            id: "moss", name: "Moss",
            surface: "#f2f7f3", surfaceLow: "#e8f0e9", surfaceCard: "#ffffff", surfaceHigh: "#e0eae2",
            onSurface: "#161d17", onSurfaceVariant: "#485549",
            primary: "#2e6b38", onPrimary: "#ffffff", outline: "#6d7b6e", error: "#b6261f"
        },
        {
            id: "obsidian", name: "Obsidian",
            surface: "#f4f5f7", surfaceLow: "#eceef1", surfaceCard: "#ffffff", surfaceHigh: "#e5e8ec",
            onSurface: "#16181c", onSurfaceVariant: "#4c525c",
            primary: "#2c3138", onPrimary: "#ffffff", outline: "#737a84", error: "#b3261e"
        }
    ]

    property bool isLight: String(config.ColorMode || "dark").toLowerCase() === "light"
    property string activePreset: String(config.ColorPreset || "custom").toLowerCase()
    property bool presetMenuOpen: false
    property real colorPhase: 0.0

    readonly property var activePalettes: isLight ? lightPresets : palettePresets
    readonly property var dynamicStops: [0, 1, 2, 3, 4] // Fjord → Wisteria → Blossom → Terracotta → Moss → Fjord

    function presetById(pid) {
        var list = activePalettes
        for (var i = 0; i < list.length; i++) {
            if (list[i].id === pid)
                return list[i]
        }
        return null
    }

    function activePresetLabel() {
        if (activePreset === "dynamic") return "Dynamic"
        var p = presetById(activePreset)
        return p ? p.name : "Custom"
    }

    function sampleDynamic(key) {
        var list = activePalettes
        var n = dynamicStops.length
        var scaled = (colorPhase % 1.0) * n
        var idx = Math.floor(scaled)
        var frac = scaled - idx
        // Smooth cosine ease between adjacent palettes
        var t = 0.5 - 0.5 * Math.cos(frac * Math.PI)
        var a = list[dynamicStops[idx % n]]
        var b = list[dynamicStops[(idx + 1) % n]]
        return mixColor(Qt.color(a[key]), Qt.color(b[key]), t)
    }

    function resolveToken(key, fallback) {
        if (activePreset === "dynamic")
            return sampleDynamic(key)
        var p = presetById(activePreset)
        if (p)
            return Qt.color(p[key])
        return Qt.color(fallback)
    }

    readonly property color surfaceColor: resolveToken("surface", config.Surface || "#101418")
    readonly property color surfaceLow: resolveToken("surfaceLow", config.SurfaceContainerLow || "#191c20")
    readonly property color surfaceCard: resolveToken("surfaceCard", config.SurfaceContainer || "#1d2024")
    readonly property color surfaceHigh: resolveToken("surfaceHigh", config.SurfaceContainerHigh || "#272a2f")
    readonly property color onSurface: resolveToken("onSurface", config.OnSurface || "#e0e2e8")
    readonly property color onSurfaceVariant: resolveToken("onSurfaceVariant", config.OnSurfaceVariant || "#b9bec7")
    readonly property color primaryColor: resolveToken("primary", config.Primary || "#9ecafc")
    readonly property color onPrimaryColor: resolveToken("onPrimary", config.OnPrimary || "#003355")
    readonly property color outlineColor: resolveToken("outline", config.Outline || "#8c9199")
    readonly property color errorColor: resolveToken("error", config.Error || "#ff9797")

    readonly property string uiFont: config.FontFamily || "Inter"
    readonly property string clockFont: config.ClockFontFamily || "Inter Display"
    readonly property string clockFormat: config.ClockFormat || "HH:mm"
    readonly property string dateFormat: config.DateFormat || "dddd, d MMMM"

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
    property bool userMenuOpen: false
    property bool powerMenuOpen: false
    property bool showTtyHint: false
    property string errorMessage: ""
    property int nextShapeUid: 1
    property date now: new Date()
    property int quoteIndex: 0
    readonly property var quotes: [
        { text: "Act only according to that maxim whereby you can will that it should become a universal law.", author: "Immanuel Kant", topic: "Universalism" },
        { text: "We are what we repeatedly do. Excellence, then, is not an act, but a habit.", author: "Aristotle", topic: "Ethics" },
        { text: "Waste no more time arguing about what a good man should be. Be one.", author: "Marcus Aurelius", topic: "Morality" },
        { text: "The price good men pay for indifference to public affairs is to be ruled by evil men.", author: "Plato", topic: "Politics" },
        { text: "Man is born free, and everywhere he is in chains.", author: "Jean-Jacques Rousseau", topic: "Politics" },
        { text: "No man is free who is not master of himself.", author: "Epictetus", topic: "Freedom" },
        { text: "The highest activity a human being can attain is learning for understanding, because to understand is to be free.", author: "Baruch Spinoza", topic: "Reason" },
        { text: "To be wronged is nothing, unless you continue to remember it.", author: "Confucius", topic: "Morality" },
        { text: "The sad truth is that most evil is done by people who never make up their minds to be good or evil.", author: "Hannah Arendt", topic: "Morality" },
        { text: "Where there is no law, there is no freedom.", author: "John Locke", topic: "Politics" },
        { text: "The only freedom which deserves the name is that of pursuing our own good in our own way.", author: "John Stuart Mill", topic: "Liberty" },
        { text: "I am a citizen of the world.", author: "Diogenes", topic: "Universalism" },
        { text: "We suffer more often in imagination than in reality.", author: "Seneca", topic: "Stoicism" },
        { text: "The unexamined life is not worth living.", author: "Socrates", topic: "Philosophy" },
        { text: "Human beings cannot live without social organization and cooperation.", author: "Ibn Khaldun", topic: "Politics" },
        { text: "Attention is the rarest and purest form of generosity.", author: "Simone Weil", topic: "Morality" },
        { text: "Knowing others is intelligence; knowing yourself is true wisdom.", author: "Lao Tzu", topic: "Wisdom" },
        { text: "In the midst of winter, I found there was, within me, an invincible summer.", author: "Albert Camus", topic: "Meaning" },
        { text: "Reason is, and ought only to be the slave of the passions.", author: "David Hume", topic: "Mind" },
        { text: "The most wonderful thing in the world is to know how to belong to oneself.", author: "Michel de Montaigne", topic: "Freedom" },
        { text: "Justice is the first virtue of social institutions, as truth is of systems of thought.", author: "John Rawls", topic: "Politics" },
        { text: "A society grows great when old men plant trees in whose shade they shall never sit.", author: "Greek Proverb", topic: "Universalism" },
        { text: "He who has a why to live can bear almost any how.", author: "Friedrich Nietzsche", topic: "Meaning" },
        { text: "It is not enough to have a good mind; the main thing is to use it well.", author: "René Descartes", topic: "Reason" },
        { text: "Do not dwell in the past, do not dream of the future, concentrate the mind on the present moment.", author: "Buddha", topic: "Presence" },
        { text: "Freedom is never voluntarily given by the oppressor; it must be demanded by the oppressed.", author: "Martin Luther King Jr.", topic: "Politics" },
        { text: "We live in the best of possible worlds only when we choose to make it better.", author: "Voltaire", topic: "Ethics" },
        { text: "Treat humanity never merely as a means to an end, but always at the same time as an end.", author: "Immanuel Kant", topic: "Morality" }
    ]

    function nextRandomQuote() {
        if (quotes.length <= 1) return
        var n = Math.floor(Math.random() * quotes.length)
        if (n === quoteIndex) n = (n + 1) % quotes.length
        quoteIndex = n
    }

    // Seamless periodic phase [0, 2π) — all harmonic multipliers MUST be integers
    property real bgPhase: 0.0
    // Dedicated seamless 360° spin phase — all spin multipliers MUST be integers
    property real spinPhase: 0.0
    // Normalized mouse parallax [-1, 1] and subtle typing breathing pulse [0, 1]
    property real pointerX: 0.0
    property real pointerY: 0.0
    property real typingPulse: 0.0

    // Per-preset subtle shape signature (lobes for the 5 ambient MorphBlobs)
    readonly property var shapeSets: ({
        fjord:      [8, 4, 3, 6, 4],
        wisteria:   [7, 5, 3, 8, 4],
        blossom:    [6, 8, 4, 5, 3],
        terracotta: [4, 8, 3, 4, 6],
        moss:       [6, 5, 4, 7, 3],
        obsidian:   [8, 4, 4, 6, 4]
    })

    function dynamicMorphState() {
        var n = dynamicStops.length
        var scaled = (colorPhase % 1.0) * n
        var idx = Math.floor(scaled)
        var frac = scaled - idx
        var t = 0.5 - 0.5 * Math.cos(frac * Math.PI)
        var idA = activePalettes[dynamicStops[idx % n]].id
        var idB = activePalettes[dynamicStops[(idx + 1) % n]].id
        return { idA: idA, idB: idB, t: t }
    }

    function presetLobe(slot, fallback) {
        if (activePreset === "dynamic") {
            var st = dynamicMorphState()
            var setA = shapeSets[st.idA]
            return setA ? setA[slot] : fallback
        }
        var set = shapeSets[activePreset]
        return set ? set[slot] : fallback
    }

    function presetLobeNext(slot, fallback) {
        if (activePreset === "dynamic") {
            var st = dynamicMorphState()
            var setB = shapeSets[st.idB]
            return setB ? setB[slot] : fallback
        }
        var set = shapeSets[activePreset]
        return set ? set[slot] : fallback
    }

    function presetLobeBlend() {
        if (activePreset === "dynamic")
            return dynamicMorphState().t
        return 0.0
    }

    function alpha(c, a) {
        return Qt.rgba(c.r, c.g, c.b, a)
    }

    function mixColor(c1, c2, t) {
        return Qt.rgba(
            c1.r + (c2.r - c1.r) * t,
            c1.g + (c2.g - c1.g) * t,
            c1.b + (c2.b - c1.b) * t,
            1.0
        )
    }

    function currentUserName() {
        var idx = userModel.index(userIndex, 0)
        return userModel.data(idx, Qt.UserRole + 1) || userModel.lastUser || ""
    }

    function currentUserDisplay() {
        var idx = userModel.index(userIndex, 0)
        var realName = userModel.data(idx, Qt.UserRole + 2)
        if (realName && String(realName).trim().length > 0)
            return String(realName)
        return currentUserName()
    }

    function currentUserIcon() {
        var idx = userModel.index(userIndex, 0)
        return userModel.data(idx, Qt.UserRole + 4) || ""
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
        // Title-case fallback preserving acronyms like UWSM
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

    function currentSessionFile() {
        if (sessionModel.count <= 0)
            return ""
        var idx = sessionModel.index(sessionIndex, 0)
        return String(sessionModel.data(idx, Qt.UserRole + 1) || "")
    }

    function sessionTypeLabel() {
        var f = currentSessionFile().toLowerCase()
        var n = currentSessionName().toLowerCase()
        if (f.indexOf("wayland") >= 0 || n.indexOf("hyprland") >= 0 || n.indexOf("sway") >= 0 || n.indexOf("river") >= 0 || n.indexOf("niri") >= 0)
            return "Wayland"
        if (f.indexOf("x11") >= 0 || f.indexOf("xorg") >= 0 || n.indexOf("x11") >= 0)
            return "X11"
        return "Session"
    }

    function userInitial() {
        var name = currentUserDisplay()
        return name.length > 0 ? name.charAt(0).toUpperCase() : "U"
    }

    function closeMenus() {
        sessionMenuOpen = false
        userMenuOpen = false
        powerMenuOpen = false
        presetMenuOpen = false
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
    // Timers & Seamless Infinite Animations
    // -------------------------------------------------------------------------
    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: root.now = new Date()
    }

    Timer {
        id: ttyHintTimer
        interval: 4200
        repeat: false
        onTriggered: root.showTtyHint = false
    }

    NumberAnimation on bgPhase {
        from: 0
        to: Math.PI * 2
        duration: 24000
        loops: Animation.Infinite
        running: true
    }

    NumberAnimation on spinPhase {
        from: 0
        to: 360
        duration: 48000
        loops: Animation.Infinite
        running: true
    }

    // Gentle decay for typing breathing pulse (pure GPU scale nudge)
    NumberAnimation {
        id: pulseDecay
        target: root
        property: "typingPulse"
        to: 0.0
        duration: 420
        easing.type: Easing.OutCubic
    }
    // Seamless fluid color cycle when ColorPreset=dynamic (throttled to 10 Hz — zero CPU waste)
    Timer {
        interval: 100
        repeat: true
        running: root.activePreset === "dynamic"
        onTriggered: {
            var next = root.colorPhase + (100.0 / 60000.0)
            root.colorPhase = next >= 1.0 ? next - 1.0 : next
        }
    }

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
            shapeModel.clear()
        }
        function onInformationMessage(message) {
            if (message && message.length > 0)
                root.errorMessage = message
        }
    }

    Timer {
        interval: 45000
        repeat: true
        running: true
        onTriggered: quoteFade.restart()
    }

    Component.onCompleted: {
        quoteIndex = Math.floor(Math.random() * quotes.length)
        passwordInput.forceActiveFocus()
        introAnim.start()
    }

    // -------------------------------------------------------------------------
    // Abstract M3 Expressive Moving Tonal Background (no glow circles)
    // -------------------------------------------------------------------------
    Item {
        id: abstractBg
        anchors.fill: parent
        clip: true

        // Smoothly shifting tonal base gradient (100% periodic)
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                orientation: Gradient.Vertical
                GradientStop {
                    position: 0.0
                    color: root.mixColor(root.surfaceColor, root.primaryColor, 0.07 + 0.04 * Math.sin(root.bgPhase))
                }
                GradientStop {
                    position: 0.50
                    color: root.mixColor(root.surfaceLow, root.surfaceColor, 0.5 + 0.35 * Math.cos(root.bgPhase))
                }
                GradientStop {
                    position: 1.0
                    color: root.mixColor(root.surfaceColor, root.surfaceHigh, 0.40 + 0.25 * Math.sin(root.bgPhase + 1.5))
                }
            }
        }

        // Reusable GPU-composited M3 shape component
        // Every shape smoothly relaxes into a pure circle, swaps lobe count invisibly
        // at the circle midpoint, and blooms into the new random M3 shape — NEVER deformed.
        component MorphBlob: Canvas {
            property int lobes: 8
            property int lobesNext: 4
            property real blendT: 0.0
            property bool swappedThisCycle: false
            property real morphDurationMs: 6500
            property real lobeDepth: 0.13
            property real morphAmount: 0.05
            property real morphPhase: 0.0
            property color blobColor: root.alpha(root.primaryColor, 0.08)
            property color strokeColor: root.alpha(root.primaryColor, 0.16)
            property real strokeW: 1.2
            readonly property var lobePool: [3, 4, 5, 6, 7, 8]

            function pickNextLobe() {
                var next = lobePool[Math.floor(Math.random() * lobePool.length)]
                if (next === lobes)
                    next = lobePool[(lobePool.indexOf(lobes) + 1 + Math.floor(Math.random() * (lobePool.length - 1))) % lobePool.length]
                lobesNext = next
                swappedThisCycle = false
                morphDurationMs = 5200 + Math.random() * 5000
            }

            Component.onCompleted: {
                lobes = lobePool[Math.floor(Math.random() * lobePool.length)]
                pickNextLobe()
                blendT = Math.random() * 0.45
            }

            Timer {
                interval: 80
                repeat: true
                running: true
                onTriggered: {
                    var next = parent.blendT + (80.0 / parent.morphDurationMs)
                    if (!parent.swappedThisCycle && next >= 0.5) {
                        parent.lobes = parent.lobesNext
                        parent.swappedThisCycle = true
                    }
                    if (next >= 1.0) {
                        parent.pickNextLobe()
                        parent.blendT = 0.0
                    } else {
                        parent.blendT = next
                    }
                }
            }

            onBlobColorChanged: requestPaint()
            onStrokeColorChanged: requestPaint()
            onBlendTChanged: requestPaint()

            transform: Scale {
                origin.x: width / 2
                origin.y: height / 2
                xScale: 1.0 + morphAmount * Math.sin(morphPhase)
                yScale: 1.0 + morphAmount * Math.cos(morphPhase)
            }

            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                var cx = width / 2
                var cy = height / 2
                var baseR = Math.min(width, height) * 0.33
                var steps = 64
                // Steep circle pass-through: lingers as a crisp M3 shape, sweeps quickly past circle at t=0.5
                var env = Math.pow(Math.abs(Math.cos(blendT * Math.PI)), 0.55)
                var depth = lobeDepth * env

                ctx.beginPath()
                for (var i = 0; i <= steps; i++) {
                    var a = (i / steps) * Math.PI * 2
                    var r = baseR * (1.0 + depth * Math.cos(lobes * a))
                    var px = cx + r * Math.cos(a)
                    var py = cy + r * Math.sin(a)
                    if (i === 0) ctx.moveTo(px, py)
                    else ctx.lineTo(px, py)
                }
                ctx.closePath()
                ctx.fillStyle = blobColor
                ctx.fill()
                if (strokeW > 0) {
                    ctx.lineWidth = strokeW
                    ctx.strokeStyle = strokeColor
                    ctx.stroke()
                }
            }
        }

        // Top-left large M3 cookie (parallax + preset lobes + typing pulse)
        MorphBlob {
            width: 340; height: 340
            x: 40 + 44 * Math.sin(root.bgPhase) + root.pointerX * 18
            y: 36 + 32 * Math.cos(root.bgPhase) + root.pointerY * 14
            rotation: root.spinPhase
            scale: 1.0 + 0.05 * Math.sin(root.bgPhase * 2) + 0.025 * root.typingPulse
            lobeDepth: 0.12
            morphAmount: 0.045
            morphPhase: root.bgPhase
            blobColor: root.alpha(root.primaryColor, 0.075)
            strokeColor: root.alpha(root.primaryColor, 0.15)
        }

        // Bottom-right clover / blossom
        MorphBlob {
            width: 360; height: 360
            x: root.width - 390 - 48 * Math.cos(root.bgPhase) - root.pointerX * 22
            y: root.height - 380 + 30 * Math.sin(root.bgPhase) - root.pointerY * 18
            rotation: -root.spinPhase
            scale: 1.0 + 0.06 * Math.cos(root.bgPhase) + 0.028 * root.typingPulse
            lobeDepth: 0.20
            morphAmount: 0.06
            morphPhase: root.bgPhase + 1.2
            blobColor: root.alpha(root.primaryColor, 0.065)
            strokeColor: root.alpha(root.primaryColor, 0.14)
        }

        // Top-right soft plectrum
        MorphBlob {
            width: 240; height: 240
            x: root.width - 280 + 28 * Math.sin(root.bgPhase + 2.0) + root.pointerX * 14
            y: 78 + 34 * Math.cos(root.bgPhase + 0.5) - root.pointerY * 12
            rotation: root.spinPhase * 2
            scale: 0.96 + 0.07 * Math.sin(root.bgPhase + 1.0) + 0.022 * root.typingPulse
            lobeDepth: 0.16
            morphAmount: 0.05
            morphPhase: root.bgPhase + 2.4
            blobColor: root.alpha(root.onSurface, 0.04)
            strokeColor: root.alpha(root.primaryColor, 0.13)
        }

        // Bottom-left drifting flower
        MorphBlob {
            width: 230; height: 230
            x: 78 + 38 * Math.cos(root.bgPhase + 1.4) - root.pointerX * 16
            y: root.height - 300 - 28 * Math.sin(root.bgPhase + 0.8) + root.pointerY * 14
            rotation: -root.spinPhase
            scale: 1.0 + 0.05 * Math.cos(root.bgPhase * 2) + 0.022 * root.typingPulse
            lobeDepth: 0.15
            morphAmount: 0.05
            morphPhase: root.bgPhase + 3.2
            blobColor: root.alpha(root.primaryColor, 0.06)
            strokeColor: root.alpha(root.onSurface, 0.09)
        }

        // Mid-left floating rounded diamond
        MorphBlob {
            width: 132; height: 132
            x: root.width * 0.21 + 24 * Math.sin(root.bgPhase + 0.7) + root.pointerX * 26
            y: root.height * 0.44 + 26 * Math.cos(root.bgPhase + 1.9) + root.pointerY * 20
            rotation: 45 + root.spinPhase * 2
            scale: 1.0 + 0.032 * root.typingPulse
            lobeDepth: 0.13
            morphAmount: 0.06
            morphPhase: root.bgPhase * 2
            blobColor: root.alpha(root.primaryColor, 0.085)
            strokeColor: root.alpha(root.primaryColor, 0.20)
            strokeW: 1.0
        }

        // Mid-right dynamic morphing capsule (sleek pill -> squircle -> circle, 100% GPU)
        Rectangle {
            id: morphCapsule
            property real capMorph: 0.5 + 0.5 * Math.sin(root.bgPhase * 2 + 0.6)
            width: 58 + 44 * capMorph
            height: 58 - 16 * capMorph
            radius: 18 + 11 * (1.0 - Math.abs(capMorph * 2.0 - 1.0))
            x: root.width * 0.76 - width / 2 - 22 * Math.cos(root.bgPhase + 1.1) - root.pointerX * 20
            y: root.height * 0.48 - height / 2 + 26 * Math.sin(root.bgPhase + 0.3) + root.pointerY * 16
            rotation: -18 + 18 * Math.sin(root.bgPhase) + root.spinPhase
            scale: 1.0 + 0.03 * root.typingPulse
            color: root.alpha(root.primaryColor, 0.065)
            border.width: 1.2
            border.color: root.alpha(root.primaryColor, 0.19)
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onPositionChanged: function(mouse) {
                root.pointerX = (mouse.x / Math.max(1, root.width) - 0.5) * 2.0
                root.pointerY = (mouse.y / Math.max(1, root.height) - 0.5) * 2.0
            }
            onClicked: {
                root.closeMenus()
                passwordInput.forceActiveFocus()
            }
        }
    }

    // -------------------------------------------------------------------------
    // Top-left: Clean Session Information Pill (no myrtle/hostname text)
    // -------------------------------------------------------------------------
    Rectangle {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.leftMargin: 28
        anchors.topMargin: 22
        height: 36
        width: infoRow.implicitWidth + 28
        radius: 18
        color: root.alpha(root.surfaceCard, 0.60)
        border.width: 1
        border.color: root.alpha(root.outlineColor, 0.20)

        RowLayout {
            id: infoRow
            anchors.centerIn: parent
            spacing: 8

            Rectangle {
                width: 7
                height: 7
                radius: 3.5
                color: root.primaryColor
            }

            Text {
                text: root.currentSessionName()
                font.family: root.uiFont
                font.pixelSize: 12
                font.weight: Font.DemiBold
                color: root.primaryColor
            }
        }
    }

    // -------------------------------------------------------------------------
    // Top-right: Light/Dark Toggle + Live Color Preset Selector
    // -------------------------------------------------------------------------
    Row {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.rightMargin: 28
        anchors.topMargin: 22
        spacing: 8
        z: 40

        // Sun / Moon mode toggle pill
        Rectangle {
            width: 36
            height: 36
            radius: 18
            color: root.alpha(root.surfaceCard, modeMouse.containsMouse ? 0.92 : 0.65)
            border.width: 1
            border.color: root.alpha(root.outlineColor, 0.22)
            scale: modeMouse.pressed ? 0.93 : 1.0
            Behavior on color { ColorAnimation { duration: 130 } }
            Behavior on scale { NumberAnimation { duration: 110; easing.type: Easing.OutCubic } }

            Canvas {
                anchors.centerIn: parent
                width: 16
                height: 16
                property bool light: root.isLight
                property color icColor: root.onSurface
                onLightChanged: requestPaint()
                onIcColorChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = icColor
                    ctx.fillStyle = icColor
                    ctx.lineWidth = 1.5
                    ctx.lineCap = "round"
                    if (light) {
                        // Crescent moon icon (switch to dark)
                        ctx.beginPath()
                        ctx.arc(8.2, 8.2, 4.9, -Math.PI * 0.35, Math.PI * 1.15, false)
                        ctx.arc(10.6, 5.8, 3.8, Math.PI * 0.92, Math.PI * 1.72, true)
                        ctx.closePath()
                        ctx.stroke()
                    } else {
                        // Sun icon (switch to light)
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
                    root.isLight = !root.isLight
                    passwordInput.forceActiveFocus()
                }
            }
        }

        // Preset selector container
        Item {
            id: presetContainer
            width: presetPill.width
            height: presetPill.height

        Rectangle {
            id: presetPill
            height: 36
            width: presetRow.implicitWidth + 24
            radius: 18
            color: root.alpha(root.surfaceCard, presetMouse.containsMouse ? 0.88 : 0.60)
            border.width: 1
            border.color: root.alpha(root.presetMenuOpen ? root.primaryColor : root.outlineColor,
                                     root.presetMenuOpen ? 0.48 : 0.20)
            Behavior on color { ColorAnimation { duration: 130 } }

            RowLayout {
                id: presetRow
                anchors.centerIn: parent
                spacing: 8

                Rectangle {
                    width: 10
                    height: 10
                    radius: 5
                    color: root.primaryColor
                    border.width: 1
                    border.color: root.alpha(root.onSurface, 0.25)
                }

                Text {
                    text: root.activePresetLabel()
                    font.family: root.uiFont
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: root.onSurface
                }

                Canvas {
                    width: 8
                    height: 5
                    onPaint: {
                        var ctx = getContext("2d")
                        ctx.reset()
                        ctx.strokeStyle = root.onSurfaceVariant
                        ctx.lineWidth = 1.4
                        ctx.lineCap = "round"
                        ctx.lineJoin = "round"
                        ctx.beginPath()
                        ctx.moveTo(1, 1)
                        ctx.lineTo(4, 4)
                        ctx.lineTo(7, 1)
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
                    root.userMenuOpen = false
                    root.powerMenuOpen = false
                    passwordInput.forceActiveFocus()
                }
            }
        }

        // Preset dropdown menu
        Rectangle {
            anchors.right: parent.right
            anchors.top: presetPill.bottom
            anchors.topMargin: 8
            width: 176
            height: presetCol.implicitHeight + 16
            radius: 18
            color: root.alpha(root.surfaceHigh, 0.96)
            border.width: 1
            border.color: root.alpha(root.outlineColor, 0.28)
            visible: root.presetMenuOpen

            Column {
                id: presetCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 8
                spacing: 3

                // Dynamic fluid option
                Rectangle {
                    width: parent.width
                    height: 34
                    radius: 11
                    property bool active: root.activePreset === "dynamic"
                    color: active
                           ? root.alpha(root.primaryColor, 0.20)
                           : (dynMouse.containsMouse ? root.alpha(root.onSurface, 0.08) : "transparent")
                    RowLayout {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.leftMargin: 11
                        spacing: 9
                        Rectangle {
                            width: 10; height: 10; radius: 5
                            color: root.primaryColor
                            border.width: 1
                            border.color: root.alpha(root.onSurface, 0.3)
                        }
                        Text {
                            text: "Dynamic"
                            font.family: root.uiFont
                            font.pixelSize: 12
                            font.weight: parent.parent.active ? Font.DemiBold : Font.Medium
                            color: parent.parent.active ? root.primaryColor : root.onSurface
                        }
                    }
                    MouseArea {
                        id: dynMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.activePreset = "dynamic"
                            root.presetMenuOpen = false
                            passwordInput.forceActiveFocus()
                        }
                    }
                }

                // Curated presets
                Repeater {
                    model: root.activePalettes

                    Rectangle {
                        width: presetCol.width
                        height: 34
                        radius: 11
                        property bool active: root.activePreset === modelData.id
                        color: active
                               ? root.alpha(root.primaryColor, 0.20)
                               : (pItemMouse.containsMouse ? root.alpha(root.onSurface, 0.08) : "transparent")
                        RowLayout {
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.leftMargin: 11
                            spacing: 9
                            Rectangle {
                                width: 10; height: 10; radius: 5
                                color: modelData.primary
                                border.width: 1
                                border.color: root.alpha(root.onSurface, 0.2)
                            }
                            Text {
                                text: modelData.name
                                font.family: root.uiFont
                                font.pixelSize: 12
                                font.weight: parent.parent.active ? Font.DemiBold : Font.Medium
                                color: parent.parent.active ? root.primaryColor : root.onSurface
                            }
                        }
                        MouseArea {
                            id: pItemMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.activePreset = modelData.id
                                root.presetMenuOpen = false
                                passwordInput.forceActiveFocus()
                            }
                        }
                    }
                }

                // Custom (theme.conf hex values)
                Rectangle {
                    width: parent.width
                    height: 34
                    radius: 11
                    property bool active: root.activePreset === "custom"
                    color: active
                           ? root.alpha(root.primaryColor, 0.20)
                           : (custMouse.containsMouse ? root.alpha(root.onSurface, 0.08) : "transparent")
                    RowLayout {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.leftMargin: 11
                        spacing: 9
                        Rectangle {
                            width: 10; height: 10; radius: 5
                            color: config.Primary || "#9ecafc"
                            border.width: 1
                            border.color: root.alpha(root.onSurface, 0.2)
                        }
                        Text {
                            text: "Custom"
                            font.family: root.uiFont
                            font.pixelSize: 12
                            font.weight: parent.parent.active ? Font.DemiBold : Font.Medium
                            color: parent.parent.active ? root.primaryColor : root.onSurface
                        }
                    }
                    MouseArea {
                        id: custMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.activePreset = "custom"
                            root.presetMenuOpen = false
                            passwordInput.forceActiveFocus()
                        }
                    }
                }
            }
        }
        }
    }

    // -------------------------------------------------------------------------
    // Center stack: Clock + Date + M3 Login Card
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
            NumberAnimation {
                target: centerStack
                property: "opacity"
                from: 0; to: 1
                duration: 380
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                target: introShift
                property: "y"
                from: 20; to: 0
                duration: 460
                easing.type: Easing.OutBack
                easing.overshoot: 0.7
            }
        }

        // Clock + Date directly underneath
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
                color: root.onSurface
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: Qt.formatDateTime(root.now, "dddd, d MMMM")
                font.family: root.uiFont
                font.pixelSize: 16
                font.weight: Font.Medium
                color: root.alpha(root.onSurface, 0.88)
            }
        }

        // Main M3 Login Card
        Rectangle {
            id: card
            Layout.alignment: Qt.AlignHCenter
            width: 392
            implicitHeight: cardContent.implicitHeight + 56
            radius: root.cardRadius
            color: root.isLight
                   ? root.alpha(root.mixColor(root.surfaceCard, root.primaryColor, 0.06), Math.min(root.cardOpacity, 0.62))
                   : root.alpha(root.surfaceCard, root.cardOpacity)
            border.width: 1
            border.color: root.isLight
                          ? root.alpha(root.primaryColor, 0.22)
                          : root.alpha(root.outlineColor, 0.24)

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

                // M3 Expressive Profile Container + Inline Carousel Switcher
                ColumnLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 10

                    RowLayout {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 14

                        // Previous user chevron (only shown when 2+ users exist)
                        Rectangle {
                            visible: userModel.count > 1
                            width: 32
                            height: 32
                            radius: 16
                            color: prevUserMouse.containsMouse
                                   ? root.alpha(root.primaryColor, 0.16)
                                   : root.alpha(root.surfaceHigh, 0.50)
                            border.width: 1
                            border.color: root.alpha(root.outlineColor, 0.18)
                            scale: prevUserMouse.pressed ? 0.90 : 1.0
                            Behavior on color { ColorAnimation { duration: 130 } }
                            Behavior on scale { NumberAnimation { duration: 110; easing.type: Easing.OutCubic } }

                            Canvas {
                                anchors.centerIn: parent
                                width: 8
                                height: 12
                                property color c: root.onSurface
                                onCChanged: requestPaint()
                                onPaint: {
                                    var ctx = getContext("2d")
                                    ctx.reset()
                                    ctx.strokeStyle = c
                                    ctx.lineWidth = 1.8
                                    ctx.lineCap = "round"
                                    ctx.lineJoin = "round"
                                    ctx.beginPath()
                                    ctx.moveTo(6.5, 1.5)
                                    ctx.lineTo(1.5, 6)
                                    ctx.lineTo(6.5, 10.5)
                                    ctx.stroke()
                                }
                            }

                            MouseArea {
                                id: prevUserMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    root.userIndex = (root.userIndex - 1 + userModel.count) % userModel.count
                                    root.errorMessage = ""
                                    userSwapAnim.restart()
                                    passwordInput.forceActiveFocus()
                                }
                            }
                        }

                        // Scalloped M3 cookie profile container
                        Item {
                            id: avatarWrapper
                            width: 108
                            height: 108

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

                            // Seamless rotating outer scalloped halo
                            Canvas {
                                anchors.fill: parent
                                rotation: root.spinPhase
                                property color ringColor: root.primaryColor
                                onRingColorChanged: requestPaint()
                                onPaint: {
                                    var ctx = getContext("2d")
                                    ctx.reset()
                                    var cx = width / 2, cy = height / 2
                                    var r = width * 0.40
                                    ctx.beginPath()
                                    for (var i = 0; i <= 96; i++) {
                                        var a = (i / 96) * Math.PI * 2
                                        var rad = r * (0.93 + 0.08 * Math.cos(8 * a))
                                        var px = cx + rad * Math.cos(a)
                                        var py = cy + rad * Math.sin(a)
                                        if (i === 0) ctx.moveTo(px, py)
                                        else ctx.lineTo(px, py)
                                    }
                                    ctx.closePath()
                                    ctx.strokeStyle = root.alpha(ringColor, 0.32)
                                    ctx.lineWidth = 1.4
                                    ctx.stroke()
                                }
                            }

                            // Filled M3 cookie badge
                            Canvas {
                                anchors.centerIn: parent
                                width: 92
                                height: 92
                                property color badgeColor: root.primaryColor
                                onBadgeColorChanged: requestPaint()
                                onPaint: {
                                    var ctx = getContext("2d")
                                    ctx.reset()
                                    var cx = width / 2, cy = height / 2
                                    var r = width * 0.39
                                    ctx.beginPath()
                                    for (var i = 0; i <= 96; i++) {
                                        var a = (i / 96) * Math.PI * 2
                                        var rad = r * (0.91 + 0.11 * Math.cos(8 * a))
                                        var px = cx + rad * Math.cos(a)
                                        var py = cy + rad * Math.sin(a)
                                        if (i === 0) ctx.moveTo(px, py)
                                        else ctx.lineTo(px, py)
                                    }
                                    ctx.closePath()
                                    ctx.fillStyle = root.alpha(badgeColor, 0.22)
                                    ctx.fill()
                                    ctx.strokeStyle = root.alpha(badgeColor, 0.50)
                                    ctx.lineWidth = 1.6
                                    ctx.stroke()
                                }
                            }

                            Image {
                                id: avatarImg
                                anchors.centerIn: parent
                                width: 66
                                height: 66
                                sourceSize: Qt.size(132, 132)
                                source: root.currentUserIcon()
                                fillMode: Image.PreserveAspectCrop
                                visible: false
                                smooth: true
                            }

                            Rectangle {
                                id: avatarMask
                                anchors.centerIn: parent
                                width: 66
                                height: 66
                                radius: 33
                                visible: false
                            }

                            MultiEffect {
                                anchors.fill: avatarImg
                                source: avatarImg
                                maskEnabled: true
                                maskSource: avatarMask
                                visible: avatarImg.status === Image.Ready
                            }

                            Text {
                                anchors.centerIn: parent
                                visible: avatarImg.status !== Image.Ready
                                text: root.userInitial()
                                font.family: root.clockFont
                                font.pixelSize: 32
                                font.weight: Font.DemiBold
                                color: root.primaryColor
                            }
                        }

                        // Next user chevron (only shown when 2+ users exist)
                        Rectangle {
                            visible: userModel.count > 1
                            width: 32
                            height: 32
                            radius: 16
                            color: nextUserMouse.containsMouse
                                   ? root.alpha(root.primaryColor, 0.16)
                                   : root.alpha(root.surfaceHigh, 0.50)
                            border.width: 1
                            border.color: root.alpha(root.outlineColor, 0.18)
                            scale: nextUserMouse.pressed ? 0.90 : 1.0
                            Behavior on color { ColorAnimation { duration: 130 } }
                            Behavior on scale { NumberAnimation { duration: 110; easing.type: Easing.OutCubic } }

                            Canvas {
                                anchors.centerIn: parent
                                width: 8
                                height: 12
                                property color c: root.onSurface
                                onCChanged: requestPaint()
                                onPaint: {
                                    var ctx = getContext("2d")
                                    ctx.reset()
                                    ctx.strokeStyle = c
                                    ctx.lineWidth = 1.8
                                    ctx.lineCap = "round"
                                    ctx.lineJoin = "round"
                                    ctx.beginPath()
                                    ctx.moveTo(1.5, 1.5)
                                    ctx.lineTo(6.5, 6)
                                    ctx.lineTo(1.5, 10.5)
                                    ctx.stroke()
                                }
                            }

                            MouseArea {
                                id: nextUserMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    root.userIndex = (root.userIndex + 1) % userModel.count
                                    root.errorMessage = ""
                                    userSwapAnim.restart()
                                    passwordInput.forceActiveFocus()
                                }
                            }
                        }
                    }

                    // Clean user display name (no blocking dropdown popup)
                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: root.currentUserDisplay()
                        font.family: root.uiFont
                        font.pixelSize: 16
                        font.weight: Font.DemiBold
                        color: root.onSurface
                    }

                    // Morphing M3 dot/pill indicators (only when 2+ users exist)
                    Row {
                        Layout.alignment: Qt.AlignHCenter
                        visible: userModel.count > 1
                        spacing: 6

                        Repeater {
                            model: userModel.count

                            Rectangle {
                                property bool active: index === root.userIndex
                                width: active ? 20 : 6
                                height: 6
                                radius: 3
                                color: active
                                       ? root.primaryColor
                                       : root.alpha(root.onSurfaceVariant, 0.35)
                                Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutBack; easing.overshoot: 1.2 } }
                                Behavior on color { ColorAnimation { duration: 150 } }

                                MouseArea {
                                    anchors.fill: parent
                                    anchors.margins: -4
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (root.userIndex !== index) {
                                            root.userIndex = index
                                            root.errorMessage = ""
                                            userSwapAnim.restart()
                                        }
                                        passwordInput.forceActiveFocus()
                                    }
                                }
                            }
                        }
                    }
                }

                // Password pill + Morph-shaped Sign In arrow button right beside it
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Rectangle {
                        Layout.fillWidth: true
                        height: 52
                        radius: 26
                        color: root.alpha(root.surfaceHigh, 0.92)
                        border.width: passwordInput.activeFocus ? 2 : 1
                        border.color: root.errorMessage.length > 0
                                      ? root.errorColor
                                      : (passwordInput.activeFocus
                                         ? root.primaryColor
                                         : root.alpha(root.outlineColor, 0.28))

                        Behavior on border.color { ColorAnimation { duration: 140 } }

                        TextInput {
                            id: passwordInput
                            anchors.left: parent.left
                            anchors.right: eyeBtn.left
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.leftMargin: 20
                            anchors.rightMargin: 6
                            echoMode: root.showPassword ? TextInput.Normal : TextInput.Password
                            passwordCharacter: "•"
                            font.family: root.uiFont
                            font.pixelSize: 14
                            color: root.showPassword ? root.onSurface : "transparent"
                            cursorVisible: root.showPassword && activeFocus
                            selectionColor: root.showPassword ? root.alpha(root.primaryColor, 0.35) : "transparent"
                            selectedTextColor: root.showPassword ? root.onSurface : "transparent"
                            clip: true
                            enabled: !root.loggingIn

                            Keys.onReturnPressed: root.attemptLogin()
                            Keys.onEnterPressed: root.attemptLogin()
                            Keys.onEscapePressed: root.closeMenus()
                            onTextChanged: {
                                if (root.errorMessage.length > 0 && text.length > 0)
                                    root.errorMessage = ""
                                root.typingPulse = 1.0
                                pulseDecay.restart()
                                var active = 0
                                var i
                                for (i = 0; i < shapeModel.count; i++) {
                                    if (!shapeModel.get(i).removing)
                                        active++
                                }
                                while (active < text.length) {
                                    shapeModel.append({
                                        kind: active % 6,
                                        removing: false,
                                        uid: root.nextShapeUid++
                                    })
                                    active++
                                }
                                while (active > text.length) {
                                    for (i = shapeModel.count - 1; i >= 0; i--) {
                                        if (!shapeModel.get(i).removing) {
                                            shapeModel.setProperty(i, "removing", true)
                                            active--
                                            break
                                        }
                                    }
                                }
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "Password"
                                font.family: root.uiFont
                                font.pixelSize: 14
                                color: root.alpha(root.onSurfaceVariant, 0.65)
                                visible: passwordInput.text.length === 0
                            }
                        }

                        // M3 Expressive cycling shapes overlay (only new char animates)
                        Item {
                            anchors.left: parent.left
                            anchors.right: eyeBtn.left
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.leftMargin: 20
                            anchors.rightMargin: 6
                            height: 28
                            clip: true
                            visible: !root.showPassword

                            ListModel {
                                id: shapeModel
                            }

                            Row {
                                id: shapesRow
                                anchors.verticalCenter: parent.verticalCenter
                                x: Math.min(0, parent.width - width)
                                spacing: 8

                                Behavior on x {
                                    NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
                                }

                                Repeater {
                                    model: shapeModel

                                    Item {
                                        id: shapeItem
                                        property int itemUid: model.uid
                                        property bool isRemoving: model.removing
                                        width: 16
                                        height: 16
                                        anchors.verticalCenter: parent.verticalCenter
                                        scale: 0.28
                                        rotation: (index % 2 === 0 ? -18 : 18)
                                        opacity: 0

                                        Component.onCompleted: popIn.start()
                                        onIsRemovingChanged: {
                                            if (isRemoving) {
                                                popIn.stop()
                                                popOut.start()
                                            }
                                        }

                                        ParallelAnimation {
                                            id: popIn
                                            NumberAnimation {
                                                target: shapeItem
                                                property: "opacity"
                                                to: 1
                                                duration: 140
                                                easing.type: Easing.OutCubic
                                            }
                                            NumberAnimation {
                                                target: shapeItem
                                                property: "scale"
                                                to: 1.0
                                                duration: 240
                                                easing.type: Easing.OutBack
                                                easing.overshoot: 1.15
                                            }
                                            NumberAnimation {
                                                target: shapeItem
                                                property: "rotation"
                                                to: 0
                                                duration: 240
                                                easing.type: Easing.OutCubic
                                            }
                                        }

                                        ParallelAnimation {
                                            id: popOut
                                            NumberAnimation {
                                                target: shapeItem
                                                property: "opacity"
                                                to: 0
                                                duration: 150
                                                easing.type: Easing.InCubic
                                            }
                                            NumberAnimation {
                                                target: shapeItem
                                                property: "scale"
                                                to: 0.28
                                                duration: 170
                                                easing.type: Easing.InCubic
                                            }
                                            NumberAnimation {
                                                target: shapeItem
                                                property: "rotation"
                                                to: (index % 2 === 0 ? -18 : 18)
                                                duration: 170
                                                easing.type: Easing.InCubic
                                            }
                                            onFinished: {
                                                for (var i = 0; i < shapeModel.count; i++) {
                                                    if (shapeModel.get(i).uid === shapeItem.itemUid) {
                                                        shapeModel.remove(i)
                                                        break
                                                    }
                                                }
                                            }
                                        }

                                        Canvas {
                                            anchors.fill: parent
                                            property int shapeKind: model.kind
                                            property color fillColor: root.errorMessage.length > 0
                                                                      ? root.errorColor
                                                                      : root.primaryColor
                                            onFillColorChanged: requestPaint()
                                            onPaint: {
                                                var ctx = getContext("2d")
                                                ctx.reset()
                                                ctx.fillStyle = fillColor
                                                var w = width, h = height
                                                var cx = w / 2, cy = h / 2
                                                var r = Math.min(w, h) * 0.44
                                                var i, a, rad, px, py

                                                ctx.beginPath()
                                                if (shapeKind === 0) {
                                                    for (i = 0; i <= 48; i++) {
                                                        a = (i / 48) * Math.PI * 2
                                                        rad = r * (0.86 + 0.14 * Math.cos(8 * a))
                                                        px = cx + rad * Math.cos(a)
                                                        py = cy + rad * Math.sin(a)
                                                        if (i === 0) ctx.moveTo(px, py)
                                                        else ctx.lineTo(px, py)
                                                    }
                                                } else if (shapeKind === 1) {
                                                    for (i = 0; i <= 40; i++) {
                                                        a = (i / 40) * Math.PI * 2
                                                        rad = r * (0.76 + 0.24 * Math.pow(Math.abs(Math.cos(2 * a)), 1.6))
                                                        px = cx + rad * Math.cos(a)
                                                        py = cy + rad * Math.sin(a)
                                                        if (i === 0) ctx.moveTo(px, py)
                                                        else ctx.lineTo(px, py)
                                                    }
                                                } else if (shapeKind === 2) {
                                                    for (i = 0; i <= 42; i++) {
                                                        a = (i / 42) * Math.PI * 2 - Math.PI / 2
                                                        rad = r * (0.80 + 0.20 * Math.cos(3 * (a + Math.PI / 2)))
                                                        px = cx + rad * Math.cos(a)
                                                        py = cy + rad * Math.sin(a)
                                                        if (i === 0) ctx.moveTo(px, py)
                                                        else ctx.lineTo(px, py)
                                                    }
                                                } else if (shapeKind === 3) {
                                                    for (i = 0; i <= 48; i++) {
                                                        a = (i / 48) * Math.PI * 2
                                                        rad = r * (0.74 + 0.25 * Math.cos(4 * a))
                                                        px = cx + rad * Math.cos(a)
                                                        py = cy + rad * Math.sin(a)
                                                        if (i === 0) ctx.moveTo(px, py)
                                                        else ctx.lineTo(px, py)
                                                    }
                                                } else if (shapeKind === 4) {
                                                    for (i = 0; i <= 40; i++) {
                                                        a = (i / 40) * Math.PI * 2
                                                        var ca = Math.cos(a), sa = Math.sin(a)
                                                        px = cx + (ca >= 0 ? 1 : -1) * Math.pow(Math.abs(ca), 0.62) * r * 0.94
                                                        py = cy + (sa >= 0 ? 1 : -1) * Math.pow(Math.abs(sa), 0.62) * r * 0.94
                                                        if (i === 0) ctx.moveTo(px, py)
                                                        else ctx.lineTo(px, py)
                                                    }
                                                } else {
                                                    ctx.arc(cx, cy, r * 0.86, 0, Math.PI * 2)
                                                }
                                                ctx.closePath()
                                                ctx.fill()
                                            }
                                        }
                                    }
                                }

                                Rectangle {
                                    id: caret
                                    width: 2
                                    height: 18
                                    radius: 1
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: root.primaryColor
                                    visible: passwordInput.activeFocus && !root.showPassword

                                    SequentialAnimation on opacity {
                                        running: caret.visible
                                        loops: Animation.Infinite
                                        NumberAnimation { from: 1; to: 1; duration: 480 }
                                        NumberAnimation { from: 0; to: 0; duration: 480 }
                                    }
                                }
                            }
                        }

                        // Show / hide password button
                        Item {
                            id: eyeBtn
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.rightMargin: 8
                            width: 34
                            height: 34

                            Rectangle {
                                anchors.fill: parent
                                radius: 17
                                color: eyeMouse.containsMouse ? root.alpha(root.onSurface, 0.08) : "transparent"
                                Behavior on color { ColorAnimation { duration: 120 } }
                            }

                            Canvas {
                                anchors.centerIn: parent
                                width: 18
                                height: 14
                                property bool open: root.showPassword
                                onOpenChanged: requestPaint()
                                onPaint: {
                                    var ctx = getContext("2d")
                                    ctx.reset()
                                    ctx.strokeStyle = root.onSurfaceVariant
                                    ctx.lineWidth = 1.6
                                    ctx.lineCap = "round"
                                    ctx.lineJoin = "round"
                                    ctx.beginPath()
                                    ctx.moveTo(1.5, 7)
                                    ctx.quadraticCurveTo(9, 0.5, 16.5, 7)
                                    ctx.quadraticCurveTo(9, 13.5, 1.5, 7)
                                    ctx.stroke()
                                    ctx.beginPath()
                                    ctx.arc(9, 7, 2.2, 0, Math.PI * 2)
                                    ctx.stroke()
                                    if (!open) {
                                        ctx.beginPath()
                                        ctx.moveTo(2.5, 12.5)
                                        ctx.lineTo(15.5, 1.5)
                                        ctx.stroke()
                                    }
                                }
                            }

                            MouseArea {
                                id: eyeMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    root.showPassword = !root.showPassword
                                    passwordInput.forceActiveFocus()
                                }
                            }
                        }
                    }

                    // Morph-shaped Sign In arrow button
                    Item {
                        id: submitBtn
                        width: 56
                        height: 56
                        scale: submitMouse.pressed ? 0.90 : (submitMouse.containsMouse ? 1.07 : 1.0)
                        Behavior on scale { NumberAnimation { duration: 170; easing.type: Easing.OutBack; easing.overshoot: 1.4 } }

                        Canvas {
                            id: submitShape
                            anchors.fill: parent
                            rotation: submitMouse.containsMouse ? 22.5 : 0
                            property real morph: submitMouse.containsMouse ? 0.14 : 0.09
                            property color btnColor: root.loggingIn
                                                     ? root.alpha(root.primaryColor, 0.65)
                                                     : (submitMouse.pressed
                                                        ? Qt.darker(root.primaryColor, 1.12)
                                                        : (submitMouse.containsMouse
                                                           ? Qt.lighter(root.primaryColor, 1.08)
                                                           : root.primaryColor))

                            Behavior on rotation { NumberAnimation { duration: 220; easing.type: Easing.OutBack; easing.overshoot: 1.2 } }
                            Behavior on morph { NumberAnimation { duration: 190; easing.type: Easing.OutCubic } }
                            onMorphChanged: requestPaint()
                            onBtnColorChanged: requestPaint()

                            onPaint: {
                                var ctx = getContext("2d")
                                ctx.reset()
                                var cx = width / 2, cy = height / 2
                                var r = width * 0.40
                                ctx.beginPath()
                                for (var i = 0; i <= 72; i++) {
                                    var a = (i / 72) * Math.PI * 2
                                    var rad = r * (0.94 + morph * Math.cos(8 * a))
                                    var px = cx + rad * Math.cos(a)
                                    var py = cy + rad * Math.sin(a)
                                    if (i === 0) ctx.moveTo(px, py)
                                    else ctx.lineTo(px, py)
                                }
                                ctx.closePath()
                                ctx.fillStyle = btnColor
                                ctx.fill()
                            }
                        }

                        // Crisp right arrow icon
                        Canvas {
                            anchors.centerIn: parent
                            width: 20
                            height: 20
                            onPaint: {
                                var ctx = getContext("2d")
                                ctx.reset()
                                ctx.strokeStyle = root.onPrimaryColor
                                ctx.lineWidth = 2.2
                                ctx.lineCap = "round"
                                ctx.lineJoin = "round"
                                ctx.beginPath()
                                ctx.moveTo(4, 10)
                                ctx.lineTo(15.5, 10)
                                ctx.stroke()
                                ctx.beginPath()
                                ctx.moveTo(10.5, 5)
                                ctx.lineTo(15.5, 10)
                                ctx.lineTo(10.5, 15)
                                ctx.stroke()
                            }
                        }

                        MouseArea {
                            id: submitMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            enabled: !root.loggingIn
                            onClicked: root.attemptLogin()
                        }
                    }
                }

                // Error / CapsLock status line
                Item {
                    Layout.fillWidth: true
                    implicitHeight: (root.errorMessage.length > 0 || keyboard.capsLock) ? 18 : 0
                    clip: true

                    RowLayout {
                        anchors.centerIn: parent
                        spacing: 10

                        Text {
                            visible: root.errorMessage.length > 0
                            text: root.errorMessage
                            font.family: root.uiFont
                            font.pixelSize: 12
                            font.weight: Font.Medium
                            color: root.errorColor
                        }

                        Text {
                            visible: keyboard.capsLock
                            text: "Caps Lock is on"
                            font.family: root.uiFont
                            font.pixelSize: 12
                            font.weight: Font.Medium
                            color: root.primaryColor
                        }
                    }
                }
            }
        }
    }

    // -------------------------------------------------------------------------
    // Inline TTY hint toast
    // -------------------------------------------------------------------------
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 82
        height: 40
        width: ttyText.implicitWidth + 36
        radius: 20
        color: root.alpha(root.surfaceHigh, 0.94)
        border.width: 1
        border.color: root.alpha(root.primaryColor, 0.35)
        visible: opacity > 0.01
        opacity: root.showTtyHint ? 1.0 : 0.0

        Behavior on opacity { NumberAnimation { duration: 180 } }

        Text {
            id: ttyText
            anchors.centerIn: parent
            text: "Press Ctrl+Alt+F2 to open a TTY  ·  Ctrl+Alt+F1 to return"
            font.family: root.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.onSurface
        }
    }

    // -------------------------------------------------------------------------
    // Bottom-center: Random Philosophy Quote Section (click to cycle)
    // -------------------------------------------------------------------------
    Item {
        id: quoteSection
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 22
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(640, root.width - 520)
        height: quoteCol.implicitHeight

        SequentialAnimation {
            id: quoteFade
            NumberAnimation { target: quoteCol; property: "opacity"; to: 0.0; duration: 240; easing.type: Easing.InCubic }
            ScriptAction { script: root.nextRandomQuote() }
            NumberAnimation { target: quoteCol; property: "opacity"; to: 1.0; duration: 360; easing.type: Easing.OutCubic }
        }

        Column {
            id: quoteCol
            width: parent.width
            spacing: 4

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: "“" + root.quotes[root.quoteIndex].text + "”"
                font.family: root.uiFont
                font.pixelSize: 12
                font.italic: true
                color: root.alpha(root.onSurface, 0.42)
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 8

                Text {
                    text: "— " + root.quotes[root.quoteIndex].author
                    font.family: root.uiFont
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                    color: root.alpha(root.primaryColor, 0.52)
                }

                Text {
                    text: "·  " + root.quotes[root.quoteIndex].topic
                    font.family: root.uiFont
                    font.pixelSize: 11
                    color: root.alpha(root.onSurfaceVariant, 0.36)
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                quoteFade.restart()
                passwordInput.forceActiveFocus()
            }
        }
    }

    // -------------------------------------------------------------------------
    // Bottom-left: Environment / Session Selector Pill (clean names only)
    // -------------------------------------------------------------------------
    Item {
        id: sessionContainer
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.leftMargin: 28
        anchors.bottomMargin: 24
        width: sessionPill.width
        height: sessionPill.height

        Rectangle {
            id: sessionPopup
            anchors.left: parent.left
            anchors.bottom: sessionPill.top
            anchors.bottomMargin: 10
            width: Math.max(228, sessionPill.width)
            height: sessionList.contentHeight + 16
            radius: 20
            color: root.alpha(root.surfaceHigh, 0.96)
            border.width: 1
            border.color: root.alpha(root.outlineColor, 0.28)
            visible: root.sessionMenuOpen && sessionModel.count > 0

            ListView {
                id: sessionList
                anchors.fill: parent
                anchors.margins: 8
                model: sessionModel
                spacing: 4
                interactive: false

                delegate: Rectangle {
                    width: sessionList.width
                    height: 38
                    radius: 13
                    property bool isSelected: index === root.sessionIndex
                    property string label: root.cleanSessionName(name, file)
                    Component.onCompleted: {
                        if (isSelected)
                            root.selectedSessionName = label
                    }
                    color: isSelected
                           ? root.alpha(root.primaryColor, 0.20)
                           : (sessItemMouse.containsMouse
                              ? root.alpha(root.onSurface, 0.08)
                              : "transparent")

                    Behavior on color { ColorAnimation { duration: 110 } }

                    Text {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.leftMargin: 14
                        anchors.rightMargin: 14
                        text: parent.label
                        elide: Text.ElideRight
                        font.family: root.uiFont
                        font.pixelSize: 13
                        font.weight: isSelected ? Font.DemiBold : Font.Medium
                        color: isSelected ? root.primaryColor : root.onSurface
                    }

                    MouseArea {
                        id: sessItemMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.sessionIndex = index
                            root.selectedSessionName = parent.label
                            root.sessionMenuOpen = false
                            passwordInput.forceActiveFocus()
                        }
                    }
                }
            }
        }

        Rectangle {
            id: sessionPill
            height: 42
            width: sessionRow.implicitWidth + 32
            radius: 21
            color: root.alpha(root.surfaceCard, sessionMouse.containsMouse ? 0.92 : 0.72)
            border.width: 1
            border.color: root.alpha(root.sessionMenuOpen ? root.primaryColor : root.outlineColor,
                                     root.sessionMenuOpen ? 0.45 : 0.22)

            Behavior on color { ColorAnimation { duration: 130 } }

            RowLayout {
                id: sessionRow
                anchors.centerIn: parent
                spacing: 9

                Canvas {
                    width: 14
                    height: 14
                    onPaint: {
                        var ctx = getContext("2d")
                        ctx.reset()
                        ctx.strokeStyle = root.primaryColor
                        ctx.lineWidth = 1.5
                        ctx.lineJoin = "round"
                        ctx.strokeRect(1.5, 2, 11, 8)
                        ctx.beginPath()
                        ctx.moveTo(4.5, 12.5)
                        ctx.lineTo(9.5, 12.5)
                        ctx.stroke()
                    }
                }

                Text {
                    text: root.currentSessionName()
                    font.family: root.uiFont
                    font.pixelSize: 13
                    font.weight: Font.Medium
                    color: root.onSurface
                }

                Canvas {
                    width: 8
                    height: 5
                    onPaint: {
                        var ctx = getContext("2d")
                        ctx.reset()
                        ctx.strokeStyle = root.onSurfaceVariant
                        ctx.lineWidth = 1.4
                        ctx.lineCap = "round"
                        ctx.lineJoin = "round"
                        ctx.beginPath()
                        ctx.moveTo(1, 4)
                        ctx.lineTo(4, 1)
                        ctx.lineTo(7, 4)
                        ctx.stroke()
                    }
                }
            }

            MouseArea {
                id: sessionMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    root.sessionMenuOpen = !root.sessionMenuOpen
                    root.userMenuOpen = false
                    root.powerMenuOpen = false
                    passwordInput.forceActiveFocus()
                }
            }
        }
    }

    // -------------------------------------------------------------------------
    // Bottom-right: TTY Pill + Power Options Menu (Suspend · Restart · Shut down)
    // -------------------------------------------------------------------------
    Row {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 28
        anchors.bottomMargin: 24
        spacing: 10

        // Standalone subtle TTY pill
        Rectangle {
            height: 42
            width: ttyBtnRow.implicitWidth + 26
            radius: 21
            color: root.alpha(root.surfaceCard, ttyBtnMouse.containsMouse ? 0.92 : 0.72)
            border.width: 1
            border.color: root.alpha(root.outlineColor, 0.22)
            scale: ttyBtnMouse.pressed ? 0.96 : 1.0
            Behavior on color { ColorAnimation { duration: 130 } }
            Behavior on scale { NumberAnimation { duration: 110; easing.type: Easing.OutCubic } }

            RowLayout {
                id: ttyBtnRow
                anchors.centerIn: parent
                spacing: 7

                Canvas {
                    width: 14
                    height: 14
                    onPaint: {
                        var ctx = getContext("2d")
                        ctx.reset()
                        ctx.strokeStyle = root.onSurface
                        ctx.lineWidth = 1.5
                        ctx.lineCap = "round"
                        ctx.lineJoin = "round"
                        ctx.beginPath()
                        ctx.moveTo(2, 4)
                        ctx.lineTo(6, 7)
                        ctx.lineTo(2, 10)
                        ctx.stroke()
                        ctx.beginPath()
                        ctx.moveTo(7.5, 10.5)
                        ctx.lineTo(12, 10.5)
                        ctx.stroke()
                    }
                }

                Text {
                    text: "TTY"
                    font.family: root.uiFont
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: root.onSurface
                }
            }

            MouseArea {
                id: ttyBtnMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    root.powerMenuOpen = false
                    root.showTtyHint = true
                    ttyHintTimer.restart()
                    passwordInput.forceActiveFocus()
                }
            }
        }

        // Power menu anchor
        Item {
            width: powerMenuPill.width
            height: powerMenuPill.height

            Rectangle {
                anchors.right: parent.right
                anchors.bottom: powerMenuPill.top
                anchors.bottomMargin: 10
                width: 184
                height: powerMenuCol.implicitHeight + 16
                radius: 20
                color: root.alpha(root.surfaceHigh, 0.96)
                border.width: 1
                border.color: root.alpha(root.outlineColor, 0.28)
                visible: root.powerMenuOpen

                Column {
                    id: powerMenuCol
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 8
                    spacing: 4

                    // Suspend
                    Rectangle {
                        width: parent.width
                        height: 38
                        radius: 13
                        color: mSuspMouse.containsMouse ? root.alpha(root.onSurface, 0.08) : "transparent"

                        RowLayout {
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.leftMargin: 14
                            spacing: 10

                            Canvas {
                                width: 14
                                height: 14
                                onPaint: {
                                    var ctx = getContext("2d")
                                    ctx.reset()
                                    ctx.strokeStyle = root.onSurface
                                    ctx.lineWidth = 1.5
                                    ctx.lineCap = "round"
                                    ctx.lineJoin = "round"
                                    ctx.beginPath()
                                    ctx.arc(7, 7, 4.8, -Math.PI * 0.35, Math.PI * 1.15, false)
                                    ctx.arc(9.2, 4.8, 3.8, Math.PI * 0.92, Math.PI * 1.72, true)
                                    ctx.closePath()
                                    ctx.stroke()
                                }
                            }

                            Text {
                                text: "Suspend"
                                font.family: root.uiFont
                                font.pixelSize: 13
                                font.weight: Font.Medium
                                color: root.onSurface
                            }
                        }

                        MouseArea {
                            id: mSuspMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.powerMenuOpen = false
                                sddm.suspend()
                            }
                        }
                    }

                    // Restart
                    Rectangle {
                        width: parent.width
                        height: 38
                        radius: 13
                        color: mRebMouse.containsMouse ? root.alpha(root.onSurface, 0.08) : "transparent"

                        RowLayout {
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.leftMargin: 14
                            spacing: 10

                            Canvas {
                                width: 14
                                height: 14
                                onPaint: {
                                    var ctx = getContext("2d")
                                    ctx.reset()
                                    ctx.strokeStyle = root.onSurface
                                    ctx.lineWidth = 1.5
                                    ctx.lineCap = "round"
                                    ctx.lineJoin = "round"
                                    ctx.beginPath()
                                    ctx.arc(7, 7, 4.6, -Math.PI * 0.2, Math.PI * 1.45, false)
                                    ctx.stroke()
                                    ctx.beginPath()
                                    ctx.moveTo(7, 0.9)
                                    ctx.lineTo(9.8, 2.6)
                                    ctx.lineTo(7.2, 4.6)
                                    ctx.stroke()
                                }
                            }

                            Text {
                                text: "Restart"
                                font.family: root.uiFont
                                font.pixelSize: 13
                                font.weight: Font.Medium
                                color: root.onSurface
                            }
                        }

                        MouseArea {
                            id: mRebMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.powerMenuOpen = false
                                sddm.reboot()
                            }
                        }
                    }

                    // Shut down
                    Rectangle {
                        width: parent.width
                        height: 38
                        radius: 13
                        color: mOffMouse.containsMouse ? root.alpha(root.errorColor, 0.18) : "transparent"

                        RowLayout {
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.leftMargin: 14
                            spacing: 10

                            Canvas {
                                width: 14
                                height: 14
                                onPaint: {
                                    var ctx = getContext("2d")
                                    ctx.reset()
                                    ctx.strokeStyle = root.errorColor
                                    ctx.lineWidth = 1.6
                                    ctx.lineCap = "round"
                                    ctx.beginPath()
                                    ctx.arc(7, 7.6, 4.4, -Math.PI * 0.28, Math.PI * 1.28, false)
                                    ctx.stroke()
                                    ctx.beginPath()
                                    ctx.moveTo(7, 1.5)
                                    ctx.lineTo(7, 6.2)
                                    ctx.stroke()
                                }
                            }

                            Text {
                                text: "Shut down"
                                font.family: root.uiFont
                                font.pixelSize: 13
                                font.weight: Font.DemiBold
                                color: root.errorColor
                            }
                        }

                        MouseArea {
                            id: mOffMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.powerMenuOpen = false
                                sddm.powerOff()
                            }
                        }
                    }
                }
            }

            Rectangle {
                id: powerMenuPill
                height: 42
                width: powerBtnRow.implicitWidth + 30
                radius: 21
                color: root.alpha(root.surfaceCard, powerBtnMouse.containsMouse ? 0.92 : 0.72)
                border.width: 1
                border.color: root.alpha(root.powerMenuOpen ? root.primaryColor : root.outlineColor,
                                         root.powerMenuOpen ? 0.45 : 0.22)
                scale: powerBtnMouse.pressed ? 0.96 : 1.0
                Behavior on color { ColorAnimation { duration: 130 } }
                Behavior on scale { NumberAnimation { duration: 110; easing.type: Easing.OutCubic } }

                RowLayout {
                    id: powerBtnRow
                    anchors.centerIn: parent
                    spacing: 8

                    Canvas {
                        width: 15
                        height: 15
                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.reset()
                            ctx.strokeStyle = root.onSurface
                            ctx.lineWidth = 1.6
                            ctx.lineCap = "round"
                            ctx.beginPath()
                            ctx.arc(7.5, 8.2, 4.8, -Math.PI * 0.28, Math.PI * 1.28, false)
                            ctx.stroke()
                            ctx.beginPath()
                            ctx.moveTo(7.5, 1.6)
                            ctx.lineTo(7.5, 6.8)
                            ctx.stroke()
                        }
                    }

                    Text {
                        text: "Power"
                        font.family: root.uiFont
                        font.pixelSize: 13
                        font.weight: Font.Medium
                        color: root.onSurface
                    }

                    Canvas {
                        width: 8
                        height: 5
                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.reset()
                            ctx.strokeStyle = root.onSurfaceVariant
                            ctx.lineWidth = 1.4
                            ctx.lineCap = "round"
                            ctx.lineJoin = "round"
                            ctx.beginPath()
                            ctx.moveTo(1, 4)
                            ctx.lineTo(4, 1)
                            ctx.lineTo(7, 4)
                            ctx.stroke()
                        }
                    }
                }

                MouseArea {
                    id: powerBtnMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.powerMenuOpen = !root.powerMenuOpen
                        root.sessionMenuOpen = false
                        root.userMenuOpen = false
                        passwordInput.forceActiveFocus()
                    }
                }
            }
        }
    }
}
