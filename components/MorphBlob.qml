import QtQuick

// Self-contained GPU-composited M3 Expressive morphing shape.
// Each instance independently picks a random target lobe count [3..8],
// relaxes smoothly through a pure circle (zero deformation), and sweeps
// swiftly past the circle midpoint into the new symmetrical shape.
Canvas {
    property int lobes: 8
    property int lobesNext: 4
    property real blendT: 0.0
    property bool swappedThisCycle: false
    property real morphDurationMs: 6500
    property real lobeDepth: 0.13
    property real morphAmount: 0.05
    property real morphPhase: 0.0
    property color blobColor: "#149ecafc"
    property color strokeColor: "#269ecafc"
    property real strokeW: 1.2
    readonly property var lobePool: [3, 4, 5, 6, 7, 8]

    function pickNextLobe() {
        var next = lobePool[Math.floor(Math.random() * lobePool.length)]
        if (next === lobes) {
            var idx = lobePool.indexOf(lobes)
            next = lobePool[(idx + 1 + Math.floor(Math.random() * (lobePool.length - 1))) % lobePool.length]
        }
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
