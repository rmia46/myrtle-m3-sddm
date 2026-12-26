import QtQuick

// Material 3 Expressive color presets (Dark & Light) + throttled 10 Hz dynamic cycle.
Item {
    id: engine
    visible: false

    property var themeConfig: ({})
    property bool isLight: String(themeConfig.ColorMode || "dark").toLowerCase() === "light"
    property string activePreset: String(themeConfig.ColorPreset || "custom").toLowerCase()
    property real colorPhase: 0.0

    readonly property var darkPresets: [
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

    readonly property var activePalettes: isLight ? lightPresets : darkPresets
    readonly property var dynamicStops: [0, 1, 2, 3, 4]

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

    readonly property color surfaceColor: resolveToken("surface", themeConfig.Surface || "#101418")
    readonly property color surfaceLow: resolveToken("surfaceLow", themeConfig.SurfaceContainerLow || "#191c20")
    readonly property color surfaceCard: resolveToken("surfaceCard", themeConfig.SurfaceContainer || "#1d2024")
    readonly property color surfaceHigh: resolveToken("surfaceHigh", themeConfig.SurfaceContainerHigh || "#272a2f")
    readonly property color onSurface: resolveToken("onSurface", themeConfig.OnSurface || "#e0e2e8")
    readonly property color onSurfaceVariant: resolveToken("onSurfaceVariant", themeConfig.OnSurfaceVariant || "#b9bec7")
    readonly property color primaryColor: resolveToken("primary", themeConfig.Primary || "#9ecafc")
    readonly property color onPrimaryColor: resolveToken("onPrimary", themeConfig.OnPrimary || "#003355")
    readonly property color outlineColor: resolveToken("outline", themeConfig.Outline || "#8c9199")
    readonly property color errorColor: resolveToken("error", themeConfig.Error || "#ff9797")

    // Throttled 10 Hz dynamic palette cycle (visually smooth over 60s, minimal CPU)
    Timer {
        interval: 100
        repeat: true
        running: engine.activePreset === "dynamic"
        onTriggered: {
            var next = engine.colorPhase + (100.0 / 60000.0)
            engine.colorPhase = next >= 1.0 ? next - 1.0 : next
        }
    }
}
